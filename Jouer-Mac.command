#!/bin/bash
set -eu
cd -- "$(dirname -- "$0")"
image=minecraft-cda-bureau:0.8.1
nom="minecraft-cda-macos-$(id -u)"
export PATH="$PATH:$HOME/.docker/bin:/Applications/Docker.app/Contents/Resources/bin"

if ! command -v docker >/dev/null; then
    echo "Installe Docker Desktop pour Mac, puis rouvre ce lanceur." >&2
    exit 1
fi

ouvrir_jeu() {
    local conteneur=$1 port url i
    port=$(docker port "$conteneur" 3000/tcp)
    url="http://127.0.0.1:${port##*:}/"
    for ((i=0; i<120; i++)); do
        if curl -fsS --max-time 2 "$url" >/dev/null 2>&1; then
            open "$url"
            return
        fi
        sleep 1
    done
    echo "Le bureau du jeu n’a pas démarré." >&2
    docker logs --tail 15 "$conteneur" >&2
    return 1
}

if [[ $(docker inspect -f '{{.State.Running}}' "$nom" 2>/dev/null || true) == true ]]; then
    ouvrir_jeu "$nom"
    exit 0
fi

dernier=$(defaults read fr.minecraft-cda.client Pseudo 2>/dev/null || true)
message='Choisis ton pseudo (3 à 16 lettres A-Z, chiffres ou _).'
while true; do
    reponse=$(osascript - "$message" "$dernier" <<'APPLESCRIPT'
on run argv
    try
        set choix to display dialog (item 1 of argv) default answer (item 2 of argv) with title "Minecraft" buttons {"Annuler", "Jouer"} default button "Jouer" cancel button "Annuler"
        return "ok:" & (text returned of choix)
    on error number -128
        return "annuler"
    end try
end run
APPLESCRIPT
)
    [[ $reponse != annuler ]] || exit 0
    pseudo=${reponse#ok:}
    if (export LC_ALL=C; [[ $pseudo =~ ^[A-Za-z0-9_]{3,16}$ ]]); then break; fi
    dernier=$pseudo
    message='Pseudo invalide. Utilise 3 à 16 lettres A-Z, chiffres ou _.'
done
defaults write fr.minecraft-cda.client Pseudo -string "$pseudo"

if ! docker info >/dev/null 2>&1; then
    echo "Démarrage de Docker Desktop…"
    docker desktop start --timeout 120
fi
if ! docker image inspect "$image" >/dev/null 2>&1; then
    docker build --platform linux/amd64 -t "$image" macos/
fi

# Le port est attribué par Docker et accessible uniquement sur ce Mac.
id_jeu=$(docker run --platform linux/amd64 -d --rm --name "$nom" \
    -p 127.0.0.1::3000 --shm-size=1g \
    -e "MINECRAFT_PSEUDO=$pseudo" -v minecraft-macos-donnees:/config "$image")
trap 'docker stop "$id_jeu" >/dev/null 2>&1 || true' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM HUP

ouvrir_jeu "$id_jeu"
echo "Garde ce terminal ouvert. Pour finir, choisis Quitter le jeu dans Minecraft."
docker exec --user abc "$id_jeu" bash /usr/local/bin/minecraft-session --suivre
