#!/usr/bin/env bash
set -eu

# Le terminal ouvert par le raccourci Linux reste lisible en cas d'erreur.
fin() {
    local code=$?
    if (( code != 0 )) && [[ -t 0 && ${1:-} != wsl ]]; then
        read -r -p "Appuie sur Entrée pour fermer." _ || true
    fi
}
trap 'fin "${1:-}"' EXIT

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
image="minecraft-client:0.4.0-$(id -u)"
conteneur="minecraft-portablemc-$(id -u)"

# Deux clics pendant la construction doivent partager le même lancement.
verrous="${XDG_RUNTIME_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}}/minecraft-portablemc"
mkdir -p -- "$verrous"
exec 9>"$verrous/lancement.lock"
if ! flock -n 9; then
    echo "Minecraft est en cours de lancement ou déjà ouvert."
    exit 0
fi

if [[ -z ${DISPLAY:-} ]]; then
    echo "Affichage introuvable. Ouvre le lanceur depuis le bureau Linux ou active WSLg sous Windows." >&2
    exit 1
fi

pseudo_valide() {
    local LC_ALL=C
    [[ $1 =~ ^[A-Za-z0-9_]{3,16}$ ]]
}

if [[ ${1:-} == wsl ]]; then
    pseudo=${2:-}
    if ! pseudo_valide "$pseudo"; then
        echo "Pseudo invalide. Ouvre « Jouer à Minecraft - Windows.cmd » pour choisir ton pseudo." >&2
        exit 1
    fi
else
    config="${XDG_CONFIG_HOME:-$HOME/.config}/minecraft-portablemc"
    pseudo=""
    if [[ -r "$config/pseudo" ]]; then
        IFS= read -r pseudo < "$config/pseudo" || true
    fi
    message="Choisis ton pseudo (3 à 16 lettres A-Z, chiffres ou _)."
    while true; do
        if command -v zenity >/dev/null; then
            pseudo=$(zenity --entry --title="Minecraft" --text="$message" --entry-text="$pseudo" --ok-label="Jouer") || exit 0
        elif command -v kdialog >/dev/null; then
            pseudo=$(kdialog --title "Minecraft" --inputbox "$message" "$pseudo") || exit 0
        else
            echo "Installe Zenity ou KDialog pour ouvrir la fenêtre de choix du pseudo." >&2
            exit 1
        fi
        if pseudo_valide "$pseudo"; then
            break
        fi
        message="Pseudo invalide. Utilise 3 à 16 lettres A-Z, chiffres ou _."
    done
    mkdir -p -- "$config"
    temporaire=$(mktemp "$config/.pseudo.XXXXXX")
    printf '%s\n' "$pseudo" > "$temporaire"
    mv -f -- "$temporaire" "$config/pseudo"
fi

if ! docker info >/dev/null; then
    echo "Vérifie que Docker est démarré et accessible depuis cette session." >&2
    exit 1
fi
if [[ $(docker container inspect -f '{{.State.Running}}' "$conteneur" 2>/dev/null || true) == true ]]; then
    echo "Minecraft est déjà ouvert."
    exit 0
fi

options=(--rm --name "$conteneur" --env DISPLAY --volume minecraft-donnees:/home/minecraft)
if [[ ${1:-} == wsl ]]; then
    options+=(--env LIBGL_ALWAYS_SOFTWARE=1
        --mount type=bind,src=/mnt/wslg/.X11-unix,dst=/tmp/.X11-unix,readonly)
    if [[ -S /mnt/wslg/PulseServer ]]; then
        options+=(--env PULSE_SERVER=unix:/mnt/wslg/PulseServer
            --mount type=bind,src=/mnt/wslg/PulseServer,dst=/mnt/wslg/PulseServer,readonly)
    fi
else
    options+=(--hostname "$(hostname)" --mount type=bind,src=/tmp/.X11-unix,dst=/tmp/.X11-unix,readonly)
    autorisation=${XAUTHORITY:-$HOME/.Xauthority}
    if [[ -r "$autorisation" ]]; then
        options+=(--env XAUTHORITY=/tmp/minecraft.xauth
            --mount "type=bind,src=$autorisation,dst=/tmp/minecraft.xauth,readonly")
    fi
    if [[ -c /dev/dri/renderD128 ]]; then
        options+=(--device /dev/dri --group-add "$(stat -c %g /dev/dri/renderD128)")
    fi
    audio="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/pulse/native"
    if [[ -S "$audio" ]]; then
        options+=(--env PULSE_SERVER=unix:/tmp/minecraft-pulse
            --mount "type=bind,src=$audio,dst=/tmp/minecraft-pulse,readonly")
    fi
fi

affichage=()
format_jeu=()
if [[ -t 1 && ${TERM:-} != dumb ]] && command -v python3 >/dev/null; then
    affichage=(python3 progression.py)
    format_jeu=(--output machine)
    export BUILDKIT_PROGRESS=plain
fi

avec_progression() {
    local phase=$1
    shift
    if (( ${#affichage[@]} )); then
        "${affichage[@]}" "$phase" "$@"
    else
        "$@"
    fi
}

if ! docker image inspect "$image" >/dev/null 2>&1; then
    echo "Premier lancement : préparation de l’image Minecraft…"
    avec_progression image docker build --build-arg "MINECRAFT_UID=$(id -u)" -t "$image" - < Dockerfile
fi
avec_progression jeu docker run "${options[@]}" "$image" "${format_jeu[@]}" start -u "$pseudo" 1.21.1
