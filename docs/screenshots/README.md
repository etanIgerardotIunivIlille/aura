# Captures d'écran

Les captures affichées dans le README du projet.

| Fichier | Ce qu'elle montre | État |
|---|---|---|
| `bureau.png` | Le bureau au repos, barre et dock | ✅ |
| `lanceur.png` | Le lanceur, conversion d'unités en cours | ✅ |
| `parametres.png` | L'application Paramètres, section Apparence | ✅ |
| `notifications.png` | Le centre de notifications | ✅ |
| `dock.png` | Le dock de près, magnification visible | ✅ |
| `mode-leger.png` | Le même cadrage que `bureau.png`, mode léger actif | manquante |

La dernière est facultative. Elle sert à montrer honnêtement ce que le mode
léger retire : grain, ombres, halo, magnification du dock.

## Comment les prendre

`Super + Maj + S` pour une zone, `Impr. écran` pour l'écran entier. Les fichiers
arrivent dans `~/Images/Captures`.

Pour le dock et les notifications, la capture différée est plus pratique :
`Super + Maj + D` laisse trois secondes pour placer la souris.

## Avant de les publier

**Vérifie qu'aucune information personnelle n'est visible.** C'est le seul point
de cette page qui compte vraiment. Une capture de bureau en montre plus qu'on ne
croit :

- le nom du réseau Wi-Fi dans la barre ;
- les titres des fenêtres ouvertes — documents, conversations, onglets ;
- les noms de fichiers dans un gestionnaire ou un terminal ;
- les notifications en attente, et leur contenu ;
- le nom d'utilisateur dans une invite de commande ;
- les icônes de la zone de notification, qui révèlent les logiciels installés.

Le plus simple est de préparer un bureau propre avant de capturer : fermer ce
qui ne sert pas, ouvrir une ou deux fenêtres neutres, et regarder la barre de
droite à gauche avant de valider.

## Format

- **PNG**, sans compression destructrice.
- **Résolution native de l'écran**, sans redimensionner. Le README limite
  l'affichage à 900 pixels de large, le fichier peut être plus grand.
- Sous 500 Ko par fichier si possible. `oxipng -o4` ou `pngquant` réduisent
  beaucoup sans différence visible.
- Pas de bordure, pas d'ombre ajoutée, pas de cadre de navigateur.

## Texte alternatif

Chaque image du README porte déjà un texte alternatif en français dans les
balises commentées. Si tu changes ce qu'une capture montre, change aussi ce
texte : c'est ce que lisent les personnes qui n'affichent pas les images.
