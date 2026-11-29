# Audit des dimensions, du positionnement et de l'alignement

*Chapitre du rapport d'audit — état **AVANT** correction. Mesures réalisées avec `Outils/AuditIHM` (lecture seule) sur l'ERP compilé ; données brutes dans `docs/audit_ihm/avant/`.*

## 1. Périmètre et méthode

| Élément | Valeur |
|---|---|
| Écrans (classes Form) recensés | 78 |
| Écrans mesurés | **74** (tous les onglets ont été activés un par un) |
| Écrans non mesurables | **4** : `Bons_de_livraison`, `FrmRecherche`, `Matériaux`, `Planning_camions` (une boîte d'erreur bloque l'ouverture — probablement une colonne SQL absente de la base reconstruite) |
| Écrans **vides** (aucun composant : maquettes non terminées) | **23** (Statistiques ×6, Autorisations ×3, Maintenance ×2, Rapports, Raisons, Raccourcis, DBChantiers, DBVClients, Liste de devis, Ajustement de stock, Détails des livraisons, Demandes de dosage, Assistance ×2…) |
| Composants relevés | **3 121** (1 414 libellés, 968 champs texte, **425 boutons**, 94 listes déroulantes, 44 tableaux, 23 sélecteurs de date, 19 cases à cocher, 70 images, 9 onglets…) |

Pour chaque composant : position, taille, conteneur, ancrage, police, et trois contrôles automatiques : **sortie du conteneur**, **chevauchement avec un voisin**, **texte coupé**. Les écrans dessinés par le code (Configuration silos, Marche forcée) sont mesurés comme les autres ; le Synoptique et l'écran principal sont des images + composants superposés.

Limites : seuls les composants visibles à l'ouverture sont mesurés (hors fenêtres ouvertes plus tard par des boutons) ; les boîtes `MessageBox` ne sont pas auditées.

## 2. Constats — dimensions

### 2.1 Boutons (425)

| Hauteur | Nb | Observation |
|---|---|---|
| 29 px | 121 | boutons de formulaires récents |
| **61 px** | **183** | **barres d'actions CRUD (AJOUTER, EDITE, SUPRIME, RECHERCHE, Imprimer, Actualiser) : plus de deux fois la hauteur d'un champ (27 px)** |
| 34–45 px | 58 | tailles intermédiaires sans logique |
| 54–63 px | 22 | variantes de la barre CRUD |
| **74–100 px** | **13** | **boutons « gros »** (ex. Connecter 217×93, Valider 180×100) |
| 20 px | 8 | boutons + / − de l'heure de planification, plus petits qu'un champ |

Largeurs : 70–99 px (128 boutons), 130–199 px (229), 200+ px (9), < 40 px (25 boutons : flèches et + / −).

**Même fonction, tailles différentes** (même bouton, d'un écran à l'autre) :

| Fonction | Boutons | Tailles différentes | Tailles les plus fréquentes |
|---|---|---|---|
| EDITE | 25 | **13** | 178×61 (10), 137×61 (3), 140×61 (2), 136×35, 145×61… |
| Imprimer | 28 | **13** | 178×61 (11), 137×61 (3), 140×61 (3), 147×61 (2)… |
| Actualiser | 32 | **16** | 178×61 (11), 137×61, 140×61, 178×37, 178×93… |
| Nouveau | 22 | 11 | 178×61 (10), 137×61, 178×37… |
| RECHERCHE | 21 | 10 | 178×61 (10), 137×61, 140×60… |
| SUPRIME | 27 | 13 | 178×61 (10), 137×61, 147×61, 178×37… |
| AJOUTER | 24 | 12 | 178×61 (10), 140×61 (3), 137×61 (2)… |
| ENREGISTRER | 6 | 5 | 178×37, 140×61, 178×93, 148×56, 178×82 |
| VALIDER | 7 | 6 | 94×29, 140×61, 180×100, 178×37, 123×56, 83×31 |
| FERMER | 4 | 4 | 115×55, 80×30, 123×56, 120×34 |

### 2.2 Champs, listes, cases

- Champs texte : **27 px (910)**, 39 px (48), 25 / 36 / 41 / 47 px (8) → très homogène, quelques exceptions.
- Listes déroulantes : 28 px (92) ; sélecteurs de date : 27 px (21) + 36 px (2) ; cases à cocher : 24 px (14) + 17 px (5).
- Polices : Segoe UI 9 pt (2 105 composants), 10,2 pt (620), 12 / 13 / 14 / 15 pt (274), **Arial 9 pt (39)** : mélange de familles et de 8 tailles.

### 2.3 Fenêtres

