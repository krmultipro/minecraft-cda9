#!/bin/bash
for ((i=0; i<120; i++)); do
    [[ ! -e /tmp/minecraft-demarre ]] || break
    sleep 1
done
[[ -e /tmp/minecraft-demarre ]] || { echo "La session graphique ne démarre pas." >&2; exit 1; }
touch /tmp/minecraft-console.log
tail -n +1 -f /tmp/minecraft-console.log &
suivi=$!
trap "kill $suivi 2>/dev/null || true" EXIT
until [[ -f /tmp/minecraft-code ]]; do sleep 1; done
code=$(cat /tmp/minecraft-code)
if [[ $code != 0 ]]; then tail -10 /tmp/minecraft-console.log >&2; fi
exit "$code"
