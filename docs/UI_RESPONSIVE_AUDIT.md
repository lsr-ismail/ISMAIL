# BETONIA — Audit du redimensionnement et du DPI

## Ce qui a été réellement testé

- Ouverture de **79 écrans sur 79** par l'outil `AuditIHM` avec la charte et l'adaptation activées : 0 erreur.
- Captures vérifiées visuellement : Stocks, Factures, Synoptique, Dosage manuel (fenêtre agrandie pour Stocks et Factures).
- Correction des colonnes de tableaux en plein écran (Stocks : colonnes complètes, plus de texte coupé).

## Ce qui n'a PAS été testé

- Résolutions 1366×768, 1600×900, 2560×1440 : non testées.
- Mise à l'échelle Windows 125 % et 150 % avec le mode Per-Monitor V2 : **non testée**. Les fenêtres utilisent
  `AutoScaleMode.Font`, ce qui est favorable, mais aucune capture à ces échelles n'a été faite.
- Réduction progressive de la taille des fenêtres : non testée.
- Connexion réelle ERP ↔ simulateur sur le port 102 : non vérifiée dans cette session.

## Anomalies de mise en page restantes (mesure `HORS_CONTENEUR`, fenêtre à sa taille de conception)

Assistance___PLC (btnResetAlarme), beton (Button2–5), Bons_de_Pompage (grille), Configuration_Automate (GroupBox4,
TabControl1), Configuration_centrale (Label20, Label49, txtT_VidangeBasculeADJ, btnModeDemarrage texte coupé),
Configuration_générale (Label20), Devis (btnNouveau, grille), FrmLicence (lblExpiration), Historique_Gachees,
Normes (grille), PanelMain (lblNiveauS1/S2), Pièces (grille), Planification_Demands (7 composants).

Ces écrans nécessitent un traitement individuel avec captures avant/après.
