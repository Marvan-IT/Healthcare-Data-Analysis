# Healthcare Data Analysis

Descriptive analysis of a synthetic hospital admissions dataset (54,966 records) using Excel for cleaning and pivots, T-SQL for aggregate queries, a Python notebook for the data audit and exploratory plots, and a Power BI dashboard. No predictive model is fitted; every figure below is read straight from a notebook cell or a committed file.

## Dataset

- Source: Kaggle, "Healthcare Dataset" by Prasad Patil (`prasad22`), version 2, CC0 Public Domain. https://www.kaggle.com/datasets/prasad22/healthcare-dataset
- The data is entirely synthetic. The author generated it with Python's Faker library; no real patient records are involved. Names, doctors and hospitals are random strings, and the numeric columns are drawn independently, which matters for how the results below should be read (see Limitations).
- Raw file: `data/healthcare_dataset.csv`, 55,500 rows and 15 columns: Name, Age, Gender, Blood Type, Medical Condition, Date of Admission, Doctor, Hospital, Insurance Provider, Billing Amount, Room Number, Admission Type, Discharge Date, Medication, Test Results. This column list matches the Kaggle page exactly.
- Cleaned file: `data/healthcare_dataset_cleaned.csv`, 54,966 rows and 18 columns. The three added columns are Age Category, Billing Category and Stay Duration, derived in Excel as described below.

## What was done

### Excel (`excel/healthcare_cleaned.xlsx`)

1. Removed exact duplicate rows. Excel reported 534 duplicates removed, leaving 54,966 unique rows (55,500 - 534 = 54,966).

   ![Excel duplicate removal dialog](images/removed_duplicates.png)

2. Normalised the Name column, which in the raw file has random letter casing (`Bobby JacksOn`, `LesLie TErRy`), with `=PROPER(TRIM(A2))`.

   ![PROPER and TRIM applied to the Name column](images/Proper_Trim.png)

3. Added `Stay Duration` as `=N2-G2` (Discharge Date minus Date of Admission, in days).

4. Added `Billing Category` from the Billing Amount column (K):

   ```
   =IF(K2<0,"Refund/Adjustment",IF(K2<=5000,"Low",IF(K2<=20000,"Medium",IF(K2<=40000,"High","Premium"))))
   ```

5. Added `Age Category` from the Age column (C):

   ```
   =IF(C2<19,"Teenager",IF(C2<26,"Young Adult",IF(C2<40,"Adult",IF(C2<60,"Middle-Aged Adult",IF(C2<70,"Senior Adult","Elderly")))))
   ```

6. Checked for blanks with `COUNTBLANK()` (none found), pasted the derived columns as values, and converted the range to a table for pivoting.

7. Built a KPI block and pivot tables: average, median, minimum and maximum billing, average stay, medical condition against average billing, gender split, and age category against total billing. The KPI values agree with the pandas `describe()` output in the notebook.

   ![Excel KPI block](images/KPIs.png)

### SQL (`sql/queries.sql`)

The cleaned CSV was loaded into a SQL Server database (`HEALTHCARE_DB`) and queried with T-SQL. The script covers:

- Row count and distinct values of Gender, Admission Type and Medical Condition.
- Patients and average billing per hospital.
- Patient counts per medical condition and per gender.
- Average stay by admission type.
- Count and average billing per billing category.
- Patients and total billed per insurance provider.
- Top 5 doctors by total billing and top 10 highest billed rows (`SELECT TOP n`).

The script also contains an `UPDATE` that sets `Billing_Amount` to 0 where it is `NULL`. That handled a single row that imported as `NULL`; the CSV itself has no missing values (notebook cell 8).

![SQL script in SQL Server Management Studio](images/sql_screenshot.png)

### Python (`notebooks/analysis.ipynb`)

The notebook loads `data/healthcare_dataset_cleaned.csv` with pandas and runs four phases:

1. Audit: shape, dtypes, null counts.
2. Summary: `describe()`, distinct counts per column, value counts for Gender, Blood Type, Admission Type and Billing Category.
3. Univariate plots: age, gender, billing amount, stay duration.
4. Bivariate: billing by gender, by admission type, by medical condition; age against billing; correlation matrix of the numeric columns; variance inflation factors via statsmodels.

A final cell reports the refund share and writes three figures to `figures/`.

### Power BI (`powerbi/healthcare_dashboard.pbix`)

A single-page dashboard with slicers for age, billing category, gender, blood type, medication and test result. Cards show Total Patients (distinct names), % Refund, Average Billing Amount, Average Stay Duration and the row count. Visuals: billing by insurance provider (treemap), total billing by age category (bar), average billing by admission year (line), gender split (donut), admission type by stay duration (pie) and age group against billing (funnel).

The two measures written for the cards:

```
% Refund = FORMAT(
    DIVIDE(
        CALCULATE(COUNTROWS(healthcare_dataset_cleaned), healthcare_dataset_cleaned[Billing Category] = "Refund/Adjustment"),
        COUNTROWS(healthcare_dataset_cleaned), 0),
    "0.0%")

Average Billing = AVERAGE(healthcare_dataset_cleaned[Billing Amount])
```

![Power BI dashboard](images/bidashboard.png)

## Findings

All numbers come from the executed notebook (cell indices in brackets) or from the named file.

Data quality

