/* =====================================================================
   CORRECTIONS DU SCHEMA RECONSTRUIT (04)
   Elements decouverts en ouvrant les ecrans de l'ERP (journal erreurs.log : "Invalid column name",
   "Invalid object name"). Script IDEMPOTENT : relancable sans erreur, ne supprime aucune donnee.
   Sources : Matériaux.vb, Produits.vb, Articles.vb, Commentaires.vb, Éléments à bétonner.vb,
             Bons de livraison.vb, Planning camions.vb, Configuration silos.vb, Synoptique.vb.
   ===================================================================== */
USE CentraleBeton;
GO

/* ───── Cases : colonnes lues par Synoptique / Configuration silos (anciens noms conserves) ───── */
IF COL_LENGTH('dbo.Cases','CodeMateriau') IS NULL ALTER TABLE dbo.Cases ADD CodeMateriau NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.Cases','CapaciteKg')   IS NULL ALTER TABLE dbo.Cases ADD CapaciteKg   FLOAT NOT NULL CONSTRAINT DF_Cases_CapaciteKg   DEFAULT 0;
IF COL_LENGTH('dbo.Cases','NiveauKg')     IS NULL ALTER TABLE dbo.Cases ADD NiveauKg     FLOAT NOT NULL CONSTRAINT DF_Cases_NiveauKg     DEFAULT 0;
IF COL_LENGTH('dbo.Cases','SeuilAlerteKg')IS NULL ALTER TABLE dbo.Cases ADD SeuilAlerteKg FLOAT NOT NULL CONSTRAINT DF_Cases_SeuilAlerteKg DEFAULT 0;
IF COL_LENGTH('dbo.Cases','Hygrometrie')  IS NULL ALTER TABLE dbo.Cases ADD Hygrometrie  FLOAT NOT NULL CONSTRAINT DF_Cases_Hygrometrie  DEFAULT 0;
IF COL_LENGTH('dbo.Cases','TempsDosageMaxS') IS NULL ALTER TABLE dbo.Cases ADD TempsDosageMaxS FLOAT NOT NULL CONSTRAINT DF_Cases_TempsDosageMaxS DEFAULT 0;
GO

/* ───── PlanningLivraisons : la cle s'appelle IdLivraison dans l'ERP ───── */
IF COL_LENGTH('dbo.PlanningLivraisons','IdPlanningLivraison') IS NOT NULL AND COL_LENGTH('dbo.PlanningLivraisons','IdLivraison') IS NULL
    EXEC sp_rename 'dbo.PlanningLivraisons.IdPlanningLivraison', 'IdLivraison', 'COLUMN';
GO

/* ───── Planning_camions : lien vers le planning journalier ───── */
IF COL_LENGTH('dbo.Planning_camions','IdPlanning') IS NULL
    ALTER TABLE dbo.Planning_camions ADD IdPlanning INT NULL CONSTRAINT FK_PlanningCamions_Planning REFERENCES dbo.Planning_journalier(IdPlanning);
GO

