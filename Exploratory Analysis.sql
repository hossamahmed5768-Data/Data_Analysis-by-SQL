-- =====================================================
-- EXPLORATORY DATA ANALYSIS: GLOBAL LAYOFFS DATASET
--
-- Objective:
-- Analyze layoff trends across companies, industries,
-- countries, funding stages, and time periods to uncover
-- patterns and business insights.
-- =====================================================


-- =====================================================
-- Companies That Laid Off 100% of Employees
-- Identify companies that completely shut down or
-- conducted full workforce layoffs.
-- =====================================================

select *
from layoffs_cleaning2
where percentage_laid_off = 1
order by total_laid_off desc;

-- Insight:
-- Several companies experienced complete workforce layoffs,
-- indicating shutdowns, bankruptcies, or severe financial distress.

-- =====================================================
-- Total Layoffs by Company
-- Identify companies with the highest number of layoffs.
-- =====================================================

select company, sum(total_laid_off)
from layoffs_cleaning2
group by company
order by 2 desc;

-- Insight:
-- Large technology companies accounted for a significant
-- portion of total layoffs during the analyzed period.


-- =====================================================
-- Dataset Time Range
-- Determine the time period covered in the dataset.
-- =====================================================

select min(`date`), max(`date`)
from layoffs_cleaning2;

-- Insight:
-- The dataset spans multiple years, allowing analysis
-- of layoff trends over time.



-- =====================================================
-- Total Layoffs by Industry
-- Analyze which industries were most affected by layoffs.
-- =====================================================

select industry, sum(total_laid_off)
from layoffs_cleaning2
group by industry
order by 2 desc;

-- Insight:
-- The technology sector experienced the highest number
-- of layoffs compared to other industries.


-- =====================================================
-- Total Layoffs by Country
-- Compare layoffs across different countries.
-- =====================================================

select country, sum(total_laid_off)
from layoffs_cleaning2
group by country
order by 2 desc;

-- Insight:
-- The United States recorded the largest number of layoffs,
-- reflecting the concentration of major tech companies.


-- =====================================================
-- Total Layoffs by Year
-- Analyze annual layoff trends.
-- =====================================================

select year(`date`), sum(total_laid_off)
from layoffs_cleaning2
group by year(`date`)
order by 2 desc;

-- Insight:
-- Layoffs increased significantly during economic downturns
-- and periods of market uncertainty.

-- =====================================================
-- Total Layoffs by Funding Stage
-- Analyze which company growth stages were most affected.
-- =====================================================

select stage, sum(total_laid_off)
from layoffs_cleaning2
group by stage
order by 2 desc;

-- Insight:
-- Late-stage companies experienced major layoffs,
-- indicating challenges even among mature startups


-- =====================================================
-- Monthly Layoff Trends
-- Analyze how layoffs changed month by month.
-- =====================================================

select substring(`date`,1,7) as Month, sum(total_laid_off)
from layoffs_cleaning2
where substring(`date`,1,7) is not null
group by `Month`
order by 1 asc;

-- Insight:
-- Layoffs showed noticeable spikes during certain periods,
-- reflecting broader economic and market conditions.


-- =====================================================
-- Rolling Total of Layoffs Over Time
-- Calculate cumulative layoffs across months to identify
-- long-term trends.
-- =====================================================

with Rolling_Total as 
(
select substring(`date`,1,7) as Month, sum(total_laid_off) as total_off
from layoffs_cleaning2
where substring(`date`,1,7) is not null
group by `Month`
order by 1 asc
)
select `month`, total_off,
sum(total_off) over(order by `month`) as rolling_total
from Rolling_Total;

-- Insight:
-- The cumulative layoff trend shows sustained workforce
-- reductions over time rather than isolated events.

-- =====================================================
-- Total Layoffs by Company and Year
-- Analyze how company layoffs changed annually.
-- =====================================================

select company, year(`date`), sum(total_laid_off)
from layoffs_cleaning2
group by company, year(`date`)
order by 3 desc;

-- Insight:
-- Some companies experienced repeated layoffs across
-- multiple years, suggesting ongoing operational challenges.



-- =====================================================
-- Top 5 Companies with Highest Layoffs Per Year
-- Rank companies based on annual layoff totals.
-- =====================================================

with Company_Year (company, years, total_laid_off) as 
(
select company, year(`date`), sum(total_laid_off)
from layoffs_cleaning2
group by company, year(`date`)
order by 3 desc
) , Company_Year_Rank as
(
select *, dense_rank() over (partition by years order by total_laid_off desc) as Rank_per_year
from company_year
where years is not null and total_laid_off is not null
order by Rank_per_year asc
)
select *
from Company_Year_Rank
where Rank_per_year <= 5
order by years
;

-- Insight:
-- Different companies led layoffs each year, reflecting
-- changing market conditions and industry pressures.


-- =====================================================
-- FINAL FINDINGS
--
-- Key Insights:
-- - Technology companies experienced the highest layoffs
-- - The United States recorded the largest layoff totals
-- - Layoffs increased significantly during economic downturns
-- - Several companies conducted full workforce layoffs
-- - Workforce reductions showed sustained trends over time
-- =====================================================