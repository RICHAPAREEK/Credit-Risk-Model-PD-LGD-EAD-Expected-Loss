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

/* TRAIN / TEST SPLIT (70/30), from Credit_Risk_Model.sas */
proc surveyselect data=work.feature_data
    out=work.split_data
    method=srs
    samprate=0.7
    outall
    seed=42;
run;

data work.train work.test;
    set work.split_data;
    if Selected = 1 then output work.train;
    else output work.test;
run;

proc freq data=work.split_data;
    tables Selected;
    title "Train/Test Split Check";
run;
