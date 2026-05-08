-- =====================================================
-- PROJECT: Global Layoffs Data Cleaning
-- Author: Hossam
-- Tools Used: MySQL
-- OBJECTIVE:
-- Clean and prepare layoffs dataset for exploratory analysis by:
-- - Removing duplicates
-- - Standardizing inconsistent values
-- - Handling NULL values
-- - Formatting date fields
-- - Removing invalid records
-- =====================================================


-- Preview raw dataset
select *
from layoffs;

-- =====================================================
-- STEP 1: CREATE STAGING TABLE
-- Create a copy of the raw data to preserve original dataset
-- =====================================================
create table layoffs_cleaning
like layoffs;

-- Preview staging table
select *
from layoffs_cleaning;


-- =====================================================
-- STEP 2: IDENTIFY DUPLICATES
-- POPULATE STAGING TABLE
-- =====================================================
insert layoffs_cleaning
select *
from layoffs;



-- =====================================================
-- STEP 3: CREATE TABLE WITH ROW NUMBERS
-- IDENTIFY DUPLICATES
-- =====================================================
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, country, funds_raised_millions) as row_num
from layoffs_cleaning;


-- =====================================================
-- STEP 4: REMOVE DUPLICATE RECORDS
-- Keep only the first occurrence of each duplicate group
-- =====================================================
with duplicate_cte as
(
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_cleaning
)
delete
from duplicate_cte
where row_num > 1 ;


CREATE TABLE `layoffs_cleaning2` (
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


SET SQL_SAFE_UPDATES = 0;


delete
from layoffs_cleaning2
where row_num >= 2;


insert into layoffs_cleaning2
select *,
row_number() over(
partition by company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) as row_num
from layoffs_cleaning;


-- =====================================================
-- STEP 5: STANDARDIZE TEXT DATA
-- Remove unnecessary spaces and fix inconsistent values
-- =====================================================
select company, trim(company)
from layoffs_cleaning2;

-- Remove leading/trailing spaces from company names
update layoffs_cleaning2
set company = trim(company);

-- Standardize industry names
update layoffs_cleaning2
set industry = "Crypto"
where industry like "Cryptpo%";

-- Remove trailing period from country names
select country, trim(trailing "." from country)
from layoffs_cleaning2
where country like "United States%";

update layoffs_cleaning2
set country = trim(trailing "." from country)
where country like "United States%";



-- =====================================================
-- STEP 6: FORMAT DATE COLUMN
-- Convert date column from text to proper DATE format
-- =====================================================
select `date`,
str_to_date(`date`, '%m/%d/%Y')
from layoffs_cleaning2;

update layoffs_cleaning2
set `date` = str_to_date(`date`, '%m/%d/%Y');


alter table layoffs_cleaning2
modify column `date` Date;

select *
from layoffs_cleaning2
where total_laid_off is null and
percentage_laid_off is null;

select *
from layoffs_cleaning
where industry is null or industry = "";


-- =====================================================
-- STEP 7: HANDLE MISSING VALUES
-- Fill missing industries using matching company records
-- =====================================================
select t1.industry, t2.industry
from layoffs_cleaning2 t1
join layoffs_cleaning2 t2
	on t1.company = t2.company
    and t1.location = t2.location
    where (t1.industry is null or t1.industry = "")
    and t2.industry is not null;

update layoffs_cleaning2 t1
join layoffs_cleaning2 t2
	on t1.company = t2.company
	set t1.industry = t2.industry
	where (t1.industry is null or t1.industry = "")
    and t2.industry is not null;
    

-- =====================================================
-- STEP 8: REMOVE IRRELEVANT RECORDS
-- Delete rows where both layoff values are missing
-- =====================================================
delete
from layoffs_cleaning2
where total_laid_off is null
and percentage_laid_off is null;

update layoffs_cleaning2
set industry = "Unknown"
where industry is null 
or industry = "";


-- =====================================================
-- STEP 9: FINAL CLEANUP
-- Remove helper column used for duplicate detection
-- =====================================================
alter table layoffs_cleaning2
drop column row_num;

SELECT *
FROM layoffs_cleaning2;