/* ───── Materiaux : fiche matériau complète (Matériaux.vb) ───── */
IF COL_LENGTH('dbo.Materiaux','CleRecherche')        IS NULL ALTER TABLE dbo.Materiaux ADD CleRecherche NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.Materiaux','LibelleSilo')         IS NULL ALTER TABLE dbo.Materiaux ADD LibelleSilo NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Materiaux','MateriauEquivalent')  IS NULL ALTER TABLE dbo.Materiaux ADD MateriauEquivalent NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.Materiaux','UniteDosage')         IS NULL ALTER TABLE dbo.Materiaux ADD UniteDosage NVARCHAR(10) NULL;
IF COL_LENGTH('dbo.Materiaux','PrixRevient')         IS NULL ALTER TABLE dbo.Materiaux ADD PrixRevient FLOAT NOT NULL CONSTRAINT DF_Materiaux_PrixRevient DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','ToleranceAutomate')   IS NULL ALTER TABLE dbo.Materiaux ADD ToleranceAutomate FLOAT NOT NULL CONSTRAINT DF_Materiaux_Tolerance DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','Densite')             IS NULL ALTER TABLE dbo.Materiaux ADD Densite FLOAT NOT NULL CONSTRAINT DF_Materiaux_Densite DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','DosageMaxM3')         IS NULL ALTER TABLE dbo.Materiaux ADD DosageMaxM3 FLOAT NOT NULL CONSTRAINT DF_Materiaux_DosageMax DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','TauxChlorure')        IS NULL ALTER TABLE dbo.Materiaux ADD TauxChlorure FLOAT NOT NULL CONSTRAINT DF_Materiaux_Chlorure DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','TauxAlcalin')         IS NULL ALTER TABLE dbo.Materiaux ADD TauxAlcalin FLOAT NOT NULL CONSTRAINT DF_Materiaux_Alcalin DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','AbsorptionCapillaire')IS NULL ALTER TABLE dbo.Materiaux ADD AbsorptionCapillaire FLOAT NOT NULL CONSTRAINT DF_Materiaux_Absorption DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','EstSable')            IS NULL ALTER TABLE dbo.Materiaux ADD EstSable BIT NOT NULL CONSTRAINT DF_Materiaux_EstSable DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','DosageMiniBL')        IS NULL ALTER TABLE dbo.Materiaux ADD DosageMiniBL FLOAT NOT NULL CONSTRAINT DF_Materiaux_DosageMini DEFAULT 0;
IF COL_LENGTH('dbo.Materiaux','DosageMaxiBL')        IS NULL ALTER TABLE dbo.Materiaux ADD DosageMaxiBL FLOAT NOT NULL CONSTRAINT DF_Materiaux_DosageMaxi DEFAULT 0;
GO
/* l'ERP lit GestionStocks avec Convert.ToBoolean(...) sans test de NULL */
UPDATE dbo.Materiaux SET GestionStocks = 1 WHERE GestionStocks IS NULL;
ALTER TABLE dbo.Materiaux ALTER COLUMN GestionStocks BIT NOT NULL;
GO
IF OBJECT_ID('dbo.MateriauxFacturation','U') IS NULL
CREATE TABLE dbo.MateriauxFacturation (
    IdMateriauFacturation INT IDENTITY(1,1) CONSTRAINT PK_MateriauxFacturation PRIMARY KEY,
    IdMateriau INT NOT NULL CONSTRAINT FK_MatFact_Materiau REFERENCES dbo.Materiaux(IdMateriau) ON DELETE CASCADE,
    CodeProduit NVARCHAR(50) NULL, CleProduit NVARCHAR(50) NULL, NomProduit NVARCHAR(150) NULL, TVA NVARCHAR(20) NULL,
    Tarif1Date DATETIME NULL, Tarif1Montant FLOAT NULL, Tarif1Unite NVARCHAR(50) NULL,
    Tarif2Date DATETIME NULL, Tarif2Montant FLOAT NULL, Tarif2Unite NVARCHAR(50) NULL
);
GO

