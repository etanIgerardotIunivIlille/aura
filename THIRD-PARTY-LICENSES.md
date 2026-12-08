# Composants tiers — Aura

Aura — Copyright © 2026 Etan Gerardot
Licence : **GPL-3.0-or-later** (voir `LICENSE`)
Contact : etangerardot900@gmail.com

Aura est un environnement de bureau qui s'installe au-dessus d'un système
GNU/Linux existant. Ce document distingue le code d'Aura de celui des projets
tiers sur lesquels il s'appuie, et indique comment obtenir les sources de
chacun.

---

## 1. Le code d'Aura

Tous les fichiers de ce dépôt — `*.qml`, `qmldir`, `hypr/aura.lua`,
`hypr/hyprlock.conf`, `install.sh`, `start.sh`, `screenshot.sh`, `lint.sh`,
`grain.png` et la documentation — sont écrits par l'auteur et placés sous
**GNU General Public License version 3 ou ultérieure**.

Chaque fichier source porte l'identifiant normalisé correspondant :

```
SPDX-FileCopyrightText: © 2026 Etan Gerardot
SPDX-License-Identifier: GPL-3.0-or-later
```

Une exception : `hypr/aura-perso.lua` est un gabarit destiné à être réécrit
par l'utilisateur sur sa propre machine. Son contenu personnel lui appartient.

### Ce que cela implique

Vous pouvez utiliser, étudier, modifier et redistribuer Aura. Si vous en
distribuez une version, modifiée ou non, vous devez fournir le code source
correspondant, conserver les mentions de licence, signaler vos modifications,
et placer votre version sous GPL-3.0 ou ultérieure.

L'usage privé n'impose rien : modifier Aura pour soi, sans le distribuer, est
entièrement libre.

### Compatibilité avec les composants utilisés

Aura est interprété par Quickshell, lui-même sous LGPL-3.0, et s'appuie sur
Qt 6 (LGPL-3.0) et Hyprland (BSD-3-Clause). La GPL-3.0 est compatible avec ces
trois licences : la LGPL-3.0 autorise explicitement la redistribution de
l'ouvrage combiné sous GPL-3.0, et la BSD-3-Clause, permissive, s'intègre sans
difficulté.

---

## 2. Composants tiers

Aucun de ces projets n'appartient à l'auteur. Ils ne sont pas redistribués
avec Aura : ils sont installés depuis les dépôts de la distribution.

### Noyau et base système

| Composant | Licence | Rôle |
|---|---|---|
| Noyau Linux | GPL-2.0-only (avec l'exception d'appel système) | noyau du système |
| CachyOS / Arch Linux | mixte, par paquet | distribution hôte |
| systemd | LGPL-2.1-or-later | init, services, `systemd-boot` |
| Outils GNU (coreutils, bash, grep, sed, findutils) | GPL-3.0-or-later | commandes de base, scripts |
| glibc | LGPL-2.1-or-later | bibliothèque C |
| util-linux | GPL-2.0, LGPL-2.1, BSD selon l'outil | outils disque et système |

### Affichage et compositeur

| Composant | Licence | Rôle |
|---|---|---|
| Hyprland | BSD-3-Clause | compositeur Wayland |
| wlroots | MIT | briques du compositeur |
| Wayland / wayland-protocols | MIT | protocole d'affichage |
| Mesa | MIT | pilotes graphiques OpenGL / Vulkan |
| SDDM | GPL-2.0-or-later | écran de connexion |
| xdg-desktop-portal-hyprland | MIT | partage d'écran, sélecteurs de fichiers |

### Interface

| Composant | Licence | Rôle |
|---|---|---|
| Quickshell | LGPL-3.0-only | moteur du shell, types QML |
| Qt 6 (Core, Gui, Quick, Wayland) | LGPL-3.0 ou GPL-3.0, au choix | bibliothèque graphique |
| JetBrainsMono Nerd Font | SIL OFL 1.1 | police à chasse fixe |
| Inter | SIL OFL 1.1 | police d'interface |

### Services utilisés par le shell

| Composant | Licence | Rôle |
|---|---|---|
| PipeWire / WirePlumber | MIT | audio, lecture du volume |
| NetworkManager (`nmcli`) | GPL-2.0-or-later | état du réseau |
| brightnessctl | MIT | luminosité de l'écran |
| mako | MIT | notifications |
| wl-clipboard | GPL-2.0-or-later | presse-papier |
| grim, slurp | MIT | captures d'écran |
| hyprlock | BSD-3-Clause | verrouillage de session |
| foot | MIT | terminal |

Les icônes d'applications proviennent du thème d'icônes installé sur le
système et de chaque application ; elles restent soumises à leurs propres
licences.

---

## 3. Obtenir les sources

### Celles d'Aura

Le code source complet d'Aura est ce dépôt. Il est également installé en clair
sur chaque machine, dans `~/.config/quickshell/aura-shell/` : les fichiers QML
sont du texte, lus tels quels au démarrage. Rien n'est compilé, rien n'est
caché.

### Celles des composants tiers

Ces composants ne sont pas redistribués avec Aura : ils sont installés depuis
les dépôts de la distribution, qui fournissent déjà leurs sources.

| Projet | Sources |
|---|---|
| Noyau Linux | <https://www.kernel.org/> · <https://git.kernel.org/> |
| Paquets CachyOS | <https://github.com/CachyOS> |
| Paquets Arch Linux | <https://gitlab.archlinux.org/archlinux/packaging> |
| Projet GNU | <https://ftp.gnu.org/gnu/> |
| Hyprland | <https://github.com/hyprwm/Hyprland> |
| Quickshell | <https://git.outfoxxed.me/quickshell/quickshell> |
| Qt 6 | <https://code.qt.io/> |

Sur une machine où Aura est installé, la version exacte et la source d'un
paquet s'obtiennent avec `pacman -Qi <paquet>` et `pkgctl repo clone <paquet>`.

Pour toute question sur ce document : **etangerardot900@gmail.com**
