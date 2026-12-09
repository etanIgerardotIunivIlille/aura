# Notes de version — v8.0

Brouillon prêt à coller dans une release GitHub. Aucun tag n'a été créé : la
publication reste à faire à la main.

---

## Aura 8.0

Premier dépôt public. Aura est un environnement de bureau pour Linux écrit en
QML, posé sur Hyprland : barre, dock, lanceur, notifications et panneaux de
réglages, tout est écrit à la main et parle directement au système.

### Ce qu'il y a dans cette version

**Logiciel libre.** Aura passe sous GNU GPL-3.0-or-later. Le code est lisible,
modifiable et redistribuable ; les versions modifiées doivent rester libres.

**Une application Paramètres** en dix sections, où chaque réglage porte une
phrase qui dit à quoi il sert. Le centre de contrôle, lui, garde ce qu'on
bascule tous les jours.

**Des notifications natives.** Aura s'enregistre comme serveur de notifications
sur D-Bus : bulles assorties au reste du bureau, boutons d'action, historique
de cinquante messages, mode « ne pas déranger » qui garde tout sans rien
afficher. `mako` reste en filet si le service ne démarre pas.

**Un mode léger**, activé tout seul sous quatre cœurs, qui éteint le grain, les
ombres, le halo et la magnification du dock. Il vient d'une passe de
performance qui a supprimé trois rendus hors écran par surface affichée.

**Des réglages qui survivent aux mises à jour.** Ils vivent dans
`~/.config/aura/`, hors du dossier que l'installation remplace, avec une copie
datée à chaque passage. Les raccourcis personnels vont dans
`~/.config/hypr/aura-perso.lua`, jamais écrasé.

**Et aussi** : vue d'ensemble des fenêtres, panneaux Wi-Fi et Bluetooth,
sélecteur de périphérique audio, presse-papier, notes, emoji, moniteur de
processus, météo sur trois jours, captures et enregistrement d'écran, pipette
de couleur, écran de verrouillage assorti, accrochage des fenêtres aux bords.

### Installation

```sh
git clone https://github.com/etanIgerardotIunivIlille/aura.git
cd aura
chmod +x install.sh
./install.sh
~/.config/quickshell/aura-shell/start.sh --restart
```

L'installeur vérifie la syntaxe de tous les fichiers QML avant de remplacer
quoi que ce soit : si l'un d'eux ne compile pas, il s'arrête et laisse
l'installation précédente intacte.

Il demande ton accord avant d'ajouter Chaotic-AUR, et n'ajoute rien si tu
refuses.

### Plateforme testée

CachyOS, Hyprland 0.57, Quickshell 0.3, Qt 6.9, un écran en 1366 × 768, carte
graphique AMD intégrée, deux cœurs.

### Limites connues

- Le multi-écran n'a jamais été testé : la barre et le dock sont déclarés une
  fois, sans `Variants` sur les écrans.
- Les écrans à haute densité et la mise à l'échelle ne sont pas gérés : les
  tailles sont en pixels.
- La branche Fedora de l'installeur pose les paquets mais ne sait pas obtenir
  Quickshell.
- Aura dépend de l'IPC d'Hyprland et ne fonctionnera pas sur un autre
  compositeur.
- Un seul fichier QML invalide empêche tout le shell de démarrer. `lint.sh`
  existe pour cette raison.

La liste complète est dans le README.

### Signaler un problème

Ouvre une issue avec ta distribution, la sortie de `hyprctl version` et de
`quickshell --version`, ce que tu faisais, et les dernières lignes de
`~/.cache/aura-shell.log`.
