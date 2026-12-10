#!/bin/bash
umask 077
cd /tmp || exit 1

if [[ ${1:-} == --suivre ]]; then
    for ((i=0; i<120; i++)); do
        [[ -e minecraft-demarre ]] && break
        sleep 1
    done
    [[ -e minecraft-demarre ]] || { echo "La session graphique ne démarre pas." >&2; exit 1; }
    touch minecraft-console.log
    tail -n +1 -f minecraft-console.log &
    suivi=$!
    trap 'kill "$suivi" 2>/dev/null || true' EXIT
    until [[ -f minecraft-code ]]; do sleep 1; done
    code=$(cat minecraft-code)
    if [[ $code != 0 ]]; then tail -10 minecraft-console.log >&2; fi
    exit "$code"
fi

# XFCE fournit à ce processus l'affichage, la souris et le son de la session.
touch minecraft-demarre
portablemc start -u "$MINECRAFT_PSEUDO" 1.21.1 >minecraft-console.log 2>&1
echo "$?" > minecraft-code.tmp
mv minecraft-code.tmp minecraft-code
