/* Cleaning + feature engineering, from Credit_Risk_Model.sas.
   (bank libname + PROC IMPORT replaced by work.loan_data in autoexec.) */
proc means data=work.loan_data noprint;
    var income;
    output out=work.median_income(keep=median_income) median=median_income;
run;

data work.clean_data;
    if _n_ = 1 then set work.median_income;
    set work.loan_data;
    if income = . then income = median_income;
    if credit_score = . then delete;
    if loan_amount = . then delete;
    if age < 18 then delete;
    if loan_amount <= 0 then delete;
    if income > 1000000 then delete;
    if employment_type not in ("Salaried","Self-employed") then delete;
run;

data work.feature_data;
    set work.clean_data;
    emi = loan_amount / loan_tenure;
    debt_to_income = emi / income;
    if credit_score >= 750 then risk_band = "Low";
    else if credit_score >= 600 then risk_band = "Medium";
    else risk_band = "High";
run;

/* Fit the PD model and score predicted probabilities in one pass, so the
   KS statistic below has a prob_default to separate on. */
proc logistic data=work.feature_data descending;
    class employment_type / param=ref;
    model default_flag =
        age income loan_amount credit_score past_defaults debt_to_income;
    output out=work.scored p=prob_default;
run;

/* KS Statistic — Defaulters vs Non-Defaulters, from Credit_Risk_Model.sas.
   PROC NPAR1WAY EDF reports the Kolmogorov-Smirnov two-sample statistic. */
proc npar1way data=work.scored edf;
    class default_flag;
    var prob_default;
    title "KS Statistic — Defaulters vs Non-Defaulters";
run;
