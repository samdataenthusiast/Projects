-- DATA CLEANING PROJECT

select *
from layoffs;

-- 1. RIMUOVERE I DOPPIONI
-- 2. STANDARDIZZARE I DATI (spelling diverso, ecc.)
-- 3. VALORI NULLI O VUOTI
-- 4. RIMUOVERE COLONNE (O RIGHE) INUTILI

-- intanto creare un duplicato della tabella madre su cui lavorare, così se si fa casino non c'è problema


-- RICERCA DUPLICATI
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

WITH duplicate_cte AS
(
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num >= 2;


INSERT INTO layoffs_staging2
SELECT *,
ROW_NUMBER() OVER(
PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
FROM layoffs_staging;

SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

DELETE
FROM layoffs_staging2
WHERE row_num > 1;



-- STANDARDIZZARE I DATI

SELECT company, TRIM(company)
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

SELECT *
FROM layoffs_staging2
WHERE industry LIKE 'Crypto%'
;

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

SELECT DISTINCT country
FROM layoffs_staging2
order by 1;

SELECT *
FROM layoffs_staging2
WHERE country = 'United States.';

UPDATE layoffs_staging2
SET country = 'United States'
WHERE country LIKE 'United States%';

SELECT DISTINCT country
FROM layoffs_staging2
ORDER BY 1
;

-- date è un campo di testo, non bene, cambiamo il formato in data!
SELECT `date`,
STR_TO_DATE (`date`, '%m/%d/%Y')
FROM layoffs_staging2;

UPDATE layoffs_staging2
SET `date` = STR_TO_DATE (`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN  `date` DATE;

-- 3. VALORI NULLI O VUOTI

SELECT *
FROM layoffs_staging2
WHERE industry is null
or industry = ''
;

SELECT *
FROM layoffs_staging2
WHERE company = 'Airbnb' 
;

SELECT *
FROM layoffs_staging2 as t1
JOIN layoffs_staging2 as t2
	ON t1.company = t2.company
WHERE (t1.industry is null or t1.industry =  '')
AND t2.industry is not null
;

-- prima rendiamo i campi blank nulli
UPDATE layoffs_staging2
SET industry = null
WHERE industry = '';

-- popoliamo i campi nulli
UPDATE layoffs_staging2 as t1
JOIN layoffs_staging2 as t2
	ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE (t1.industry is null)
AND t2.industry is not null
;


SELECT *
FROM layoffs_staging2
WHERE company is null
or industry = ''
;

-- 4. RIMUOVERE COLONNE INUTILI (in realtà dipende, ma total laid off e percentage laid off non sono utili se sono entrambi nulli, anche perché 
-- non si possono popolare)

SELECT *
FROM layoffs_staging2
WHERE total_laid_off is null
AND percentage_laid_off is null
;

SELECT *
FROM layoffs_staging2
;

ALTER TABLE layoffs_staging2
DROP column row_num
;