- 72 écrans redimensionnables, 2 boîtes fixes ; **taille d'ouverture identique pour presque tous : 1082×723 px**, quelle que soit la résolution de l'écran : sur grand écran, l'écran reste dans le coin.
- Hors les 23 écrans vides, les composants occupent en général la surface disponible ; `Configuration_Automate` (onglets imbriqués) dépasse en largeur.

## 3. Constats — positionnement et alignement

| Contrôle | Résultat |
|---|---|
| Rangées de ≥ 3 boutons | 42 relevées ; **6 non alignées** (haut différent de 1 à 24 px : Alarmes machine, Assistance registre, camions, Configuration Automate, Planification demandes) ; 2 avec des hauteurs différentes dans la même rangée |
| Espacement horizontal entre boutons voisins | médiane **6 px** ; répartition : 6–11 px (141), 0–5 px (20), 12–39 px (4), 40–79 px (3), **≥ 80 px (15)**, **chevauchement (3)** → deux systèmes d'espacement mêlés |
| Libellé / champ (808 paires) | centrés : **274 (34 %)** ; écart 1–3 px : 317 ; **écart > 3 px : 217 (27 %)** |
| Boutons **Valider / Enregistrer / Annuler / Fermer** (22 relevés) | haut-droite 6, bas-droite 4, haut-centre 3, haut-gauche 3, bas-centre 2, milieu-droite 2, milieu-centre 2 → **7 emplacements différents** : aucune règle commune |

### 3.1 Anomalies détectées (80 composants)

| Type d'anomalie | Composants | Écrans |
|---|---|---|
| Sort de son conteneur | 37 | 18 |
| Chevauche un voisin | 44 | 10 |
| Texte coupé | 3 | 3 |

| Écran | Fichier concerné | Sorties du conteneur | Chevauchements | Textes coupés |
|---|---|---|---|---|
| Configuration_Automate | Configuration Automate.Designer.vb | 2 | 20 | 0 |
| Planification_Demands | Planification Demands.Designer.vb | 9 | 1 | 0 |
| Formules | Formules.Designer.vb | 0 | 7 | 0 |
| Historique_Gachees |  | 2 | 4 | 0 |
| Configuration_centrale | Configuration centrale.Designer.vb | 3 | 3 | 1 |
| beton | beton.Designer.vb | 4 | 0 | 0 |
| Fiche_planning | Fiche planning.Designer.vb | 0 | 4 | 0 |
| PanelMain | panelmain.Designer.vb | 2 | 0 | 1 |
| Articles | Articles.Designer.vb | 2 | 1 | 0 |
| Synoptique | Synoptique.Designer.vb | 2 | 0 | 1 |
| Devis | Devis.Designer.vb | 2 | 2 | 0 |
| Planification_Production | Planification Production.Designer.vb | 0 | 1 | 0 |
| Références_commerciales | Références commerciales.Designer.vb | 0 | 1 | 0 |
| Pièces | Pièces.Designer.vb | 1 | 0 | 0 |
| Alarmes_machine | Alarmes machine.Designer.vb | 1 | 0 | 0 |
| Normes | Normes.Designer.vb | 1 | 0 | 0 |
| Chantiers | Chantiers.Designer.vb | 1 | 0 | 0 |
| Bons_de_Pompage | Bons de Pompage.Designer.vb | 1 | 0 | 0 |
| Assistance___PLC | Assistance - PLC.Designer.vb | 1 | 0 | 0 |
| FrmLicence | FrmLicence.Designer.vb | 1 | 0 | 0 |
| Factures | Factures.Designer.vb | 1 | 0 | 0 |
| Configuration_générale | Configuration générale.Designer.vb | 1 | 0 | 0 |


Textes coupés : `btnModeDemarrage` « CPU non connecté » (203×54, Configuration centrale), libellé « eau » 96×16 (écran principal et Synoptique). Principaux chevauchements : onglets de Configuration Automate (20), libellés trop longs sur des champs (Configuration centrale, Formules), titres derrière des boutons (Fiche planning), groupes de Planification demandes (9).

## 4. Charte de dimensions proposée (à valider)

Principe : **grille de 4 px** (toute dimension et tout espacement sont des multiples de 4). Deux boutons de même fonction et de même importance ont **exactement** la même taille ; des boutons d'importance différente ont des tailles différentes.

### 4.1 Boutons

