#!/bin/bash
# XFCE fournit à ce processus l'affichage, la souris et le son de la session.
umask 077
cd /tmp || exit 1
touch minecraft-demarre
portablemc start -u "$MINECRAFT_PSEUDO" 1.21.1 >minecraft-console.log 2>&1
echo "$?" > minecraft-code.tmp
mv minecraft-code.tmp minecraft-code
