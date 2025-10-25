# HEALTHCARE DATA ANALYSIS

**Tools Used:**  
- [EXCEL](#excel)
- [SQL](#sql)
- [PYTHON](#python)
- [Power BI](#power-bi)

---

## 📋 <b>PROJECT OVERVIEW</b>
This project focuses on analyzing a healthcare dataset to uncover insights into patient demographics, billing trends, medical conditions, and hospital performance metrics.
The analysis was conducted using Excel, SQL, Python (Jupyter Notebook), and Power BI, with a focus on storytelling and data visualization.
<br>
<br>
<br>

## 🎯 <b>OBJECTIVES</b>
1. To analyze how patient demographics (age, gender, condition) influence billing amount and hospital stay duration.

2. To examine hospital and doctor efficiency based on patient volume, billing, and average stay.

3. To evaluate how admission type (emergency, elective, urgent) impacts cost and discharge outcomes.

4. To identify insurance providers contributing most to total billing and patient coverage.

5. To derive key insights and recommendations that can help improve hospital resource allocation and financial management.

---
<br>

## EXCEL
### DATA CLEANING AND PREPARATION
- Removed Duplicates: The dataset had 55000 rows, then 534 duplicates values were found and removed.

![Removed Duplicates](images/removed_duplicates.png)

- Used TRIM() and PROPER() to format the text where needed.
```EXCEL
PROPER(TRIM(A2))
```
![Proper & Trim](images/Proper_Trim.png)

- Created a new column called Stay_Duration ```=N2-G2``` which is Discharge Date – Date Of Admission.
- Created a new column called Billing Category with the formula (K2 representing the Billing Amount column):
```EXCEL
=IF(K2<0,"Refund",IF(K2<=5000,"Low",IF(K2<=20000,"Medium",IF(K2<=40000,"High","Premium"))))
```
- Created a new column called Age Category with the formula (Where C2 is the Age column):
```EXCEL
=IF(C2<19,"Teenager",IF(C2<26,"Young Adult",IF(C2<40,"Adult",IF(C2<60,"Middle-Aged Adult",IF(C2<70,"Senior Adult","Elderly")))))
```
- Used COUNTBLANK() to check for missing values and they was none.
- Made the new columns constant and independent of the other columns using Paste Special.
- Made the dataset a table using ctrl + T to make the formulas dynamic and easier to pivot.

---

### KEY PERFORMANCE INDICATORS (KPIs)
Calculated a few key metrics, KPIs including:
- Average Billing Amount.
- Central Billing Tendency.
- Average Stay Duration.
- Maximum Billing Amount.
- Minimum Billing Amount.

![KPIs](images/KPIs.png)

---

### PIVOT TABLES AND CHART

Created pivot tables and charts showing insights like:
- Top 10 Hospitals by Patients Count.
- Medical Condition vs Billing and Stay Duration.
- Gender Distribution of Patients.
- Age Category vs Total Billing.
- Blood Group by Billing and Patient Count.

![MedCon vs Billing](images/medical_condition_vs_billing.png)
![Gender Dist](images/Gender_Dist.png)
![Age vs Billing](images/age_vs_billing.png)

---

## SQL
Started by creating a new database: HEALTHCARE_DB; and loading my cleaned dataset into it. While loading, I noticed a NULL value in the Billing_Amount column, so I located it and then replaced it with zero:
```SQL
SELECT * FROM healthcare_dataset_cleaned
WHERE Billing_Amount IS NULL;

UPDATE healthcare_dataset_cleaned
SET Billing_Amount = 0
WHERE Billing_Amount IS NULL;
```

Using SQL queries, I explored key insights like:
- Total patients per hospital.
- Average billing by hospital.
- Gender and admission type distribution.
- Top 5 doctors by total billing.
- Most common medical conditions.
- Insurance provider performance.

![SQL](images/sql_screenshot.png)

---

## PYTHON

Did data auditing and Exploratory Data Analysis(EDA)  using Pandas, Matplotlib, and Seaborn.

- Checked dataset structure (df.shape(), df.info())
- Verified missing values, duplicates, and unique categories. The dataset was clean, no missing values or duplicates.
- Performed univariate analysis (Age, Gender, Billing Amount, Stay Duration). 
- Explored bivariate relationships e.g. Average billing by admission type, Age vs billing amount, Billing across top 10 medical conditions. 
- Visualized the correlation matrix to examine relationships among numerical features. 

![Describe](images/pyDescribe.png)
![nunique](images/pynunique.png)
![vif](images/pyvif.png)
![Corr Matrix](images/pycorrmatrix.png)

---

## Power BI

Designed an interactive dashboard to visualize insights from the dataset titled “Health in Numbers: A Data-Driven Look at Patient Care & Hospital Performance.”

The dashboard visualizes key metrics like Total Patients, % Refund, Average Billing Amount, and Average Stay Duration, all dynamically filtered using dropdown slicers for a clean and organized layout.

I used:
- Custom DAX measures to calculate % Refund, Total Billing, and Average Billing. 
```DAX
% Refund = FORMAT(
                DIVIDE(
                        CALCULATE(COUNTROWS(healthcare_dataset_cleaned), healthcare_dataset_cleaned[Billing Category] = "Refund/Adjustment"),
                        COUNTROWS(healthcare_dataset_cleaned), 0),
                "0.0%"
            )
```
```DAX
Average Billing = AVERAGE(healthcare_dataset_cleaned[Billing Amount])
```
- A red-coded emergency category to highlight critical admission cases. 
- Treemap, pie, and trend visuals for comprehensive storytelling. 

![Dashboard](images/bidashboard.png)


---

## 👩🏽‍💻 Author  
**Ipadeola Itunu**  
_Data Analyst | Power BI | SQL | Python | Excel_ 
