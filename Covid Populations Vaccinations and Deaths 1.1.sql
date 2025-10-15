SELECT * 
FROM covid_info cd
	ORDER BY 3, 4
	where continent is not null;

-- SELECT DATA WE ARE USING

SELECT location, date, total_cases, new_cases, total_deaths, population
FROM covid_info ci
where continent is not null
ORDER BY 3, 4;

-- Total cases vs Total deaths
-- SHOWS likelihood of dying if you contract Covid in your country
SELECT location, date, total_cases, total_deaths, population, 
total_deaths * 1.0 / NULLIF(total_cases, 0)*100 AS DeathPercentage
FROM covid_info ci  
WhERE location like '%states%'
where continent is not null
ORDER BY 1,2;

--TOTAL CASES VS POPULATION
SELECT location, date, total_cases, population, 
total_cases * 1.0 / NULLIF(population, 0)*100 AS InfectionPercentage
FROM covid_info ci  
where continent is not null
ORDER BY 5,2;

--Looking at countries with highest infection rate compared to population
SELECT location, MAX(total_cases) as HighIC, population, 
MAX(total_cases * 1.0 / NULLIF(population, 0)*100) AS InfectionPercentage
FROM covid_info ci  
--WhERE location like '%states%'
GROUP By location, population
ORDER BY InfectionPercentage desc;

SELECT 
    location,
    MAX(CAST(total_deaths AS INTEGER)) AS max_total_deaths
FROM covid_info
WHERE continent is NULL 
GROUP BY location
ORDER BY max_total_deaths DESC;

-- Breaking down into continents

SELECT 
    continent ,
    MAX(CAST(total_deaths AS INTEGER)) AS max_total_deaths
FROM covid_info
WHERE continent is not NULL 
GROUP BY continent 
ORDER BY max_total_deaths DESC;

-- Showing continents with highest death count
SELECT 
    continent ,
    MAX(CAST(total_deaths AS INTEGER)) AS max_total_deaths
FROM covid_info
WHERE continent is not NULL 
GROUP BY continent 
ORDER BY max_total_deaths DESC;

-- Global numbers total death percentage

SELECT  SUM(new_cases) AS total_cases, SUM(ci.new_deaths ) AS total_deaths, SUM(New_deaths)/ SUM(new_cases) *100 AS GlobalDP
FROM covid_info ci  
--WhERE location like '%states%'
where continent is not null 
ORDER BY 1,2;

-- Total people vs vaccinations

SELECT ci.continent, ci.location, ci.date, ci.population, cv.new_vaccinations
, SUM(cv.new_vaccinations) OVER (Partition by ci.location ORDER BY ci.location, ci.date) AS Country_Rolling_Count
,
	FROM covid_info ci 
	JOIN covid_vac cv 
		ON ci.location = cv.location and ci.date = cv.date
		WHERE ci.continent is not null
	ORDER BY  2, 3
	LIMIT 10000;

-- USE CTE
WITH PopvsVac AS (
    SELECT 
        ci.continent, 
        ci.location, 
        ci.date, 
        ci.population, 
        cv.new_vaccinations,
        SUM(CAST(cv.new_vaccinations AS INTEGER)) 
            OVER (PARTITION BY ci.location ORDER BY ci.date) AS Country_Rolling_Count
    FROM covid_info ci
    JOIN covid_vac cv 
        ON ci.location = cv.location 
       AND ci.date = cv.date
    WHERE ci.continent IS NOT NULL
)
SELECT 
    location,
    date,
    (Country_Rolling_Count * 1.0 / population) * 100 AS Percent_Vac
FROM PopvsVac
LIMIT 10000;


-- TEMP TABLE
DROP Table if exists PopvsVac

CREATE TEMP TABLE PopvsVac AS
SELECT 
    ci.continent, 
    ci.location, 
    ci.date, 
    ci.population, 
    cv.new_vaccinations,
    SUM(CAST(cv.new_vaccinations AS INTEGER)) 
        OVER (PARTITION BY ci.location ORDER BY ci.date) AS Country_Rolling_Count
FROM covid_info ci
JOIN covid_vac cv 
    ON ci.location = cv.location 
   AND ci.date = cv.date
WHERE ci.continent IS NOT NULL;

--SELECT FROM TEMP TABLE

SELECT 
	location, 
	date, 
	(Country_Rolling_Count * 1.0 / population) *100 AS Percent_Vaccinated
	
FROM PopvsVac;


--Creating View to store data for later Visualization

Create View PopvsVac as SELECT 
    ci.continent, 
    ci.location, 
    ci.date, 
    ci.population, 
    cv.new_vaccinations,
    SUM(CAST(cv.new_vaccinations AS INTEGER)) 
        OVER (PARTITION BY ci.location ORDER BY ci.date) AS Country_Rolling_Count
FROM covid_info ci
JOIN covid_vac cv 
    ON ci.location = cv.location 
   AND ci.date = cv.date
WHERE ci.continent IS NOT NULL;

