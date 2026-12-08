# Personnaliser Aura

> Avant de modifier le code du shell, regarde si
> [`~/.config/hypr/aura-perso.lua`](../README.md#configuration) suffit : ce
> fichier-là n'est jamais remplacé par une mise à jour, contrairement aux
> fichiers décrits ci-dessous.


Tout le shell est du texte, dans un seul dossier :

```
~/.config/quickshell/aura-shell/
```

Aucune compilation. Tu enregistres un fichier, l'interface se met à jour
en moins d'une seconde. Garde un terminal ouvert avec :

```
qs -p ~/.config/quickshell/aura-shell
```

Les erreurs s'y affichent avec le fichier et la ligne. Si tu casses quelque
chose, le shell te le dit et tu corriges — rien n'est perdu.

---

## Les changements d'une ligne

Tout est dans `Theme.qml`. Ouvre-le, change une valeur, enregistre, regarde.

| Ce que tu veux | La ligne | Essaie |
|---|---|---|
| Autres couleurs | `property color a1` et `a2` | `a1: "#ff6b9d"` et `a2: "#ffa94d"` |
| Barre plus haute | `property int barHeight: 38` | `44` |
| Coins plus ronds | `property int radius: 20` | `28`, ou `6` pour un style anguleux |
| Verre plus opaque | `glassOpacity: flat ? 0.92 : 0.13` | monte `0.13` vers `0.22` |
| Plus de grain | `property real grain` | `0.06` pour une matière très marquée |
| Reflet du bord plus net | `property real rimTop` | `0.80` |
| Rebond plus prononcé | `springPop: 3.4` / `dampPop: 0.26` | baisse `dampPop` à `0.18` |
| Tout plus rapide | `durFade` et `durMove` | divise-les par deux |
| Police | `property string font: "Inter"` | n'importe quelle police installée |

Change `dampPop` en premier. C'est la valeur qui transforme le plus la
sensation du bureau, et elle tient en un chiffre.

---

## Les changements de dix minutes

**Les apps du dock** — `Dock.qml`, propriété `pinned`, en haut du fichier.
Mets les identifiants `.desktop` que tu veux :

```bash
ls /usr/share/applications ~/.local/share/applications
```

**Le dock à gauche au lieu d'en bas** — `Dock.qml` :

```qml
anchors { left: true }       // au lieu de bottom: true
```

Puis remplace le `Row` par un `Column`, et dans la cloche de magnification,
utilise `point.position.y` au lieu de `.x`.

**Des bureaux en plus** — `Bar.qml`, le `Repeater { model: 5 }` et la largeur
`5 * 24 + 4 * 2 + 6`. Mets 8 partout, ajoute les raccourcis dans `aura.conf`.

**Une puce de plus dans la barre** — le composant `Chip` est déjà là :

```qml
Chip {
    icon: "📅"
    label: Qt.formatDateTime(new Date(), "ddd")
    onClicked: Sys.exec("gnome-calendar")
}
```

**Une donnée système de plus** — `Sys.qml`. Le modèle est toujours le même :
un `Process` ou un `FileView`, un `Timer` qui le relance, une propriété
exposée. Copie le bloc de la batterie et change le chemin.

---

## Les changements d'un week-end

Le shell est modulaire : chaque module est un fichier, branché dans
`shell.qml`. Tu peux en retirer un (commente sa ligne) ou en ajouter un.

Ce qui manque encore, par ordre de difficulté croissante :

1. **Un démon de notifications** — `Quickshell.Services.Notifications`
   remplace mako et te laisse dessiner tes propres cartes
2. **Un overlay de volume** — celui qui apparaît au milieu quand tu touches
   les touches du clavier
3. **Un écran de verrouillage** — `WlSessionLock`, pour remplacer hyprlock
4. **Une vue d'ensemble des bureaux** — celle du prototype web, avec les
   miniatures des vraies fenêtres (`ScreencopyView`)

Si tu veux attaquer l'un des quatre, dis-le-moi : je te donne la structure
de départ et tu la remplis.

---

## La règle de sécurité

Avant une grosse modification :

```bash
cp -r ~/.config/quickshell/aura-shell ~/aura-sauvegarde
```

Et si l'interface disparaît complètement, tu as toujours **Ctrl + Alt + F2**
pour un terminal, et `Super + Q` pour fermer une fenêtre bloquée.
