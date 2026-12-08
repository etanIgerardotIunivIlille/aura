<div align="center">

# Aura

**Un environnement de bureau pour Linux, écrit en QML.**

Barre, dock, lanceur, notifications, panneaux de réglages — construits à la main
par-dessus [Hyprland](https://hyprland.org) avec
[Quickshell](https://quickshell.org).

![Version](https://img.shields.io/badge/version-8.0-5e9eff)
![Licence](https://img.shields.io/badge/licence-GPL--3.0--or--later-5e9eff)
![Plateforme](https://img.shields.io/badge/plateforme-Linux%20%C2%B7%20Wayland-111)

</div>

---

## Ce que c'est

Aura n'est pas un thème posé sur un bureau existant. C'est le bureau : chaque
élément à l'écran est écrit en QML et parle directement au système.

La barre lit les vrais espaces de travail d'Hyprland. Le dock liste les vraies
fenêtres ouvertes. Le lanceur ouvre les vraies applications installées. Les
notifications passent par le service D-Bus standard, pas par un démon externe.

L'identité visuelle tient en un fichier, `Glass.qml` : une teinte très diluée,
deux lignes de lumière sur les bords, un grain, une ombre. Tout le reste s'y
réfère.

## Ce qu'il y a dedans

**Barre** — espaces de travail, fenêtre active, horloge et calendrier, zone de
notification, lecteur en cours, puces d'état (Wi-Fi, son, batterie, processeur,
mémoire, température, débit réseau, disque, météo, mises à jour).

**Dock** — barre des tâches à la manière de Windows : les fenêtres réduites s'y
rangent et reviennent au clic, les applications épinglées restent, magnification
au survol, masquage automatique en option.

**Lanceur** (`Super + Espace`) — recherche d'applications classée par usage,
calculatrice, conversion d'unités hors ligne, recherche web, exécution de
commandes.

**Notifications** — bulles assorties au reste, boutons d'action, historique de
cinquante messages, mode « ne pas déranger » qui garde tout sans rien afficher.

**Paramètres** (`Super + I`) — dix sections : apparence, fenêtres, son, réseau,
énergie, écran et captures, notifications, performance, système, à propos.

**Et aussi** — centre de contrôle, vue d'ensemble des fenêtres, panneaux Wi-Fi et
Bluetooth, sélecteur de périphérique audio, presse-papier, notes, emoji, moniteur
de processus, prévision météo, captures et enregistrement d'écran, pipette de
couleur, écran de verrouillage, menu d'alimentation, aide-mémoire des raccourcis.

## Installation

Testé sur **CachyOS** avec **Hyprland 0.57** et **Quickshell 0.3**.

```sh
git clone https://github.com/etanIgerardotIunivIlille/aura.git
cd aura
chmod +x install.sh
./install.sh
```

L'installeur vérifie la syntaxe de tous les fichiers QML avant de toucher à quoi
que ce soit : si quelque chose ne compile pas, il s'arrête et laisse
l'installation précédente intacte.

Puis, dans la session Hyprland :

```sh
~/.config/quickshell/aura-shell/start.sh --restart
```

### Dépendances

Installées automatiquement par `install.sh` sur Arch et dérivés.

| Rôle | Paquets |
|---|---|
| Base | `hyprland` `quickshell` `qt6-declarative` |
| Son | `pipewire` `wireplumber` `pavucontrol` |
| Écran | `brightnessctl` `hyprsunset` `hypridle` `hyprlock` |
| Réseau | `networkmanager` `bluez` `bluez-utils` `blueman` |
| Captures | `grim` `slurp` `wf-recorder` `hyprpicker` |
| Divers | `wl-clipboard` `cliphist` `libnotify` `playerctl` `curl` `jq` |
| Optionnel | `power-profiles-daemon` `swww` `pacman-contrib` |

## Raccourcis

`Super + K` affiche la liste complète, avec un filtre ; elle est aussi dans
[docs/raccourcis.md](docs/raccourcis.md). Les principaux :

| Touches | Action |
|---|---|
| `Super + Espace` | Lanceur |
| `Super + I` | Paramètres |
| `Super + C` | Centre de contrôle |
| `Super + Tab` | Vue d'ensemble des fenêtres |
| `Super + Maj + N` | Centre de notifications |
| `Super + Entrée` | Terminal |
| `Super + Q` | Fermer la fenêtre |
| `Super + H` | Réduire |
| `Super + Alt + flèches` | Accrocher à un bord |
| `Super + Maj + S` | Capture d'une zone |
| `Super + L` | Verrouiller |
| `Super + Échap` | Menu d'alimentation |

## Configuration

Deux endroits t'appartiennent, et aucune mise à jour n'y touche.

**`~/.config/aura/settings.json`** — thème, couleur d'accent, applications
épinglées, taille du dock, notes, préférences. Écrit par l'interface ; une copie
datée est faite à chaque installation.

**`~/.config/hypr/aura-perso.lua`** — tes raccourcis et tes règles Hyprland. Ce
fichier est chargé en dernier, donc ce qu'il contient l'emporte sur les réglages
d'Aura :

```lua
AuraBind("SUPER + J", hl.dsp.exec_cmd("firefox"))
AuraUnbind("SUPER + O")
```

En revanche `~/.config/hypr/aura.lua` appartient à Aura et est remplacé à chaque
installation. Une copie est gardée si tu l'avais modifié.

## Développement

```sh
./lint.sh                              # vérifie la syntaxe de tous les .qml
qs -p ~/.config/quickshell/aura-shell  # lance le shell, erreurs en console
```

Les erreurs de la session en cours sont dans `~/.cache/aura-shell.log`, et
lisibles depuis l'interface : Paramètres → Système → Journal.

Un seul fichier QML qui ne compile pas empêche tout le shell de démarrer. Passer
`lint.sh` avant de relancer évite l'écran vide.

### Organisation

| Fichier | Rôle |
|---|---|
| `shell.qml` | point d'entrée, assemble les fenêtres et les raccourcis |
| `Theme.qml` | couleurs, tailles, durées, mode léger |
| `Sys.qml` | état de la machine : son, batterie, réseau, processus |
| `Winman.qml` | fenêtres : réduire, restaurer, fermer, épingler |
| `Settings.qml` | lecture et écriture des préférences |
| `Notifs.qml` | service de notifications et historique |
| `Glass.qml` | la surface de verre dont tout hérite |
| `hypr/aura.lua` | configuration Hyprland : animations, raccourcis |

Pour modifier le shell lui-même, voir
[docs/personnaliser.md](docs/personnaliser.md).

## Performance

Aura tourne sur une machine à deux cœurs avec un graphique intégré. Le **mode
léger** s'active tout seul en dessous de quatre cœurs et éteint ce qui coûte
cher à dessiner : grain, ombres, halo, magnification du dock. Il se force dans
les deux sens depuis Paramètres → Performance, ou avec `Super + Ctrl + L`.

## Licence

Aura est un **logiciel libre**, publié sous
[GNU General Public License v3.0 ou ultérieure](LICENSE).

Copyright © 2026 Etan Gerardot

Vous pouvez l'utiliser pour n'importe quel usage, lire tout son code, le
modifier et le redistribuer. Si vous distribuez une version modifiée, elle doit
rester libre sous la même licence, avec son code source disponible et vos
changements signalés. Modifier Aura pour votre usage personnel n'impose rien.

```
Aura — environnement de bureau pour Linux
Copyright © 2026 Etan Gerardot

Ce programme est un logiciel libre : vous pouvez le redistribuer et le
modifier selon les termes de la GNU General Public License telle que publiée
par la Free Software Foundation, soit la version 3, soit (à votre choix)
toute version ultérieure.

Ce programme est distribué dans l'espoir qu'il sera utile, mais SANS AUCUNE
GARANTIE, sans même la garantie implicite de QUALITÉ MARCHANDE ou
d'ADÉQUATION À UN USAGE PARTICULIER. Voyez la GNU General Public License
pour plus de détails.

Vous devriez avoir reçu une copie de la GNU General Public License avec ce
programme. Si ce n'est pas le cas, voyez <https://www.gnu.org/licenses/>.
```

Chaque fichier source porte son identifiant normalisé :

```
SPDX-FileCopyrightText: © 2026 Etan Gerardot
SPDX-License-Identifier: GPL-3.0-or-later
```

Aura s'appuie sur des logiciels tiers qui gardent chacun leur propre licence —
Hyprland (BSD-3-Clause), Quickshell (LGPL-3.0), Qt 6 (LGPL-3.0), le noyau Linux
(GPL-2.0) et d'autres, toutes compatibles avec la GPL-3.0. Le détail est dans
[THIRD-PARTY-LICENSES.md](THIRD-PARTY-LICENSES.md).