/* ───── ProduitsServices : fiche produit / service complète (Produits.vb) + tarifs ───── */
IF COL_LENGTH('dbo.ProduitsServices','CleProduit')       IS NULL ALTER TABLE dbo.ProduitsServices ADD CleProduit NVARCHAR(50) NOT NULL CONSTRAINT DF_PS_CleProduit DEFAULT '';
IF COL_LENGTH('dbo.ProduitsServices','TypeProduit')      IS NULL ALTER TABLE dbo.ProduitsServices ADD TypeProduit NVARCHAR(50) NOT NULL CONSTRAINT DF_PS_TypeProduit DEFAULT '';
IF COL_LENGTH('dbo.ProduitsServices','CodeFacturation')  IS NULL ALTER TABLE dbo.ProduitsServices ADD CodeFacturation NVARCHAR(50) NULL;
IF COL_LENGTH('dbo.ProduitsServices','TVA')              IS NULL ALTER TABLE dbo.ProduitsServices ADD TVA NVARCHAR(20) NULL;
IF COL_LENGTH('dbo.ProduitsServices','NatureService')    IS NULL ALTER TABLE dbo.ProduitsServices ADD NatureService NVARCHAR(100) NULL;
IF COL_LENGTH('dbo.ProduitsServices','ServiceTransport') IS NULL ALTER TABLE dbo.ProduitsServices ADD ServiceTransport BIT NULL;
IF COL_LENGTH('dbo.ProduitsServices','DateCreation')     IS NULL ALTER TABLE dbo.ProduitsServices ADD DateCreation DATETIME NULL;
IF COL_LENGTH('dbo.ProduitsServices','DerniereModification') IS NULL ALTER TABLE dbo.ProduitsServices ADD DerniereModification DATETIME NULL;
GO
IF OBJECT_ID('dbo.TarifsProduitsServices','U') IS NULL
CREATE TABLE dbo.TarifsProduitsServices (
    IdTarif INT IDENTITY(1,1) CONSTRAINT PK_TarifsProduitsServices PRIMARY KEY,
    IdProduit INT NOT NULL CONSTRAINT FK_Tarifs_Produit REFERENCES dbo.ProduitsServices(IdProduit) ON DELETE CASCADE,
    DateEntreeVigueur DATETIME NOT NULL, MontantUnitaire FLOAT NOT NULL DEFAULT 0, UniteTarif NVARCHAR(50) NULL
);
GO

/* ───── Tables de reference sans « dbo. » dans le code : Articles, Commentaires, ElementsBetonner ───── */
IF OBJECT_ID('dbo.Articles','U') IS NULL
CREATE TABLE dbo.Articles (
    IdArticle INT IDENTITY(1,1) CONSTRAINT PK_Articles PRIMARY KEY,
    CodeArticle NVARCHAR(50) NOT NULL, NomArticle NVARCHAR(150) NOT NULL, Designation NVARCHAR(250) NULL, DescriptionArticle NVARCHAR(500) NULL,
    Remarques NVARCHAR(500) NULL, NatureService NVARCHAR(100) NULL, CodeExportation NVARCHAR(50) NULL, ServiceTransport NVARCHAR(100) NULL,
    Unite NVARCHAR(50) NULL, DerniereModification DATETIME NULL
);
GO
IF OBJECT_ID('dbo.Commentaires','U') IS NULL
CREATE TABLE dbo.Commentaires (
    IdCommentaire INT IDENTITY(1,1) CONSTRAINT PK_Commentaires PRIMARY KEY,
    CodeCommentaire NVARCHAR(50) NOT NULL, DescriptionCommentaire NVARCHAR(500) NULL, DerniereModification DATETIME NULL
);
GO
IF OBJECT_ID('dbo.ElementsBetonner','U') IS NULL
CREATE TABLE dbo.ElementsBetonner (
    IdElement INT IDENTITY(1,1) CONSTRAINT PK_ElementsBetonner PRIMARY KEY,
    CodeElement NVARCHAR(50) NOT NULL, NomElement NVARCHAR(200) NULL, DescriptionElement NVARCHAR(500) NULL, DescriptionElement1 NVARCHAR(500) NULL,
    DerniereModification DATETIME NULL
);
GO

/* ───── Utilisateurs : l'ecran d'administration lit la colonne « Id » (DELTABETON.vb) ───── */
IF COL_LENGTH('dbo.Utilisateurs','IdUtilisateur') IS NOT NULL AND COL_LENGTH('dbo.Utilisateurs','Id') IS NULL
    EXEC sp_rename 'dbo.Utilisateurs.IdUtilisateur', 'Id', 'COLUMN';
GO