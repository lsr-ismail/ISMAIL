# BETONIA — Inventaire et état des fenêtres

Source : `docs/audit_ihm/` et l'outil `Outils/AuditIHM` (`AuditIHM.dll --liste central.dll` donne la liste complète).

- 81 fichiers `*.Designer.vb` ; 79 types de fenêtre instanciables, tous ouverts avec succès (2026-11-29).
- 10 fenêtres construites en code : Clients, Form_Erreurs, Form_TableDB71, Historique_Gachees, Frm_Config_Automate,
  Frm_Config_Case, Frm_ParamEquipement, Frm_StockElement, Form_ChoixImpressionBL, Form_Test_Synoptique.
- ≈ 600 appels `MsgBox` / `MessageBox` (textes déjà passés en revue pour l'orthographe).

## Suivi par fenêtre

| Statut | Fenêtres |
|---|---|
| Titre BETONIA + logo, tableaux et boutons aux normes, ouverture testée | l'ensemble des 79 écrans |
| Test visuel normal + plein écran effectué | Stocks, Factures |
| Test visuel normal effectué (conduite) | Synoptique, Dosage_manuel |
| Problème restant (dépassement ou texte coupé) | voir la liste dans `UI_RESPONSIVE_AUDIT.md` |
| Non testé en plein écran, 125 %, 150 % | tous les autres |

La fiche détaillée à 12 champs par fenêtre n'est pas encore produite ; la mesure brute de chaque composant est
générée à la demande par `AuditIHM` (CSV).
