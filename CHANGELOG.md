# Journal des versions

Les dates suivent le format AAAA-MM-JJ.

Les versions 4.0 à 8.0 ont été développées localement, avant la publication du
dépôt : leurs dates sont celles du développement, pas celles de publications
GitHub. Il n'existe pas de tag pour ces versions.

## 8.2 — 2026-12-09

- L'installation du shell est atomique : les fichiers sont montés à côté puis
  basculés d'un seul mouvement. Un `Ctrl+C` en cours de route ne laisse plus
  d'installation à moitié écrite — l'interface en place reste intacte
- L'installeur vérifie en fin de course les trois voies du démarrage
  automatique et dit laquelle est en place
- Les scripts ne sont plus copiés deux fois

## 8.1 — 2026-12-09

Passe de correction sur la présentation et la robustesse, sans changement de
comportement du bureau.

- `install.sh` demande un accord explicite avant d'ajouter Chaotic-AUR, avec
  « non » par défaut. Le dépôt tiers était ajouté sans question sur une machine
  modeste, et avec « oui » par défaut ailleurs. En cas de refus, la
  compilation AUR prend le relais ; si elle échoue, le script s'arrête avant
  d'avoir touché à la configuration Hyprland
- `lint.sh` échoue bruyamment quand `qmllint` est introuvable, au lieu de
  conclure que tout est valide
- Ajout réel du `.gitignore` et de l'intégration continue annoncés en 8.0
- Le tableau des dépendances du README correspond à ce qu'installe le script,
  séparé entre nécessaire et optionnel
- Le rôle de `mako` comme filet de secours est documenté
- `jq` retiré : installé mais utilisé nulle part
- Nouvelle section « Limites connues » : plateforme testée, ce qui ne l'a
  jamais été, comment signaler un bogue
- `docs/screenshots/README.md` : les captures à prendre et les informations
  personnelles à vérifier avant publication
- Quatre alertes shellcheck corrigées dans `install.sh`
- Les cinq captures d'écran intégrées au README, avec textes alternatifs
- `version.sh` : met à jour le numéro de version aux trois endroits où il
  figure, et rappelle ce qui reste à faire

## 8.0 — 2026-12-08

- **Aura devient un logiciel libre, sous GNU GPL-3.0-or-later.** L'ancienne
  licence propriétaire est remplacée par le texte officiel de la FSF
- En-têtes SPDX normalisés sur tous les fichiers source
- `THIRD-PARTY-LICENSES.md` revu : compatibilité GPL-3.0 avec Quickshell
  (LGPL-3.0), Qt 6 (LGPL-3.0) et Hyprland (BSD-3-Clause)
- Licence visible dans l'interface : Paramètres → À propos, et panneau dédié

## 7.8 — 2026-12-08

- Dépôt préparé pour GitHub : README, CHANGELOG, CONTRIBUTING, documentation
  dans `docs/`. Le `.gitignore` et l'intégration continue annoncés ici
  n'étaient pas dans le dépôt publié ; ils arrivent en 8.1
- Commentaires de développement retirés de tous les fichiers ; les en-têtes de
  copyright sont conservés, ainsi que les explications de `aura-perso.lua`

## 7.7 — 2026-12-08

- Les réglages vivent dans `~/.config/aura/`, hors du dossier remplacé à
  l'installation ; reprise automatique depuis l'ancien emplacement
- Nouveau fichier `~/.config/hypr/aura-perso.lua`, jamais écrasé, chargé en
  dernier, avec les aides `AuraBind` et `AuraUnbind`
- `hyprlock.conf` modifié n'est plus remplacé : la nouvelle version arrive à côté
- Sauvegarde, restauration et remise à zéro des réglages depuis l'interface
- Copie datée des réglages à chaque installation, les cinq dernières conservées

## 7.6 — 2026-12-08

- Correction d'une accolade manquante qui empêchait le shell de démarrer
- `install.sh` vérifie la syntaxe de tous les fichiers QML avant d'installer et
  s'interrompt plutôt que de remplacer une installation qui fonctionne
- Ajout de `lint.sh`

## 7.5 — 2026-12-08

- Application **Paramètres** (`Super + I`) : dix sections, réglages expliqués
- Centre de contrôle réduit de moitié, recentré sur les bascules quotidiennes
- Nouveau composant `SetRow` : interrupteur, choix, action ou information

## 7.0 — 2026-12-08

- Passe de performance : suppression de trois rendus hors écran par surface
  (grain peint en JavaScript, ombre floutée, halo suivant le curseur)
- Relevé système groupé en un seul appel au lieu de six
- **Mode léger**, activé automatiquement sous quatre cœurs
- Correction : les commandes système lancées coup sur coup s'écrasaient
- Conversion d'unités hors ligne dans le lanceur, filtre dans l'aide-mémoire,
  capture différée, verrouillage automatique, mode nuit automatique

## 6.0 — 2026-12-08

- **Notifications natives** : bulles, actions, historique, ne pas déranger
- Panneau **Son** avec choix des périphériques et déplacement des flux ouverts
- Écran de verrouillage assorti
- Menu contextuel du dock avec les actions des fichiers `.desktop`
- Accrochage des fenêtres aux bords, alerte de batterie faible, visite de
  bienvenue

## 5.0 — 2026-12-07

- Presse-papier, notes rapides, emoji, moniteur de processus, menu
  d'alimentation, prévision météo, horloges du monde
- Profils d'alimentation, débit réseau, espace disque, temps d'écran
- Noms d'applications corrigés, lecture robuste de la batterie, météo en français

## 4.0 et avant — 2026-12-06

- Barre, dock façon barre des tâches, lanceur, centre de contrôle
- Gestion complète des fenêtres par adresse, sans dépendre du focus
- Panneaux Wi-Fi et Bluetooth, mode Jeu, captures d'écran
- Licence, composants tiers et mentions légales intégrés à l'interface
