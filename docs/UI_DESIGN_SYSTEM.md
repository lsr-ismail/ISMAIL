# BETONIA — Design system (charte graphique unique)

> Branche : `feature/ui-charte`. Dernière mise à jour : 2026-11-29.

## Où modifier l'apparence ?

**Un seul fichier : `Charte.vb`.** Toutes les couleurs, polices et dimensions communes y sont définies.
Le style est appliqué automatiquement à toutes les fenêtres ouvertes (balayage toutes les 250 ms dans
`AdaptationEcran.vb`), y compris les fenêtres construites en code et les boîtes modales. Il survit à la
régénération des fichiers `*.Designer.vb` par Visual Studio.

## Technologie

VB.NET, WinForms, .NET 8 (`net8.0-windows`). Pas de WPF/XAML : les « ressources de style » WPF n'existent pas ;
`Charte.vb` en tient lieu.

## Principes

1. Garder la base visuelle existante (fond gris clair Windows, Segoe UI). Pas de thème radical.
2. Une seule teinte d'en-tête de tableau, un seul style de bouton.
3. Les couleurs fonctionnelles (états, alarmes, commandes) ne sont jamais écrasées : un bouton dont la couleur
   est posée par l'écran la conserve (Marche forcée, Planning journalier, boutons de l'écran Dosage manuel…),
   de même que les couleurs posées sur une ligne ou une cellule (ex. ligne en alerte du tableau Stocks).
4. Aucune information importante n'est portée par la couleur seule (le texte reste toujours présent).

## Composants

| Composant | Règle | Où |
|---|---|---|
| Tableau | en-tête `#404040` texte blanc gras 10 pt ; lignes blanches / `#F5F5F5` ; sélection `#D9E2EC` ; ligne 26 px, en-tête 30 px ; colonnes jamais plus étroites que leur en-tête | `Charte.AppliquerTableau` |
| Bouton secondaire | fond `#FAFAFA`, bordure `#A0A0A0`, survol `#E6EBF0`, appui `#D9E2EC`, coins arrondis 4 px | `Charte.AppliquerBouton` |
| Bouton principal | fond `#0B3D5C`, texte blanc, survol `#1A5278` ; reconnu par son libellé (Valider, Enregistrer, Nouveau, Ajouter, Créer, OK, Appliquer, Lancer, Démarrer) | idem |
| Bouton destructif | texte et bordure `#8B1A1A` ; reconnu par son libellé (Supprimer, Suppr., Effacer) | idem |
| Dimensions des boutons | 120 × 32 / 140 / 160 de largeur, validation en bas à droite | `Outils/Corriger-Dimensions.ps1` |
| Titre de fenêtre | `BETONIA — Nom de l'écran`, logo en icône ; pas de titre répété dans la page | `Outils/Appliquer-Marque.ps1` |
| Plein écran | le contenu suit la taille (facteur 1,0 à 1,8) ; les tableaux gardent leur police et répartissent leurs colonnes selon leur contenu | `AdaptationEcran.vb` |
| DPI | Per-Monitor V2 (`MyApplication.Adaptation.vb`) | |

Voir aussi `UI_COLOR_PALETTE.md`, `UI_TYPOGRAPHY.md`, `UI_COMPONENT_GUIDELINES.md`.

## Limites connues

- `Charte.vb` couvre les tableaux et les boutons. Champs de saisie, listes déroulantes et cases à cocher gardent le
  rendu Windows (cohérent entre écrans) ; ils ne sont pas restylés.
- Le test à 125 % et 150 % de mise à l'échelle Windows n'a **pas** été exécuté (voir `UI_RESPONSIVE_AUDIT.md`).
