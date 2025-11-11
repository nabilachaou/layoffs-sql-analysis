select *
from layoffs;

-- remove duplicates 
create table layoffs_staging
like layoffs;

INSERT layoffs_staging
SELECT *
FROM layoffs;

WITH duplicates_cte AS (
  SELECT *,
         ROW_NUMBER() OVER (
           PARTITION BY company,location, industry, total_laid_off, percentage_laid_off, date
         ) AS row_num
  FROM layoffs_staging
)
SELECT *
FROM duplicates_cte
WHERE row_num > 1;
 
CREATE TABLE layoffs_staging2 (
`company` text,
`location`text,
`industry`text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage`text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

INSERT INTO layoffs_staging2
(`company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)
SELECT `company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
		ROW_NUMBER() OVER (
			PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions
			) AS row_num
	FROM 
		layoffs_staging;

-- now that we have this we can delete rows were row_num is greater than 2

DELETE FROM layoffs_staging2
WHERE row_num >= 2;

select*
from layoffs_staging2
WHERE row_num > 1;
 
-- standardizing data
select company,trim(company)
from layoffs_staging2;

UPDATE layoffs_staging2
set company = trim(company);

select *
from layoffs_staging2
where industry like 'Crypto%';

update layoffs_staging2
set industry='Crypto'
where industry like 'Crypto%';

select distinct country
from layoffs_staging2
where country like 'United State%';
UPDATE layoffs_staging2
set country= 'United State'
where country like 'United State%'  ;

SELECT `date`,
       STR_TO_DATE(`date`, '%m/%d/%Y') AS date_formatted
FROM layoffs_staging2;

update layoffs_staging2
set date= STR_TO_DATE(`date`, '%m/%d/%Y');
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- null value
select *
from layoffs_stagging2
where total_laid_off is null and percentage_laid_off is null;

SELECT *
FROM layoffs_staging2
WHERE industry IS NULL
   OR industry = '';
   
update layoffs_stagging2
set industry=null
where industry='';
   
SELECT *
FROM layoffs_staging2
where company='Airbnb';

SELECT *
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
 AND t1.location = t2.location
WHERE t1.industry IS NULL 
  AND t2.industry IS NOT NULL;
  
update layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
  set t1.industry=t2.industry
  where (t1.industry IS NULL 
  AND t2.industry IS NOT NULL);

select*
from layoffs_staging2;


-- EDA
select max(total_laid_off),max(percentage_laid_off)
from layoffs_staging2;

select *
from layoffs_staging2
where percentage_laid_off=1
order by total_laid_off desc;

select  industry,sum(total_laid_off)
from layoffs_staging2
group by industry
order by 2 desc;

select min(date),max(date)
from layoffs_staging2;

select  year(date),sum(total_laid_off)
from layoffs_staging2
group by year(date)
order by 2 desc;

SELECT country, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY country
ORDER BY 2 DESC;

SELECT stage, SUM(total_laid_off)
FROM layoffs_staging2
GROUP BY stage
ORDER BY 2 DESC;


WITH rolling_total AS (
    SELECT 
        SUBSTRING(`date`, 1, 7) AS month,   
        SUM(total_laid_off) AS total       
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL                
    GROUP BY month
    ORDER BY month ASC                      
)
SELECT 
    month,total,
    SUM(total) OVER (ORDER BY month) AS rolling_total  
FROM rolling_total;

WITH Company_Year AS 
(
  SELECT company, YEAR(date) AS years, SUM(total_laid_off) AS total_laid_off
  FROM layoffs_staging2
  GROUP BY company, YEAR(date)
)
, Company_Year_Rank AS (
  SELECT company, years, total_laid_off, DENSE_RANK() OVER (PARTITION BY years ORDER BY total_laid_off DESC) AS ranking
  FROM Company_Year
)
SELECT company, years, total_laid_off, ranking
FROM Company_Year_Rank
WHERE ranking <= 3
AND years IS NOT NULL
ORDER BY years ASC, total_laid_off DESC;