| Catégorie | Usage | Dimensions |
|---|---|---|
| **Action standard** | barres d'actions (AJOUTER, EDITE, SUPRIME, RECHERCHE, Imprimer, Actualiser, Nouveau…) | **120 × 32 px** (140 si le texte dépasse, jamais plus) |
| **Validation d'écran** | Valider, Enregistrer, Confirmer (principal) | **120 × 32 px**, mis en avant (style principal) |
| **Annulation / fermeture** | Annuler, Abandonner, Fermer, Quitter (secondaires) | **120 × 32 px** |
| **Bouton d'icône / pas** | +, −, ◄, ►, « … », rechercher | **32 × 32 px** (carré) |
| **Bouton long** | texte long sur une ligne (« Départ cycle », « Arrêt d'urgence ») | 160 × 32 px |
| **Commande de conduite** (Synoptique, Marche forcée) | gros boutons d'exploitation tactile | conservés (sens métier), cf. § 4.6 |

Interdits : hauteur > 40 px hors boutons de conduite, hauteur < 28 px, boutons de largeur < 32 px.

### 4.2 Champs et libellés

- Champs texte, listes déroulantes, sélecteurs de date : **28 px** de haut. Cases à cocher : 24 px.
- **Libellé centré verticalement sur son champ** (écart 0), 8 px entre le libellé et le champ.
- Pas vertical entre deux rangées de champs : **36 px** (28 + 8). Polices : **Segoe UI 9 pt** (texte courant), 12 pt (sous-titres), 14 pt (titres) ; Arial supprimée.

### 4.3 Marges et espacements

| Élément | Valeur |
|---|---|
| Marge extérieure de la fenêtre | 16 px |
| Espacement entre boutons voisins | **8 px** |
| Espacement entre groupes | 16 px |
| Marge interne des panneaux / groupes | 12 px |

### 4.4 Positionnement des boutons

- **Barre d'actions** (CRUD) : en haut, alignée à gauche, 8 px entre boutons, tous au même `Top`.
- **Valider / Enregistrer, Annuler, Fermer** : toujours **en bas à droite**, sur une même ligne, ordre de droite à gauche : **Valider** (principal), **Annuler**, **Fermer**. Ancrés bas-droite : ils suivent la fenêtre.
- Le bouton principal est le plus proche du coin ; jamais de bouton de fermeture au centre.

### 4.5 Fenêtres et organisation

- Les écrans de gestion s'ouvrent à **90 % de la zone de travail**, centrés, redimensionnables ; tableaux et onglets ancrés sur tous les bords, boutons d'angle ancrés à droite.
- Disposition : **actions en haut**, formulaire à gauche, tableau à droite (comme les écrans Clients / Chantiers).
- Dispositions automatiques privilégiées : barres d'actions et lignes de boutons dans un `FlowLayoutPanel` (espacement 8 px automatique), formulaires de champs en `TableLayoutPanel` (libellé / champ) quand l'écran s'y prête ; sinon positions normalisées sur la grille.

### 4.6 Hors périmètre de la normalisation

Synoptique, écran principal, Marche forcée, Assistance PLC : positions liées au dessin du process ; seuls les débordements et textes coupés y sont corrigés. Les **23 écrans vides** (maquettes) ne sont pas touchés.

## 5. Plan de correction (après validation)

1. **Barres d'actions** (≈ 25 écrans) : tous les boutons au gabarit 120×32, même `Top`, espacement 8 px.
2. **Boutons de validation / fermeture** : gabarit 120×32, bas-droite, ancrés.
3. **Boutons d'icône** : 32×32 (Planification demandes : + / − de l'heure aujourd'hui 20–26 px).
4. **Libellés / champs** : centrage vertical ; correction des 217 écarts > 3 px.
5. **Débordements et chevauchements** : 37 + 44 composants (liste § 3.1).
6. **Fenêtres** : ouverture à 90 % de la zone de travail ; ancrage des tableaux et onglets.
7. **Vérification** : relance de `Outils/AuditIHM` après chaque lot ; objectif **0** sortie de conteneur, **0** chevauchement, **0** texte coupé, **1 seule taille** par fonction de bouton ; captures avant / après.
8. Chaque correction modifie **uniquement** les propriétés de position, taille et ancrage dans les fichiers `*.Designer.vb` : aucun code métier, aucune requête, aucun nom de contrôle ne change.

## 6. Résultats avant / après

| Indicateur | Avant | Après (objectif) |
|---|---|---|
| Tailles différentes d'un même bouton (ex. EDITE) | 13 | 1 |
| Boutons de plus de 40 px de haut (hors conduite) | ≈ 215 | 0 |
| Libellés centrés sur leur champ | 34 % | 100 % |
| Emplacements différents de Valider / Annuler / Fermer | 7 | 1 |
| Composants hors conteneur | 37 | 0 |
| Composants qui se chevauchent | 44 | 0 |
| Textes coupés | 3 | 0 |

*La colonne « Après » sera remplie par la nouvelle mesure une fois les corrections appliquées.*