- 54,966 rows, 18 columns, zero nulls in every column [6, 8].
- Distinct values [11]: 6 medical conditions, 5 insurance providers, 5 medications, 3 test results, 3 admission types, 8 blood types, 2 genders. Name has 40,235 distinct values, Doctor 40,341 and Hospital 39,876, so these are effectively unique identifiers rather than analysable groups.

Numeric columns [10]

| Column | Mean | Median | Min | Max |
| --- | --- | --- | --- | --- |
| Age | 51.54 | 52 | 13 | 89 |
| Billing Amount | 25,544.31 | 25,542.75 | -2,008.49 | 52,764.28 |
| Room Number | 301.12 | 302 | 101 | 500 |
| Stay Duration (days) | 15.50 | 15 | 1 | 30 |

Categorical splits [12]

- Gender: Male 27,496, Female 27,470.
- Admission Type: Elective 18,473, Urgent 18,391, Emergency 18,102.
- Blood Type: eight groups between 6,804 (O-) and 6,898 (A-).
- Billing Category: High 22,428, Medium 16,713, Premium 11,318, Low 4,401, Refund/Adjustment 106.

Billing

- Average billing by gender is almost identical: Female 25,474.10, Male 25,614.45 [19].
- Average billing by medical condition ranges from 25,152.32 (Cancer) to 25,804.36 (Obesity), a spread of about 650 on a 25,544 mean (`images/medical_condition_vs_billing.png`).
- 106 rows (0.19% of the data) have a negative Billing Amount and are labelled Refund/Adjustment [25]. This is the value shown as 0.2% on the Power BI card.

Relationships between numeric columns

- Every pairwise correlation among Age, Billing Amount, Room Number and Stay Duration is close to zero (`figures/correlation_heatmap.png`, [23]).
- Variance inflation factors are 1.000074 (Age), 1.000051 (Billing Amount), 1.000036 (Room Number) and 1.000107 (Stay Duration) [24]. A VIF of 1 means the columns carry no shared information at all, which is what you would expect from independently generated synthetic values.

## Figures

Generated by the last notebook cell.

![Billing amount distribution](figures/billing_distribution.png)

![Average billing by admission type](figures/billing_by_admission_type.png)

![Correlation heatmap of numeric columns](figures/correlation_heatmap.png)

Excel pivot charts (screenshots from the workbook):

![Medical condition against average billing](images/medical_condition_vs_billing.png)

![Gender split](images/Gender_Dist.png)

![Age category against total billing](images/age_vs_billing.png)

## How to run

Python notebook:

```bash
python -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\activate
pip install -r requirements.txt jupyter
jupyter nbconvert --to notebook --execute --inplace notebooks/analysis.ipynb
```

The notebook resolves the CSV path relative to its own location, so it runs from any working directory. It rewrites the three PNGs in `figures/`.

SQL: create a SQL Server database, import `data/healthcare_dataset_cleaned.csv` as a table named `healthcare_dataset_cleaned` with column names using underscores (`Billing_Amount`, `Admission_Type`, and so on), then run `sql/queries.sql`. The script uses `TOP n` and `[dbo]`, so it is specific to SQL Server.

Excel and Power BI: open `excel/healthcare_cleaned.xlsx` in Excel and `powerbi/healthcare_dashboard.pbix` in Power BI Desktop.

## Repository structure

```
Healthcare-Data-Analysis/
├── data/
│   ├── healthcare_dataset.csv           Raw download, 55,500 x 15
│   └── healthcare_dataset_cleaned.csv   After Excel cleaning, 54,966 x 18
├── excel/
│   └── healthcare_cleaned.xlsx          Cleaning steps, KPI block, pivot tables
├── sql/
│   └── queries.sql                      T-SQL aggregate queries
├── notebooks/
│   └── analysis.ipynb                   Audit and EDA, executed with outputs
├── figures/                             PNGs written by the notebook
├── powerbi/
│   └── healthcare_dashboard.pbix        Power BI Desktop file
├── images/                              Screenshots of Excel, SSMS and Power BI
├── requirements.txt
├── LICENSE
└── README.md
```

## Limitations

- The data is synthetic and the numeric columns were generated independently. Correlations are near zero and VIFs are 1.00, so there is no signal to model and none of the group differences above (gender, condition, admission type) should be read as meaningful. The categories are also almost perfectly balanced, which real admissions data never is.
- The 106 negative Billing Amount rows are kept and labelled Refund/Adjustment rather than removed or investigated; in the source data they are simply the tail of a random draw.
- The cleaned CSV originally carried the label `Senioir Adult` (8,099 rows). It has been corrected to `Senior Adult` in `data/healthcare_dataset_cleaned.csv` and the notebook was re-executed on the corrected file. The Excel workbook and the Excel screenshot `images/age_vs_billing.png` still show the misspelling.
- Total Patients on the Power BI dashboard (40.24K) is a distinct count of Name, which undercounts rows because the generator reuses names; the row count card (54,966) is the reliable figure.
- The "Top 10 Medical Conditions" boxplot in the notebook covers all six conditions, since only six exist.
- The Excel workbook (20 MB) and Power BI file are binary and cannot be diffed or reviewed in the browser; the screenshots in `images/` are the only inspectable record of that work.
- The SQL was run against SQL Server and not against another engine; `TOP` and bracketed identifiers will not run unmodified on MySQL, PostgreSQL or SQLite.

## Author

Muhammed Marvan - https://github.com/Marvan-IT
