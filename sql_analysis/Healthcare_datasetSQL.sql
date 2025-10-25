-- CREATE DATABASE HEALTHCARE_DB
SELECT * FROM healthcare_dataset_cleaned

SELECT * FROM [dbo].[healthcare_dataset_cleaned]
WHERE Billing_Amount IS NULL;

UPDATE healthcare_dataset_cleaned
SET Billing_Amount = 0
WHERE Billing_Amount IS NULL;

-- How many columns?
SELECT COUNT(*) AS total_records FROM healthcare_dataset_cleaned;


-- See unique values in key columns
SELECT DISTINCT Gender FROM healthcare_dataset_cleaned;
SELECT DISTINCT Admission_Type FROM healthcare_dataset_cleaned;
SELECT DISTINCT Medical_Condition FROM healthcare_dataset_cleaned;

-- Total Patients per Hospital
SELECT Hospital, COUNT(Name) AS total_patients
FROM healthcare_dataset_cleaned
GROUP BY Hospital
ORDER BY total_patients DESC;

-- Average Billing by Hospital
SELECT Hospital, ROUND(AVG(Billing_Amount), 2) AS avg_billing
FROM healthcare_dataset_cleaned
GROUP BY Hospital
ORDER BY avg_billing DESC;

-- Most Common Medical Conditions
SELECT Medical_Condition, COUNT(*) AS total_patients
FROM healthcare_dataset_cleaned
GROUP BY Medical_Condition
ORDER BY total_patients DESC;

-- Gender Distribution
SELECT Gender, COUNT(*) AS total_patients
FROM healthcare_dataset_cleaned
GROUP BY Gender;

-- Admission Type vs Stay Duration
SELECT Admission_Type, ROUND(AVG(Stay_Duration), 1) AS avg_stay_days
FROM healthcare_dataset_cleaned
GROUP BY Admission_Type
ORDER BY avg_stay_days DESC;

-- Billing Category Distribution
SELECT Billing_Category, COUNT(*) AS total_patients, 
       ROUND(AVG(Billing_Amount), 2) AS avg_billing
FROM healthcare_dataset_cleaned
GROUP BY Billing_Category
ORDER BY avg_billing DESC;

-- Insurance Provider Analysis
SELECT Insurance_Provider, COUNT(*) AS total_patients,
       ROUND(SUM(Billing_Amount), 2) AS total_billed
FROM healthcare_dataset_cleaned
GROUP BY Insurance_Provider
ORDER BY total_billed DESC;

-- Top 5 Doctors by Total Billing
SELECT Doctor, ROUND(SUM(Billing_Amount), 2) AS total_billing
FROM healthcare_dataset_cleaned
GROUP BY Doctor
ORDER BY total_billing DESC
-- LIMIT 5;

-- Highest Paying Patients
SELECT [Name], Medical_Condition, Billing_Amount, Hospital
FROM healthcare_dataset_cleaned
ORDER BY Billing_Amount DESC
-- LIMIT 10;




