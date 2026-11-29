# BETONIA — Historique des modifications d'interface

## 2026-11-29 — branche `feature/ui-charte`
- `Charte.vb` : design system central (palette, style de tableau, style de bouton arrondi 4 px, accent `#0B3D5C`).
- Tous les tableaux : en-tête gris foncé unique ; colonnes jamais plus étroites que leur en-tête.
- Boutons : style commun ; les couleurs fonctionnelles posées par les écrans sont conservées.
- DPI : passage en Per-Monitor V2 (`MyApplication.Adaptation.vb`). **À tester à 125 / 150 %.**
- Titres des fenêtres construites en code : préfixe `BETONIA —`.
- Outil `AuditIHM` : applique la charte avant la capture.

## Avant la branche (sur `main`)
- Plein écran : tableaux sans colonnes coupées (police des tableaux conservée, poids de colonnes selon le contenu).
- Marque BETONIA : logo et titres, titres de page dupliqués masqués.
- Dimensions : boutons, étiquettes, ancrages (`docs/AUDIT_DIMENSIONS.md`).
- Orthographe de l'interface ; simulateur S7-1200 ; base de données reconstruite.
- Thème gris complet retiré à ta demande (conservé dans le tag `version-theme-gris`).
