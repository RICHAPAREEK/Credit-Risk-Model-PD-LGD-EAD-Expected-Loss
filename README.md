# Credit Risk Model — PD, LGD, EAD & Expected Loss
**Language:** SAS Studio | **Domain:** Banking & Credit Risk | **Dataset:** 10,000 Loan Records

---

## Project Overview

This end-to-end credit risk model estimates the **Expected Loss (EL)** on a loan portfolio using the Basel II/III standard framework. The pipeline covers data cleaning, feature engineering, logistic regression for Probability of Default (PD), rule-based LGD and EAD estimation, and full model validation — all built in SAS.

**Business Question:** Given a portfolio of 10,000 loan applicants, which customers are likely to default, and what is the bank's total financial exposure?

---

## Basel II/III Framework Implemented

```
Expected Loss (EL) = PD × LGD × EAD
```

| Component | Full Form | What it means |
|-----------|-----------|---------------|
| **PD** | Probability of Default | Likelihood a borrower will default |
| **LGD** | Loss Given Default | % of exposure the bank cannot recover |
| **EAD** | Exposure at Default | Outstanding amount at time of default |
| **EL** | Expected Loss | Estimated financial loss per customer |

---

## Pipeline Architecture

```
Raw CSV Data
     │
     ▼
Data Cleaning        → Missing value imputation, outlier removal, logical checks
     │
     ▼
Feature Engineering  → EMI, Debt-to-Income Ratio, Credit Score Risk Band
     │
     ▼
EDA                  → Descriptive stats, default rates by risk band, distributions
     │
     ▼
Train/Test Split     → 70/30 stratified via PROC SURVEYSELECT (seed=42)
     │
     ▼
PD Model             → PROC LOGISTIC (binary logit, Fisher's scoring)
     │
     ▼
Model Validation     → AUC, Gini, KS Statistic, Confusion Matrix, ROC Curve
     │
     ▼
LGD Estimation       → Rule-based on Debt-to-Income ratio
     │
     ▼
EAD Estimation       → Loan utilization proxy using DTI
     │
     ▼
Expected Loss        → EL = PD × LGD × EAD per customer
     │
     ▼
Risk Segmentation    → Low / Medium / High final risk buckets
```

---

## Key Results

| Metric | Value |
|--------|-------|
| AUC (Test Set) | **0.9906** |
| Gini Coefficient | **0.9739** |
| KS Statistic | **0.9119** |
| Model Accuracy | **93.6%** |
| Sensitivity (Recall) | **93.7%** |
| Specificity | **93.5%** |

### Expected Loss by Risk Segment

| Risk Segment | Customers | Avg PD | Avg LGD | Avg EAD | Total Expected Loss |
|---|---|---|---|---|---|
| High | 1,615 | 94.91% | 47.80% | ₹4,96,113 | ₹41.4 Cr |
| Medium | 195 | 33.75% | 38.21% | ₹3,68,017 | ₹1.04 Cr |
| Low | 1,190 | 2.28% | 32.71% | ₹2,54,074 | ₹33.7 L |

---

## Features Used in PD Model

| Feature | Odds Ratio | Interpretation |
|---------|-----------|----------------|
| `past_defaults` | **266.2x** | Strongest predictor — prior default history |
| `debt_to_income` | **17.5x** | High DTI signals repayment stress |
| `credit_score` | **0.975** | Higher score → lower default probability |
| `income` | ~1.000 | Higher income → marginally lower risk |
| `loan_amount` | ~1.000 | Higher loan → marginally higher risk |
| `age` | 0.998 | Not statistically significant (p=0.74) |

---

## Model Validation Techniques

- **ROC Curve & AUC** — measures discriminatory power (0.99 = near-perfect separation)
- **Gini Coefficient** — `2 × AUC − 1`; industry standard for scorecard performance
- **KS Statistic** — maximum separation between defaulter and non-defaulter distributions (0.91)
- **Hosmer-Lemeshow Test** — goodness-of-fit for logistic regression calibration
- **Confusion Matrix** — classification accuracy at 0.5 probability cutoff

---

## Dataset Variables

| Variable | Type | Description |
|----------|------|-------------|
| `customer_id` | Numeric | Unique identifier |
| `age` | Numeric | Borrower age |
| `income` | Numeric | Annual income |
| `loan_amount` | Numeric | Principal loan amount |
| `loan_tenure` | Numeric | Loan duration (months) |
| `credit_score` | Numeric | Bureau credit score (300–900) |
| `past_defaults` | Numeric | Number of prior defaults |
| `employment_type` | Char | Salaried / Self-employed |
| `city` | Char | Borrower city |
| `default_flag` | Numeric | 1 = defaulted, 0 = non-default (target) |
| `emi` | Numeric | Engineered: loan_amount / loan_tenure |
| `debt_to_income` | Numeric | Engineered: emi / income |
| `risk_band` | Char | Engineered: Low / Med / High (credit score based) |

---

## SAS Procedures Used

| Procedure | Purpose |
|-----------|---------|
| `PROC IMPORT` | Load CSV data |
| `PROC MEANS` | Descriptive statistics, median imputation |
| `PROC FREQ` | Frequency tables, default rate analysis |
| `PROC SQL` | Aggregations, expected loss summary |
| `PROC SURVEYSELECT` | Stratified 70/30 train/test split |
| `PROC LOGISTIC` | Logistic regression PD model + ROC |
| `PROC NPAR1WAY` | KS statistic for model separation |
| `PROC SGPLOT` | Visualizations (histograms, box plots, bar charts) |
| `DATA step` | Feature engineering, risk segmentation, EL computation |

---

## Files

```
├── Credit_Risk_Improved_Model.sas   # Full SAS pipeline
├── README.md                        # This file
```

---

## Skills Demonstrated

`SAS` `Logistic Regression` `Credit Risk Modeling` `PD / LGD / EAD` `Basel II/III` `Feature Engineering` `Model Validation` `ROC / AUC / KS` `Risk Segmentation` `Expected Loss` `Banking Analytics`
