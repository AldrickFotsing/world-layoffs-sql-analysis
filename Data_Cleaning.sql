/* DATA CLEANING PROJECT - World Layoffs Dataset
  Author : Aldrick Fotsing
  Description:
  Ce script SQL nettoie le dataset des licenciements mondiaux (world_layoffs) 
  afin de le rendre exploitable pour des analyses. 
*/

/* Les étapes incluent :
-- 1. Remove Duplicates
-- 2. Standardize the Data
-- 3. Null Values or Blank Values
-- 4. Remove Any Columns and Lines
*/

-- =========================================================
-- STEP 1 :Remove Duplicates
-- =========================================================
-- On crée une table layoffs_stanging (copie de la table originale)
-- pour travailler sans impacter directement le dataset brut.

CREATE TABLE layoffs_stanging
LIKE world_layoffs.layoffs;

-- Vérification de la table staging
SELECT *
FROM world_layoffs.layoffs_stanging
;

SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company, industry, total_laid_off, percentage_laid_off, `date`) AS row_num
FROM layoffs_stanging;

-- Détection des doublons :
-- On utilise ROW_NUMBER() pour attribuer un numéro à chaque ligne
-- partitionnée par les colonnes clés. Les doublons auront row_num > 1.
WITH duplicate_cte AS
(
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company, location,
industry, total_laid_off, percentage_laid_off, `date`, stage
, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_stanging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

SELECT *
FROM world_layoffs.layoffs_stanging
WHERE company = 'Casper'
;

WITH duplicate_cte AS
(
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company, location,
industry, total_laid_off, percentage_laid_off, `date`, stage
, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_stanging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Création d'une nouvelle table staging2 avec une colonne row_num
-- pour stocker la numérotation des lignes et supprimer les doublons.
CREATE TABLE `layoffs_stanging2` (
  `company` text,
  `location` text,
  `industry` text,
  `total_laid_off` int DEFAULT NULL,
  `percentage_laid_off` text,
  `date` text,
  `stage` text,
  `country` text,
  `funds_raised_millions` int DEFAULT NULL,
  `row_num` INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

SELECT *
FROM layoffs_stanging2;

-- Insertion avec ROW_NUMBER() pour marquer les doublons
INSERT INTO layoffs_stanging2
SELECT * ,
ROW_NUMBER() OVER(
PARTITION BY company, location,
industry, total_laid_off, percentage_laid_off, `date`, stage
, country, funds_raised_millions) AS row_num
FROM world_layoffs.layoffs_stanging
;

-- Suppression des doublons (row_num > 1)
DELETE 
FROM  world_layoffs.layoffs_stanging2
WHERE row_num > 1
;

-- Vérification (si aucune ligne n’apparaît, les doublons sont supprimés)
SELECT *
FROM world_layoffs.layoffs_stanging2
WHERE row_num > 1
;

-- =========================================================
-- Step2: Standardizing the Data
--  =========================================================

--  Nettoyer les espaces autour des noms de compagnie
SELECT company, (TRIM(company))
FROM world_layoffs.layoffs_stanging2
;

-- Uniformiser les valeurs d'industrie (ex : Crypto vs Cryptotech)
#UPDATE TABLE
UPDATE world_layoffs.layoffs_stanging2
SET company = TRIM(company)
;

SELECT *
FROM world_layoffs.layoffs_stanging2
WHERE industry ='Crypto%'
;
UPDATE layoffs_stanging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
FROM world_layoffs.layoffs_stanging2
ORDER BY 1
;

-- Corriger les pays incohérents (ex : "United States." → "United States")
UPDATE layoffs_stanging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%'
;

SELECT *
FROM world_layoffs.layoffs_stanging2
;

-- Convertir la colonne date en type DATE
SELECT `date`,
STR_TO_DATE(`date`, '%m/%d/%Y')
FROM world_layoffs.layoffs_stanging2;

UPDATE world_layoffs.layoffs_stanging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y')
;

ALTER TABLE layoffs_stanging2
MODIFY COLUMN `date` DATE;

-- =========================================================
--  Step3: Null Values or Blank Values
-- =========================================================

-- Vérifier le nombre de valeurs NULL dans total_laid_off
SELECT COUNT(*)
FROM layoffs_stanging2
WHERE total_laid_off IS NULL
;

-- Identifier les valeurs NULL ou vides dans industry
SELECT *
FROM world_layoffs.layoffs_stanging2
WHERE industry IS NULL
OR industry = '';

-- Remplacer les chaînes vides par NULL
UPDATE world_layoffs.layoffs_stanging2
SET industry = NULL
WHERE industry = ''
;

SELECT t1.industry, t2.industry
FROM layoffs_stanging2 t1
JOIN layoffs_stanging2 t2
	ON t1.company = t2.company
WHERE (t1.industry IS NULL OR t1.industry = '')
AND t2.industry IS NOT NULL;

-- Compléter les valeurs manquantes de l'industrie
-- en utilisant l’information d’autres lignes de la même compagnie
UPDATE layoffs_stanging2 t1
JOIN layoffs_stanging2 t2
	ON t1.company = t2.company
SET t1.industry = t2.industry 
WHERE t1.industry IS NULL 
AND t2.industry IS NOT NULL
;

SELECT *
FROM  layoffs_stanging2 
WHERE company = 'Airbnb';

-- =========================================================
--  Step 4: Remove Any Columns and Lines
-- =========================================================

-- Supprimer les lignes totalement inutilisables (aucune donnée de licenciement)
DELETE 
FROM layoffs_stanging2 
WHERE total_laid_off IS NULL 
AND percentage_laid_off IS NULL
;

-- Supprimer la colonne temporaire row_num
ALTER TABLE layoffs_stanging2
DROP COLUMN row_num
;