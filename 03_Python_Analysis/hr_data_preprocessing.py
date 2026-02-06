import pandas as pd
import numpy as np
import seaborn as sns
import matplotlib.pyplot as plt
import warnings

# Suppress warnings for clean output
warnings.filterwarnings('ignore')

# ---------------------------------------------------------
# Phase 1: Data Loading
# ---------------------------------------------------------
try:
    df = pd.read_csv('WA_Fn-UseC_-HR-Employee-Attrition.csv')
    print("Data successfully loaded.")
except FileNotFoundError:
    print("Error: The source file was not found.")

# ---------------------------------------------------------
# Phase 2: Data Cleaning & Preprocessing
# ---------------------------------------------------------
# Dropping redundant columns that do not add value to the analysis
cols_to_drop = ['EmployeeCount', 'Over18', 'StandardHours', 'EmployeeNumber']
df.drop(columns=cols_to_drop, inplace=True)

# Checking for missing values
missing_data = df.isnull().sum().sum()
print(f"Total Missing Values: {missing_data}")

# ---------------------------------------------------------
# Phase 3: Feature Engineering
# ---------------------------------------------------------
# Categorizing Monthly Income into Low, Medium, and High groups
df['Income_Group'] = pd.cut(df['MonthlyIncome'], 
                            bins=[0, 5000, 10000, 25000], 
                            labels=['Low', 'Medium', 'High'])

# Creating a Risk Factor column based on Job Satisfaction and Overtime
# High Risk = Low Satisfaction AND Working Overtime
df['Risk_Score'] = 'Low'
df.loc[(df['JobSatisfaction'] <= 2) & (df['OverTime'] == 'Yes'), 'Risk_Score'] = 'High'
df.loc[(df['JobSatisfaction'] <= 2) & (df['OverTime'] == 'No'), 'Risk_Score'] = 'Medium'

# ---------------------------------------------------------
# Phase 4: Exploratory Data Analysis (Visualizations)
# ---------------------------------------------------------
print("Generating visualizations...")

# Set aesthetic style of the plots
sns.set_theme(style="whitegrid")

# 1. Distribution of Attrition
plt.figure(figsize=(8, 5))
sns.countplot(data=df, x='Attrition', hue='Attrition', palette='Set1', legend=False)
plt.title('Distribution of Employee Attrition')
plt.savefig('attrition_distribution.png')
plt.close()

# 2. Attrition by Department
plt.figure(figsize=(10, 6))
sns.countplot(data=df, x='Department', hue='Attrition', palette='viridis')
plt.title('Employee Attrition Analysis by Department')
plt.savefig('attrition_by_department.png')
plt.close()

# 3. Income Levels vs Attrition
plt.figure(figsize=(10, 6))
sns.boxplot(data=df, x='Attrition', y='MonthlyIncome', hue='Attrition', palette='coolwarm', legend=False)
plt.title('Impact of Monthly Income on Attrition')
plt.savefig('income_vs_attrition.png')
plt.close()

# ---------------------------------------------------------
# Phase 5: Exporting Cleaned Data
# ---------------------------------------------------------
df.to_csv('HR_Data_Cleaned.csv', index=False)

print("Data cleaning and visualization process completed successfully.")
print("Files saved: HR_Data_Cleaned.csv and 3 PNG charts.")