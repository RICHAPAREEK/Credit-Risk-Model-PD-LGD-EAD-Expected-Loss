/* Data cleaning + feature engineering, adapted from Credit_Risk_Model.sas.
   The external `bank` libname and PROC IMPORT are replaced with work.loan_data
   (see autoexec); the cleaning and feature-engineering logic is unchanged. */

/* Compute median income (for imputation) */
proc means data=work.loan_data noprint;
    var income;
    output out=work.median_income(keep=median_income) median=median_income;
run;

/* Clean and prepare dataset */
data work.clean_data;

    /* Load median value once */
    if _n_ = 1 then set work.median_income;

    /* Read main dataset */
    set work.loan_data;

    /* 1. MISSING VALUE HANDLING */
    if income = . then income = median_income;
    if credit_score = . then delete;
    if loan_amount = . then delete;

    /* 2. DATA VALIDATION (LOGICAL CHECKS) */
    if age < 18 then delete;
    if loan_amount <= 0 then delete;

    /* 3. OUTLIER TREATMENT */
    if income > 1000000 then delete;

    /* 4. CATEGORICAL CLEANING */
    if employment_type not in ("Salaried","Self-employed") then delete;

run;

/* FEATURE ENGINEERING */
data work.feature_data;
    set work.clean_data;

    /* EMI = simple monthly installment proxy */
    emi = loan_amount / loan_tenure;

    /* Debt-to-Income ratio */
    debt_to_income = emi / income;

    /* Credit score based risk band */
    if credit_score >= 750 then risk_band = "Low";
    else if credit_score >= 600 then risk_band = "Medium";
    else risk_band = "High";

run;

proc print data=work.feature_data (obs=10);
    var customer_id credit_score risk_band emi debt_to_income;
    title "Cleaned + Feature-Engineered Sample";
run;
