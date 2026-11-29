# BETONIA — Palette de couleurs

Valeurs définies dans `Charte.vb` (modifier là, pas ailleurs).

| Rôle | HEX | RGB |
|---|---|---|
| Fond de fenêtre | `#F0F0F0` | 240, 240, 240 |
| Zone de contenu / cellules | `#FFFFFF` | 255, 255, 255 |
| Texte principal | `#1F1F1F` | 31, 31, 31 |
| Texte secondaire | `#5A5A5A` | 90, 90, 90 |
| Bordure | `#A0A0A0` | 160, 160, 160 |
| Accent (boutons principaux) — marine du logo | `#0B3D5C` | 11, 61, 92 |
| Accent au survol | `#1A5278` | 26, 82, 120 |
| En-tête de tableau | `#404040` | 64, 64, 64 |
| Texte d'en-tête | `#FFFFFF` | 255, 255, 255 |
| Ligne alternée | `#F5F5F5` | 245, 245, 245 |
| Ligne sélectionnée | `#D9E2EC` | 217, 226, 236 |
| Quadrillage | `#D0D0D0` | 208, 208, 208 |
| Bouton : fond / survol / appui | `#FAFAFA` / `#E6EBF0` / `#D9E2EC` | |
| Action destructive | `#8B1A1A` | 139, 26, 26 |
| Élément désactivé | `#8A8A8A` | 138, 138, 138 |

## Couleurs fonctionnelles (non gérées par la charte)

Posées par les écrans de conduite et conservées telles quelles : vert (marche / auto), orange (attente / confirmation),
rouge (annulation / arrêt / alarme), bleu (marche forcée), jaune (consignes et lignes en alerte).
Une couleur posée sur un contrôle par un écran est considérée comme fonctionnelle et n'est pas écrasée.

## Contrastes

Texte blanc sur `#0B3D5C` et sur `#404040` : contraste supérieur à 9:1 (conforme WCAG AA). Les autres couples
(texte principal sur fond de fenêtre, sur ligne alternée, sur ligne sélectionnée) dépassent 12:1.
Le contraste des couleurs fonctionnelles n'a pas été mesuré.
