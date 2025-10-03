select *
From PortfolioProject..CovidDeaths
Where continent is not Null
order by 3,4 

--select *
--From PortfolioProject..CovidVaccinations
--order by 3,4 

-- select Data that we are going to be using

select Location, date, total_cases, new_cases, total_deaths, population
From PortfolioProject..CovidDeaths
order by 1,2

-- looking at Total cases vs Total Death
-- Shows Likelihood of dying if you contract in Australia

select Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as DeathgPrecentage
From PortfolioProject..CovidDeaths
Where location = 'Australia'
order by 1,2

-- Looking at Total Cases Vs Population 
-- Shows what precentage of population got Covid
select Location, date, total_cases, population, (total_cases/population)*100 as CasesPrecentage
From PortfolioProject..CovidDeaths
Where location = 'Australia'
order by 1,2


--looking at Countries with Highest Infection Rate compared to Population
select Location, Max(total_cases) as highessInfectionCount, population, Max((total_cases/population))*100 as PrecentPopulationInfected
From PortfolioProject..CovidDeaths
group by Location, Population
order by PrecentPopulationInfected desc


--Showing Countries with Hoghest Death Count per population
select Location, Max(cast(total_deaths  as int)) as TotalDeathsCount
From PortfolioProject..CovidDeaths
Where continent is not Null
group by Location
order by TotalDeathsCount desc


--Let's Break things down by Continent
select continent, Max(cast(total_deaths  as int)) as TotalDeathsCount
From PortfolioProject..CovidDeaths
Where continent is not Null
group by continent
order by TotalDeathsCount desc


-- GLOBLE NUMBERS

Select date, SUM(new_cases) as total_cases, SUM(cast(new_deaths as int)) as total_deaths, SUM(cast(new_deaths as int))/SUM(New_Cases)*100 as DeathPrecentage
From PortfolioProject..CovidDeaths
--Where location = 'Austtralia'
Where continent is not Null
group by date
order by 1,2

--Looking at Total Population vs Vaccinations

Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location, dea.Date) as RollingPeopleVaccinated,
 --(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
    On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
Order by 2,3 


-- USE CTE

With PopvsVac (Continent, Location, Date, Population, new_vaccinations, RollingPeopleVaccinated) 
as
(
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location, dea.Date) as RollingPeopleVaccinated
 --(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
    On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--Order by 2,3
)
Select *, (RollingPeopleVaccinated/population)*100
From PopvsVac



-- TEMP TABLE

DROP Table if exists #PrecentPopulationVaccinated
Create Table #PrecentPopulationVaccinated
(
Continent nvarchar(255),
Location nvarchar(255),
Date datetime,
Population numeric, 
New_vaccinations numeric,
RollingPeopleVaccinated numeric
)


Insert into #PrecentPopulationVaccinated
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location, dea.Date) as RollingPeopleVaccinated
 --(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
    On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--Order by 2,3

Select *, (RollingPeopleVaccinated/population)*100
From #PrecentPopulationVaccinated



-- Creating View to store data for later visualixations

Create View PrecentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
, sum(CONVERT(int,vac.new_vaccinations)) OVER (Partition by dea.Location order by dea.location, dea.Date) as RollingPeopleVaccinated
 --(RollingPeopleVaccinated/population)*100
From PortfolioProject..CovidDeaths dea
Join PortfolioProject..CovidVaccinations vac
    On dea.location = vac.location
	and dea.date = vac.date
where dea.continent is not null
--Order by 2,3 


Select *
From PrecentPopulationVaccinated