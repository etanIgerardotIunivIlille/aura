# Contribuer

Aura est un logiciel libre sous [GPL-3.0-or-later](LICENSE). Les contributions
sont les bienvenues.

## Signaler un problème

Ouvre une *issue* en précisant :

- la distribution, la version d'Hyprland (`hyprctl version`) et de Quickshell
  (`quickshell --version`) ;
- ce que tu faisais et ce qui s'est passé ;
- les dernières lignes de `~/.cache/aura-shell.log`.

## Proposer du code

En ouvrant une *pull request*, tu acceptes que ta contribution soit publiée
sous GPL-3.0-or-later, comme le reste du projet. Tu gardes le droit d'auteur
sur ce que tu écris.

Avant d'envoyer :

```sh
./lint.sh
```

Un seul fichier QML invalide empêche tout le shell de démarrer, donc la
vérification de syntaxe n'est pas optionnelle. L'intégration continue la refait
de son côté.

### Conventions

- Tout nouveau fichier porte l'en-tête SPDX :

  ```
  // SPDX-FileCopyrightText: © 2026 <ton nom>
  // SPDX-License-Identifier: GPL-3.0-or-later
  ```

- Tout composant est déclaré dans `qmldir`, sans quoi il reste introuvable.
- Les chaînes visibles par l'utilisateur sont en français.
- Les singletons partagés sont `Theme`, `Sys`, `Ui`, `Settings`, `Winman`,
  `Notifs`, `Legal`, `GameMode`, `SysInfo`.

## Forker

Rien à demander : la licence t'y autorise. Garde les mentions de copyright,
signale tes modifications, et publie ta version sous la même licence.

## Publier une version

```sh
./version.sh 8.2
```

Le script met à jour `Legal.qml`, `ControlCenter.qml` et le badge du README,
puis rappelle ce qui reste : l'entrée dans `CHANGELOG.md`, le lint, le commit
et le tag.

```sh
./lint.sh
git add -A && git commit -m "Aura 8.2"
git tag -a v8.2 -m "Aura 8.2"
git push && git push --tags
```

Le tag poussé, la release se crée sur GitHub depuis l'onglet **Releases**, en
reprenant l'entrée du CHANGELOG.

## Contact

etangerardot900@gmail.com
