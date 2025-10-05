/* MySQL Exploratory Data Analysis - World Layoffs Dataset
Author : Aldrick Fotsing 
Description:
 - Ce script SQL analyse et explore le le dataset des licenciements mondiaux (world_layoffs) 
 afin de ressortir des tendances et des informations cachées. 
 - Le jeu de donnée des licenciements mondiaux (world_layoffs) a 
 été nettoyé dans un projet antérieur
*/

SELECT * 
FROM layoffs_stanging2;

-- Trouvons le nombre et le pourcentage maximal de licenciement
SELECT MAX(total_laid_off), MAX(percentage_laid_off)
FROM layoffs_stanging2
;
SELECT *
FROM layoffs_stanging2
WHERE percentage_laid_off = 1
ORDER BY total_laid_off DESC;

-- Examinons le nombre total de licenciement fait par une entreprise
SELECT company, SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY company
ORDER BY 2 DESC;

-- Examinons la plage de date de licenciement
SELECT MIN(`date`), MAX(`date`)
FROM layoffs_stanging2;

-- Examinons le secteur ayant connu le plus grand nombre de licenciement
SELECT industry, SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY 1
ORDER BY 2 DESC;

-- Examinons le pays ayant connu le plus grand nombre de licenciement
SELECT country, SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY 1
ORDER BY 2 DESC;

-- Examinons les années avec le plus grand nombre de licenciement
SELECT YEAR(`date`), SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY YEAR(`date`)
ORDER BY 1 DESC;

-- Examinons les stades des entreprises avec le plus de licenciement
SELECT stage, SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY stage
ORDER BY 1 DESC;

-- Examinons le total glissant de licenciement par jour et année
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off)
FROM layoffs_stanging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
;

-- Examinons le total glissant des licenciement par mois
WITH Rolling_Total AS 
(
SELECT SUBSTRING(`date`, 1, 7) AS `MONTH`, SUM(total_laid_off) AS total_off
FROM layoffs_stanging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY `MONTH`
ORDER BY 1 ASC
)
SELECT `MONTH`, total_off,
 SUM(total_off) OVER(ORDER BY `MONTH`) AS Rolling_Total
FROM Rolling_Total
;

-- Examinons le total de licenciement par année et par entreprise
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY 1, YEAR(`date`)
ORDER BY 3 DESC
;

-- Examinons les 5 entreprises ayant fait le plus de licenciement par année
WITH Company_Year (Company, years, total_laid_off) AS
(
SELECT company, YEAR(`date`), SUM(total_laid_off)
FROM layoffs_stanging2
GROUP BY 1, YEAR(`date`)
), Company_Year_Rank AS 
(SELECT *, 
DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS Ranking
FROM Company_Year
WHERE years IS NOT NULL
)
SELECT *
FROM Company_Year_Rank
WHERE Ranking <= 5;

/*
Conclusion analytique:
Durant la période de 2022-2023 (ce qui correspond à la periode post-COVID 19), il y a eu une forte vague de licenciement à l'échelle mondiale.
Les Etats-Unis, l'Inde et les Pays-Bas sont les pays qui ont le plus subi cette vague de licenciement.
Les principaux entreprises ayant subi une énorme vague de licenciement sont celles de la Tech (Google, Amazon, Meta).
Ce qui peut expliquer cette vague de licenciement est une mauvaise gestion de la part des entreprises apres la période du COVID-19,
ce qui a conduit à plusieurs réorganisations internes. 
*/
