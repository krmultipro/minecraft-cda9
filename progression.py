"""Affiche la préparation de Minecraft sur une ligne du terminal Linux ou WSL."""

import re
import shutil
import subprocess
import sys
from collections import deque
from itertools import cycle
from threading import Event, Thread


ETAPES_JEU = {
    "load_hierarchy": "Version de Minecraft",
    "load_version": "Version de Minecraft",
    "loaded_libraries": "Bibliothèques de Minecraft",
    "assets_loading": "Fichiers du jeu",
    "assets_loaded": "Fichiers du jeu",
    "load_jvm": "Préparation de Java",
    "download_resources": "Téléchargement de Java et du jeu",
    "resources_downloaded": "Préparation du lancement",
    "launching": "Ouverture de Minecraft",
    "launched": "Minecraft démarré",
}


def barre(pourcentage):
    p = max(0, min(100, int(pourcentage)))
    remplis = p * 12 // 100
    return f"{'█' * remplis}{'░' * (12 - remplis)} {p} %"


def progression_jeu(ligne, etape):
    code, *champs = ligne.split("\t")
    if code in ETAPES_JEU:
        return ETAPES_JEU[code], ""
    if code == "download" and len(champs) >= 2:
        octets = re.fullmatch(r"(\d+)/(\d+)", champs[1])
        if octets:
            recus, total = map(int, octets.groups())
            if 0 < total and recus <= total:
                return etape, f"{barre(100 * recus / total)}  {recus / 1e6:.1f}/{total / 1e6:.1f} Mo"
            return etape, f"{recus / 1e6:.1f} Mo reçus"


def progression_image(ligne):
    # Avec BuildKit, chaque ligne peut commencer par un numéro d'étape et un temps.
    ligne = re.sub(r"^#\d+\s+(?:\d+(?:\.\d+)?\s+)?", "", ligne)
    couche = re.search(r"(?:sha256:[0-9a-f]+|Downloading).*?(\d+(?:\.\d+)?)([kMGT]?B)\s*/\s*(\d+(?:\.\d+)?)([kMGT]?B)", ligne, re.I)
    if couche:
        unites = {"B": 1, "KB": 1e3, "MB": 1e6, "GB": 1e9, "TB": 1e12}
        recus = float(couche[1]) * unites[couche[2].upper()]
        total = float(couche[3]) * unites[couche[4].upper()]
        if total > 0:
            return "Couche de l’image Debian", f"{barre(100 * recus / total)}  {recus / 1e6:.1f}/{total / 1e6:.1f} Mo"
    if "RUN curl" in ligne:
        return "Téléchargement de PortableMC", ""
    if "RUN apt-get" in ligne or ligne.startswith(("Get:", "Hit:", "Reading package lists")):
        return "Paquets Debian et bibliothèques graphiques", ""
    statut = re.match(r"(dlstatus|pmstatus):[^:]*:([\d.]+):", ligne)
    if statut:
        action = "Téléchargement des paquets" if statut[1] == "dlstatus" else "Installation des paquets"
        return action, barre(float(statut[2]))
    if ligne.startswith(("Unpacking ", "Setting up ", "Preparing to unpack")):
        return "Installation des bibliothèques", ""
    if "exporting to image" in ligne or "RUN useradd" in ligne:
        return "Finalisation de l’image", ""


def executer(mode, commande):
    etat = ("Image Debian" if mode == "image" else "Préparation de Minecraft", "")
    termine = Event()
    dernieres = deque(maxlen=10)

    def afficher():
        for symbole in cycle("⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"):
            titre, detail = etat
            largeur = shutil.get_terminal_size().columns
            texte = f"{symbole}  {titre}  {detail}".rstrip()
            print("\r\033[2K" + texte[:max(1, largeur - 1)], end="", flush=True)
            if termine.wait(0.15):
                break

    with subprocess.Popen(commande, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                          text=True, encoding="utf-8", errors="replace") as processus:
        animation = Thread(target=afficher, daemon=True)
        animation.start()
        try:
            for sortie in processus.stdout:
                ligne = sortie.rstrip()
                if not ligne:
                    continue
                if mode == "image":
                    changement = progression_image(ligne)
                else:
                    changement = progression_jeu(ligne, etat[0])
                if changement:
                    etat = changement
                if ligne == "launched" or ligne.startswith("launched\t"):
                    termine.set()
                    animation.join()
                    print("\r\033[2K✓  Minecraft démarré", flush=True)
                # Les arguments Java peuvent contenir des informations de session.
                if ligne.split("\t", 1)[0] not in {"jvm_args", "loaded_class_files", "loaded_natives_files"}:
                    dernieres.append(ligne[:800])
            code = processus.wait()
        finally:
            termine.set()
            animation.join()
            print("\r\033[2K", end="", flush=True)
    if code:
        print("Le lancement a échoué.", *dernieres, sep="\n", file=sys.stderr)
    return code if code >= 0 else 128 - code


if __name__ == "__main__":
    try:
        sys.exit(executer(sys.argv[1], sys.argv[2:]))
    except KeyboardInterrupt:
        sys.exit(130)
