# Minecraft CDA9

## Rejoindre la partie de la promo

1. **Connecte-toi au Wi-Fi de la salle.** Télécharge le [client au format ZIP](https://github.com/krmultipro/minecraft-cda9/archive/refs/heads/main.zip), extrais-le dans **Documents**, puis ouvre le dossier qui contient les fichiers **Jouer à Minecraft**. Tu peux aussi utiliser le bouton vert **Code → Download ZIP** sur GitHub.
2. **Démarre Docker.** Sous Windows, ouvre Docker Desktop et attends que son moteur soit prêt. Si c’est ta première installation, consulte les [prérequis](#prérequis).
3. **Double-clique sur « Jouer à Minecraft » suivi du nom de ton système** (Windows, Mac ou Linux). Sur Mac et sur les PC Windows sans environnement graphique WSL prêt, la partie s’affiche dans le navigateur.
4. **Choisis un pseudo différent de celui des autres joueurs** et appuie sur **Entrée**. Laisse le terminal ouvert. Au premier lancement, une connexion Internet est nécessaire pour télécharger le jeu.
5. Dans **Minecraft Java 1.21.1**, ouvre **Multijoueur → Connexion directe**, saisis l’adresse communiquée en salle par la personne qui héberge la partie (port **25565**), puis clique sur **Rejoindre le serveur**.

## Repérer son lanceur

| Système | Fichier à ouvrir dans le dossier du projet |
| --- | --- |
| Windows | **Jouer à Minecraft - Windows.cmd** |
| macOS | **Jouer à Minecraft - Mac.app** |
| Linux | **Jouer à Minecraft - Linux.desktop** |

Dans l’explorateur ou le Finder, ouvre le fichier **Jouer à Minecraft -** suivi du nom de ton système. Les extensions peuvent être masquées. Garde-le dans le dossier du projet, à côté de `lancer.sh` et du `Dockerfile`. Si ton bureau Linux demande une confirmation la première fois, choisis **Autoriser le lancement** ou **Faire confiance et lancer**.

Une fenêtre te demande ton pseudo avant de démarrer le jeu. Choisis 3 à 16 lettres sans accent, chiffres ou caractères de soulignement (`_`), puis appuie sur **Entrée**. Ton dernier pseudo est prérempli au lancement suivant. **Annuler** ferme le lanceur. Sous Windows, cette fenêtre s’ouvre directement sur le bureau.

### Jouer en solo et retrouver ses mondes

Choisis **Solo** pour créer ou ouvrir un monde sur ton ordinateur. Le monde multijoueur de la promo est sauvegardé sur le PC serveur. Sous Windows et Linux, le volume Docker `minecraft-donnees` conserve tes mondes solo entre les lancements.

### Sur Windows

Si PowerShell signale que le script téléchargé est bloqué ou demande une signature, vérifie que le ZIP vient de ce dépôt. Dans les **Propriétés** du ZIP, coche **Débloquer** si cette option apparaît, valide puis extrais-le à nouveau.

Double-clique sur **Jouer à Minecraft - Windows.cmd**, saisis ton pseudo et clique sur **Jouer**. Si ta distribution WSL par défaut dispose de Bash, de WSLg et de Docker, Minecraft utilise une fenêtre de jeu. Sinon, le lanceur ouvre automatiquement le jeu dans ton navigateur sur une adresse locale. Clique dans le jeu pour utiliser le clavier et la souris. Garde le terminal ouvert et choisis **Quitter le jeu** dans Minecraft pour terminer.

Si tu vois `execvpe(bash) failed` avec une ancienne copie, ferme la fenêtre, extrais le nouveau ZIP dans un nouveau dossier et ouvre le lanceur de cette copie. Docker Desktop en mode conteneurs Linux suffit pour le mode navigateur, sans installer Ubuntu.

Si Docker affiche `"/suivre.sh": not found`, télécharge le [ZIP du client à jour](https://github.com/krmultipro/minecraft-cda9/archive/refs/heads/main.zip). Choisis **Extraire tout** dans un nouveau dossier, puis ouvre le lanceur Windows de ce dossier. Le lanceur retrouve tes mondes dans le volume Docker existant.

### Sur Mac

Copie le dossier complet sur le Mac, puis double-clique sur **Jouer à Minecraft - Mac.app** dans le Finder. Choisis ton pseudo et garde le Terminal ouvert. Le jeu tourne dans Docker et son bureau s’ouvre dans le navigateur à une adresse locale. Clique dans le jeu pour lui donner le clavier et la souris. Si la copie USB a perdu les droits d’exécution, ouvre un terminal dans le dossier extrait et lance une fois `chmod +x "Jouer à Minecraft - Mac.app/Contents/MacOS/jouer" Jouer-Mac.command`.

Le Mac utilise le volume Docker `minecraft-macos-donnees` pour ses sauvegardes. Choisis **Quitter le jeu** dans Minecraft pour enregistrer et fermer le conteneur. Si tu fermes uniquement l’onglet, un nouveau double-clic rouvre la session en cours.

### Progression sous Linux et dans la fenêtre WSL

Dans un terminal Linux ou WSL avec Python 3, une seule ligne suit l’image Debian, les paquets graphiques, PortableMC, puis Java et les fichiers du jeu. Le pourcentage concerne le transfert ou l’installation en cours. Quand le téléchargement fournit les tailles, la barre indique aussi les Mo reçus et le total. Pendant les étapes de durée inconnue, une animation indique que la préparation continue. En cas d’échec, le terminal garde les derniers messages. Sans Python 3 ou si la sortie est redirigée, le lanceur affiche les messages habituels.

Le lanceur utilise son propre conteneur, nommé `minecraft-portablemc-<UID>`. Un deuxième clic pendant la préparation laisse le premier lancement se terminer.

## Prérequis

- **Windows** — Windows 11 ou Windows 10 compatible avec Docker Desktop à jour, le moteur de conteneurs Linux capable d’exécuter les images `linux/amd64` et un navigateur. Pour utiliser la fenêtre WSL, active WSLg et l’intégration de ta distribution dans **Settings → Resources → WSL Integration**. [Configuration Docker](https://docs.docker.com/desktop/features/wsl/) · [Configuration WSLg](https://learn.microsoft.com/fr-fr/windows/wsl/tutorials/gui-apps)
- **macOS** — Docker Desktop à jour pour le processeur du Mac, et un navigateur de bureau. Le jeu utilise le rendu logiciel. Sur Apple Silicon, Docker doit pouvoir exécuter des conteneurs Linux `amd64` par émulation, ce qui peut réduire la fluidité. L’option **Use Rosetta for x86_64/amd64 emulation** est disponible avec **Apple Virtualization framework**. [Réglages Docker Desktop](https://docs.docker.com/desktop/settings-and-maintenance/settings/) · [Interface Webtop](https://docs.linuxserver.io/images/docker-webtop/)
- **Linux** — Docker Engine démarré et accessible à ton utilisateur, et une session graphique locale X11 ou Wayland avec XWayland et Zenity ou KDialog pour la saisie du pseudo.
- Une connexion Internet pour construire l’image, télécharger le jeu et son environnement Java au premier lancement.

Le lanceur utilise un pseudo local sans connexion à un compte Microsoft. [Projet PortableMC 5.0.6](https://github.com/theorzr/portablemc/releases/tag/v5.0.6)
