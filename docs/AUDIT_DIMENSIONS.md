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
- 13 écrans n'occupent que quelques pour cent de leur surface : ce sont les écrans vides ; les autres n'ont pas été jugés sur ce critère.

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

## 5. Corrections réalisées

Outils (dans ``Outils/``) : ``Corriger-Dimensions.ps1`` (gabarits, alignements, ancrages), ``Appliquer-Marque.ps1`` (logo, titres), ``AuditIHM`` (mesure avant / après). Seuls sont modifiés : position, taille, ancrage, ``WindowState``, ``Icon`` et ``Text`` de la fenêtre, ``Visible`` des titres répétés — jamais un nom de contrôle, une requête ou du code métier. Tout changement qui aurait fait chevaucher deux composants est **annulé automatiquement** (journal : ``NON APPLIQUE``).

| Correction | Détail |
|---|---|
| Boutons d'action | 120 × 32 px (140 / 160 si le texte l'exige, hauteur adaptée aux polices plus grandes), espacement 8 px, centrés sur la rangée |
| Boutons d'icône (+, −, ◄, ►) | 32 × 32 px (annulé là où cela aurait chevauché un voisin : heures de Planification demandes) |
| Valider / Annuler / Fermer isolés | placés en bas à droite, ancrés (Planification demandes…) |
| Libellés | centrés verticalement sur leur champ ; colonnes alignées à gauche |
| Grands composants | tableaux, onglets, groupes ancrés aux bords ; ils laissent la place aux libellés qui les recouvraient |
| Fenêtres | 71 fenêtres s'ouvrent agrandies ; le contenu est mis à l'échelle de l'écran (§ 5.1) |
| Marque | logo BETONIA dans la barre de titre des 79 fenêtres et comme icône de l'application ; titres « BETONIA — nom de l'écran » (78) ; titre répété dans la page masqué (63 écrans) |
| Base de données | tables et colonnes manquantes ajoutées (``Database/04_Corrections.sql``) : les 4 écrans qui s'ouvraient mal (Bons de livraison, Matériaux, Planning camions, Éléments / Articles / Commentaires…) s'ouvrent maintenant |

### 5.1 Adaptation du contenu à la taille de l'écran (``AdaptationEcran.vb``)

Les écrans étaient dessinés en tailles fixes (≈ 1082 × 723 px) : agrandis, le contenu restait dans le coin en haut à gauche. Désormais, à l'agrandissement d'une fenêtre, tout le contenu (positions, tailles, polices) est mis à l'échelle proportionnellement (facteur = min(largeur / largeur de conception, hauteur / hauteur de conception), borné de 1,0 à 1,8) ; l'espace restant sur l'autre axe est absorbé par les composants ancrés. Mécanisme central (balayage des fenêtres ouvertes), donc **il survit à la régénération des fichiers Designer par Visual Studio**. Exclus : écrans de conduite (Synoptique, écran principal, Marche forcée, Assistance PLC, paramétrage), boîtes modales, petites fenêtres.

## 6. Résultats avant / après (mesurés avec ``Outils/AuditIHM`` sur 77 écrans)

Mesures de conception (sans adaptation à l'écran).

| Indicateur | Avant | Après |
|---|---|---|
| Hauteur la plus fréquente des boutons | 61 px (204 boutons) | **32 px (332 boutons)** |
| Boutons de plus de 40 px de haut (hors conduite) | 233 | **14** (écrans vides ou construits en code, voir § 7) |
| Tailles différentes d'un même bouton : EDITE / Imprimer / Actualiser | 15 / 15 / 18 | **2 / 2 / 4** |
| AJOUTER / SUPRIME / RECHERCHE | 14 / 15 / 11 | **1 / 1 / 1** |
| Libellés centrés sur leur champ (écart ≤ 1 px) | 48 % (408 / 855) | **100 % (833 / 836)** |
| Composants hors de leur conteneur | 38 | 29 (dont 22 dans les écrans de conduite) |
| Composants qui se chevauchent | 84 | 76 (dont 40 dans les écrans de conduite) |
| Textes coupés | 3 | 3 (écran principal, Synoptique : libellé « eau » ; Configuration centrale : bouton d'état) |
| Fenêtres ouvertes agrandies | 0 | 71 |
| Fenêtres avec le logo | 0 | 79 |

## 7. Anomalies restantes (honnêteté)

| Écran | Anomalies | Cause / suite |
|---|---|---|
| Configuration Automate | 21 | 600+ composants dans des onglets imbriqués, libellés longs recouvrant leurs champs : demande une refonte dédiée (non faite) |
| Synoptique, écran principal | 20 + 20 | exclus volontairement : positions liées au dessin de la centrale |
| Planification demandes | 8 | groupes dont le contenu dépasse ; boutons + / − de l'heure non redimensionnés (collision) |
| Historique des gâchées | 6 | contrôles créés par le code (non traités par les Designer) |
| Formules, Configuration centrale | 5 + 5 | libellés longs recouvrant des champs |
| Fiche planning | 4 | titres larges superposés aux boutons de date |
| Devis, beton, Pièces, autres | 3 + 3 + 1… | « beton » est un écran de maquette (boutons « Button1 »…) ; Devis : collision avec la zone de recherche |
| Form_ConfirmationBL, FrmLicence, FrmRecherche | — | interfaces construites en code : boutons de 55 à 74 px non modifiés (code non touché) ; FrmRecherche s'ouvre seulement avec des paramètres : non mesuré |
| Valider / Annuler / Fermer | 7 emplacements | seuls les boutons isolés ont été placés en bas à droite ; ceux qui font partie d'une barre d'actions du haut y restent (même gabarit) |
| 23 écrans vides | — | maquettes non terminées : non touchées |

Limites de la vérification : mesures faites par un outil automatique et par captures d'écran, pas par un test utilisateur. Les fenêtres ouvertes par des boutons et les ``MessageBox`` n'ont pas été auditées.