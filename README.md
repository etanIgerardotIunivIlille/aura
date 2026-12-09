<div align="center">

# Aura

**Un environnement de bureau pour Linux, écrit en QML.**

Barre, dock, lanceur, notifications, panneaux de réglages — construits à la main
par-dessus [Hyprland](https://hyprland.org) avec
[Quickshell](https://quickshell.org).

![Version](https://img.shields.io/badge/version-8.1-5e9eff)
![Licence](https://img.shields.io/badge/licence-GPL--3.0--or--later-5e9eff)
![Plateforme](https://img.shields.io/badge/plateforme-Linux%20%C2%B7%20Wayland-111)

<img src="docs/screenshots/bureau.png" width="900"
     alt="Le bureau Aura au repos : en haut une barre sombre arrondie avec les cinq espaces de travail à gauche, l'heure au centre, et les puces d'état à droite ; en bas un dock flottant de quatre icônes ; fond d'écran de triangles bleus et turquoise">

</div>

---

## Ce que c'est

Aura n'est pas un thème posé sur un bureau existant. C'est le bureau : chaque
élément à l'écran est écrit en QML et parle directement au système.

La barre lit les vrais espaces de travail d'Hyprland. Le dock liste les vraies
fenêtres ouvertes. Le lanceur ouvre les vraies applications installées. Aura
s'enregistre lui-même comme serveur de notifications sur le bus D-Bus, et les
affiche dans son propre langage visuel.

`mako` reste installé, non pas comme démon principal, mais comme filet : si le
service d'Aura ne démarre pas, `start.sh` le relance, et les notifications
continuent d'arriver au lieu de disparaître en silence. Les deux ne tournent
jamais ensemble — `start.sh` arrête `mako` avant de lancer Aura et ne le
remet qu'à la sortie, et l'installeur désactive son service utilisateur.
Paramètres → Notifications indique lequel des deux est actif.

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

<table>
<tr>
<td width="50%">
<img src="docs/screenshots/lanceur.png"
     alt="Le lanceur ouvert au centre de l'écran : le champ de recherche contient « 20 km en miles » et le résultat affiché dessous indique 12.427 miles, avec la mention Entrée pour copier">
<p align="center"><sub>Le lanceur convertit les unités, hors ligne</sub></p>
</td>
<td width="50%">
<img src="docs/screenshots/parametres.png"
     alt="L'application Paramètres : colonne de dix catégories à gauche, section Apparence ouverte à droite avec les interrupteurs Thème clair et Masquer le dock, le choix de taille du dock, les cinq couleurs d'accent et les vignettes de fond d'écran">
<p align="center"><sub>Les Paramètres, section Apparence</sub></p>
</td>
</tr>
<tr>
<td width="50%">
<img src="docs/screenshots/notifications.png"
     alt="Le centre de notifications ouvert à droite de l'écran, par-dessus un gestionnaire de fichiers : trois notifications de captures d'écran enregistrées, avec l'heure et le chemin du fichier">
<p align="center"><sub>Le centre de notifications</sub></p>
</td>
<td width="50%" valign="middle">
<img src="docs/screenshots/dock.png"
     alt="Gros plan sur le dock : quatre icônes dont deux agrandies par le passage de la souris, avec un point sous les applications ouvertes">
<p align="center"><sub>Le dock, icônes agrandies au survol</sub></p>
</td>
</tr>
</table>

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

### Mettre à jour

Une fois le dépôt cloné, les versions suivantes se récupèrent sans rien
retélécharger :

```sh
cd aura
git pull
./install.sh
~/.config/quickshell/aura-shell/start.sh --restart
```

Tes réglages et tes raccourcis personnels survivent — voir
[Configuration](#configuration).

### Dépendances

Sur Arch et dérivés, `install.sh` installe tout ce tableau. `quickshell` n'étant
pas dans les dépôts officiels, il est traité à part — voir ci-dessus.

**Nécessaires au fonctionnement**

| Rôle | Paquets |
|---|---|
| Compositeur et moteur | `hyprland` `quickshell` `qt6-base` `qt6-declarative` `qt6-wayland` |
| Intégration bureau | `xdg-desktop-portal-hyprland` |
| Polices | `ttf-jetbrains-mono-nerd` `inter-font` |
| Son | `pipewire` `wireplumber` |
| Écran et session | `brightnessctl` `hypridle` `hyprlock` `hyprsunset` |
| Réseau | `networkmanager` `bluez` `bluez-utils` |
| Presse-papier | `wl-clipboard` `cliphist` |
| Notifications | `libnotify` `mako` |
| Terminal par défaut | `foot` |

**Utiles, mais Aura fonctionne sans**

Chacun ne désactive que sa propre fonction ; rien d'autre ne casse.

| Paquet | Ce qu'on perd sans lui |
|---|---|
| `grim` `slurp` | Les captures d'écran |
| `wf-recorder` | L'enregistrement de l'écran |
| `hyprpicker` | La pipette de couleur |
| `playerctl` | Les commandes du lecteur en cours |
| `curl` | La météo |
| `swww` | Le changement de fond d'écran |
| `power-profiles-daemon` | Les profils d'alimentation |
| `pacman-contrib` | La puce des mises à jour en attente |
| `pavucontrol` `blueman` | Les réglages audio et Bluetooth avancés |

**Lancés par des raccourcis, jamais installés**

`btop` (`Super + Maj + T`) et `nm-connection-editor` (`Super + Maj + I`) sont
appelés s'ils existent. Installe-les si tu veux ces deux raccourcis.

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

## Limites connues

Aura est développé et utilisé sur une seule configuration. Ce qui suit n'est
pas une liste de défauts connus, mais une liste honnête de ce qui n'a jamais
été vérifié ailleurs.

**Testé** — CachyOS, Hyprland 0.57, Quickshell 0.3, Qt 6.9, un écran unique en
1366 × 768, carte graphique AMD intégrée, deux cœurs.

**Jamais vérifié**

- Les autres distributions. L'installeur gère Arch et ses dérivés ; la branche
  Fedora installe les paquets mais ne sait pas obtenir Quickshell.
- Le multi-écran. La barre et le dock sont déclarés une fois, sans `Variants`
  sur les écrans : avec deux moniteurs, leur comportement est inconnu.
- Les écrans à haute densité et la mise à l'échelle. Les tailles sont en
  pixels, sans facteur d'échelle.
- Les résolutions très larges ou très hautes. La barre s'adapte à trois paliers
  de largeur, calibrés sur un écran de 1366 pixels.
- Les claviers non AZERTY pour les raccourcis de bureaux.
- Les autres compositeurs. Aura dépend de l'IPC d'Hyprland et ne fonctionnera
  pas sur Sway ou River.

**Connu et assumé**

- Un seul fichier QML invalide empêche tout le shell de démarrer. C'est la
  nature de QML ; `lint.sh` et la vérification de l'installeur existent pour
  cette raison.
- Les réglages de l'apparence des fenêtres passent par `hyprctl` et ne
  survivent pas à un `hyprctl reload`.
- L'historique des notifications vit en mémoire : il est vidé si le shell
  redémarre.

**Signaler un bogue utilement**

Ouvre une issue avec la distribution, la sortie de `hyprctl version` et de
`quickshell --version`, ce que tu faisais, et les dernières lignes de
`~/.cache/aura-shell.log`. Si l'interface ne démarre plus, la sortie de
`./lint.sh` vaut tous les paragraphes.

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
