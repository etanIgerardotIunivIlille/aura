# Raccourcis clavier

`Super + K` ouvre cette liste dans l'interface, avec un filtre.

## Fenêtres

| Touches | Action |
|---|---|
| `Super + Q` | Fermer la fenêtre |
| `Super + H` | Réduire |
| `Super + D` | Afficher le bureau |
| `Super + F` | Plein écran |
| `Super + V` | Fenêtre flottante |
| `Super + Maj + C` | Centrer |
| `Super + P` | Épingler |
| `Super + Ctrl + T` | Toujours au-dessus |
| `Super + O` / `Super + Maj + O` | Opacité de la fenêtre |
| `Alt + Tab` | Fenêtre suivante |
| `Super + Tab` | Vue d'ensemble |
| `Super + flèches` | Changer de fenêtre |
| `Super + Maj + flèches` | Déplacer la fenêtre |
| `Super + Ctrl + flèches` | Redimensionner |
| `Super + Alt + flèches` | Accrocher à un bord |

## Bureaux

| Touches | Action |
|---|---|
| `Super + 1` … `5` | Aller au bureau |
| `Super + Maj + 1` … `5` | Y envoyer la fenêtre |
| Molette sur la barre ou le dock | Bureau suivant |

## Shell

| Touches | Action |
|---|---|
| `Super + Espace` | Lanceur |
| `Super + I` | Paramètres |
| `Super + C` | Centre de contrôle |
| `Super + K` | Aide-mémoire |
| `Super + Échap` | Menu d'alimentation |
| `Super + N` | Notes rapides |
| `Super + Maj + V` | Presse-papier |
| `Super + Maj + N` | Centre de notifications |
| `Super + Ctrl + D` | Ne pas déranger |
| `Super + W` | Réseaux et appareils |
| `Super + A` | Son et appareils |
| `Super + Maj + P` | Moniteur de processus |
| `Super + Ctrl + E` | Emoji |
| `Super + Maj + M` | Prévision météo |
| `Super + Ctrl + P` | Mode présentation |
| `Super + Ctrl + L` | Mode léger |
| `Super + B` | Mode nuit |
| `Super + M` | Couper le micro |
| `Super + L` | Verrouiller |
| `Super + R` | Relancer la barre |
| `Super + Ctrl + R` | Recharger la configuration |

## Applications

| Touches | Action |
|---|---|
| `Super + Entrée` | Terminal |
| `Super + E` | Fichiers |
| `Super + Maj + B` | Navigateur |
| `Super + Maj + T` | Moniteur système |
| `Super + Maj + A` | Mixeur audio |

## Captures et média

| Touches | Action |
|---|---|
| `Super + Maj + S` | Zone à la souris |
| `Super + Maj + W` | Fenêtre active |
| `Impr. écran` | Tout l'écran |
| `Super + Maj + D` | Capture dans trois secondes |
| `Super + Maj + R` | Enregistrer l'écran |
| `Super + Maj + K` | Pipette de couleur |
| `Super + ,` / `Super + .` | Volume fin |

## Les tiens

Ajoute les tiens dans `~/.config/hypr/aura-perso.lua`, que les mises à jour ne
remplacent jamais :

```lua
AuraBind("SUPER + J", hl.dsp.exec_cmd("firefox"))
AuraUnbind("SUPER + O")
```
