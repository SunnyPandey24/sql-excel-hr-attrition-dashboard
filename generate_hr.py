import random
import pandas as pd
import numpy as np
from faker import Faker

fake = Faker()
random.seed(7)
np.random.seed(7)

N = 1470  # matches IBM HR dataset scale

departments = {
    "Sales": ["Sales Executive","Sales Representative","Manager"],
    "Research & Development": ["Research Scientist","Laboratory Technician","Manufacturing Director","Healthcare Representative","Research Director"],
    "Human Resources": ["Human Resources","HR Manager"]
}
dept_weights = [0.31,0.61,0.08]
education_field = ["Life Sciences","Medical","Marketing","Technical Degree","Human Resources","Other"]

rows = []
for i in range(1, N+1):
    dept = random.choices(list(departments.keys()), dept_weights)[0]
    role = random.choice(departments[dept])
    age = int(np.clip(np.random.normal(37, 9), 18, 60))
    gender = random.choice(["Male","Female"])
    years_at_company = max(0, int(np.clip(np.random.exponential(5), 0, 40)))
    distance = random.choice(range(1,30))
    overtime = random.choices(["Yes","No"], [0.28,0.72])[0]
    job_satisfaction = random.choices([1,2,3,4],[0.18,0.20,0.30,0.32])[0]
    work_life_balance = random.choices([1,2,3,4],[0.10,0.23,0.45,0.22])[0]
    env_satisfaction = random.choices([1,2,3,4],[0.18,0.21,0.30,0.31])[0]

    base_income = {
        "Sales Executive": 6500,"Sales Representative": 3200,"Manager": 12000,
        "Research Scientist": 4800,"Laboratory Technician": 3000,
        "Manufacturing Director": 11000,"Healthcare Representative": 5500,
        "Research Director": 14000,"Human Resources": 3500,"HR Manager": 9500
    }[role]
    monthly_income = int(np.clip(np.random.normal(base_income, base_income*0.18), base_income*0.6, base_income*1.5))

    num_companies_worked = random.choices([0,1,2,3,4,5,6],[0.05,0.25,0.20,0.18,0.13,0.10,0.09])[0]
    promotion_last = random.choices([0,1,2,3,4,5],[0.35,0.25,0.18,0.12,0.06,0.04])[0]
    marital = random.choices(["Single","Married","Divorced"],[0.32,0.46,0.22])[0]

    # attrition risk score (latent, drives the label but isn't a column itself)
    risk = 0
    risk += 2.2 if overtime == "Yes" else 0
    risk += (4 - job_satisfaction) * 0.9
    risk += (4 - work_life_balance) * 0.6
    risk += (4 - env_satisfaction) * 0.5
    risk += 1.4 if distance > 15 else 0
    risk += 1.6 if years_at_company <= 1 else 0
    risk += 1.0 if marital == "Single" else 0
    risk += 1.3 if monthly_income < base_income*0.8 else 0
    risk -= 1.0 if promotion_last <= 1 and years_at_company > 3 else 0  # stagnation actually raises risk, handled below
    risk += 1.1 if (promotion_last >= 4) else 0  # long since promoted

    prob = 1/(1+np.exp(-(risk-7.8)/1.6))
    attrition = "Yes" if random.random() < prob else "No"

    rows.append({
        "EmployeeID": i,
        "Age": age,
        "Gender": gender,
        "Department": dept,
        "JobRole": role,
        "MaritalStatus": marital,
        "MonthlyIncome": monthly_income,
        "YearsAtCompany": years_at_company,
        "DistanceFromHome": distance,
        "OverTime": overtime,
        "JobSatisfaction": job_satisfaction,
        "WorkLifeBalance": work_life_balance,
        "EnvironmentSatisfaction": env_satisfaction,
        "NumCompaniesWorked": num_companies_worked,
        "YearsSinceLastPromotion": promotion_last,
        "Attrition": attrition
    })

df = pd.DataFrame(rows)
df.to_csv("data/hr_employees.csv", index=False)
print(df.shape)
print(df.Attrition.value_counts(normalize=True))
print(df.groupby("Department").Attrition.apply(lambda s: (s=="Yes").mean()))
