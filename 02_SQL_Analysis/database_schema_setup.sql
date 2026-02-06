--  Create the Database
CREATE DATABASE HR_Analytics_DB;

--  Use the Database
USE HR_Analytics_DB;

--  Create the Table with Professional Column Names
CREATE TABLE fact_employee_data (
    Age INT,
    Attrition VARCHAR(10),
    BusinessTravel VARCHAR(50),
    DailyRate INT,
    Department VARCHAR(50),
    DistanceFromHome INT,
    Education INT,
    EducationField VARCHAR(50),
    EnvironmentSatisfaction INT,
    Gender VARCHAR(20),
    HourlyRate INT,
    JobInvolvement INT,
    JobLevel INT,
    JobRole VARCHAR(100),
    JobSatisfaction INT,
    MaritalStatus VARCHAR(20),
    MonthlyIncome INT,
    MonthlyRate INT,
    NumCompaniesWorked INT,
    OverTime VARCHAR(10),
    PercentSalaryHike INT,
    PerformanceRating INT,
    RelationshipSatisfaction INT,
    StockOptionLevel INT,
    TotalWorkingYears INT,
    TrainingTimesLastYear INT,
    WorkLifeBalance INT,
    YearsAtCompany INT,
    YearsInCurrentRole INT,
    YearsSinceLastPromotion INT,
    YearsWithCurrManager INT,
    Income_Group VARCHAR(20),
    Risk_Score VARCHAR(20)
);

--  Verify if table is created (It will be empty for now)
SELECT * FROM fact_employee_data;
USE HR_Analytics_DB;
TRUNCATE TABLE fact_employee_data;
SELECT * FROM fact_employee_data;

SELECT Risk_Score, Income_Group FROM fact_employee_data LIMIT 5;

USE HR_Analytics_DB;

--  Check Total Employees and Attrition Rate
SELECT 
    COUNT(*) as Total_Employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) as Total_Attrition,
    (SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100 as Attrition_Rate
FROM fact_employee_data;

--  Average Salary by Department (Highest to Lowest)
SELECT Department, ROUND(AVG(MonthlyIncome), 2) as Avg_Salary
FROM fact_employee_data
GROUP BY Department
ORDER BY Avg_Salary DESC;

--  List High Risk Employees 
SELECT Age, Gender, Department, JobRole, Risk_Score
FROM fact_employee_data
WHERE Risk_Score = 'High' AND Attrition = 'No';

--  Finding top 3 earners in each department
WITH Salary_Rank_CTE AS (
    SELECT 
        Department, 
        JobRole, 
        MonthlyIncome,
        DENSE_RANK() OVER (PARTITION BY Department ORDER BY MonthlyIncome DESC) as Salary_Rank
    FROM fact_employee_data
)
SELECT * 
FROM Salary_Rank_CTE 
WHERE Salary_Rank <= 3;

--  Identifying employees due for promotion (YearsSinceLastPromotion > 5)
SELECT 
    Department, 
    JobRole, 
    YearsAtCompany, 
    YearsSinceLastPromotion, 
    PerformanceRating
FROM fact_employee_data
WHERE YearsSinceLastPromotion >= 5 
AND PerformanceRating >= 3
ORDER BY YearsSinceLastPromotion DESC;

--  Attrition analysis by Age Groups
SELECT 
    CASE 
        WHEN Age < 30 THEN 'Young (Under 30)'
        WHEN Age BETWEEN 30 AND 45 THEN 'Middle-Aged (30-45)'
        ELSE 'Senior (Over 45)'
    END AS Age_Group,
    COUNT(*) AS Total_Employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) AS Total_Attrition,
    ROUND((SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) / COUNT(*)) * 100, 2) AS Attrition_Rate_Percentage
FROM fact_employee_data
GROUP BY Age_Group
ORDER BY Attrition_Rate_Percentage DESC;

--  Analyzing the impact of Overtime on Work-Life Balance and Attrition
SELECT 
    OverTime, 
    AVG(WorkLifeBalance) as Avg_WorkLife_Score,
    AVG(JobSatisfaction) as Avg_Satisfaction,
    COUNT(*) as Total_Employees,
    SUM(CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END) as Attrition_Count
FROM fact_employee_data
GROUP BY OverTime;