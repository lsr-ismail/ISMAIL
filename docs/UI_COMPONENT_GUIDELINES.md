# BETONIA — Dimensions et styles des composants

| Composant | Règle |
|---|---|
| Bouton d'action | hauteur 32 px (ajustée à la police), largeur 120 / 140 / 160 selon le libellé |
| Bouton principal / secondaire / destructif | voir `UI_DESIGN_SYSTEM.md` ; coins arrondis 4 px |
| Boutons de validation | en bas à droite de la fenêtre, ancrés Bas + Droite |
| Icônes | 32 × 32 |
| Tableau | ligne 26 px, en-tête 30 px, colonnes ≥ largeur de l'en-tête, dernière colonne absorbe l'espace libre |
| Étiquettes | centrées verticalement sur leur champ, alignées sur la colonne de gauche |
| Titre de fenêtre | `BETONIA — Nom` ; aucun titre dupliqué dans la page |
| Plein écran | contenu mis à l'échelle (1,0–1,8), jamais coupé ; tableaux sans changement de police |

Contrôle automatisé : l'outil `Outils/AuditIHM` ouvre chaque écran, mesure tous les composants et signale
`HORS_CONTENEUR`, `CHEVAUCHE`, `TEXTE_COUPE`.
