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

/* Fit the PD model and write predicted probabilities in one pass, so the
   LGD / EAD / Expected-Loss stages below have a prob_default to work with. */
proc logistic data=work.feature_data descending;
    class employment_type / param=ref;
    model default_flag =
        age income loan_amount credit_score past_defaults debt_to_income;
    output out=work.scored p=prob_default;
run;

data work.final_pd;
    set work.scored;
    if prob_default < 0.2 then final_risk = "Low";
    else if prob_default < 0.5 then final_risk = "Medium";
    else final_risk = "High";
run;

/* LGD (Loss Given Default) — rule-based on DTI, from Credit_Risk_Model.sas */
data work.lgd_data;
    set work.final_pd;
    if debt_to_income < 0.3 then lgd = 0.30;
    else if debt_to_income < 0.6 then lgd = 0.55;
    else lgd = 0.80;
run;

/* EAD (Exposure at Default) — proxy on DTI, from Credit_Risk_Model.sas */
data work.ead_data;
    set work.lgd_data;
    if debt_to_income > 0.6 then ead = loan_amount * 0.95;
    else if debt_to_income > 0.3 then ead = loan_amount * 0.80;
    else ead = loan_amount * 0.65;
run;

/* EXPECTED LOSS (EL = PD x LGD x EAD), from Credit_Risk_Model.sas */
data work.el_data;
    set work.ead_data;
    expected_loss = prob_default * lgd * ead;
run;

proc means data=work.el_data mean sum min max;
    var prob_default lgd ead expected_loss;
    title "Expected Loss Summary (EL = PD x LGD x EAD)";
run;

proc sql;
    select final_risk,
           count(*) as customers,
           mean(prob_default) as avg_pd format=percent8.2,
           mean(lgd) as avg_lgd format=percent8.2,
           mean(ead) as avg_ead format=dollar12.0,
           sum(expected_loss) as total_el format=dollar16.0
    from work.el_data
    group by final_risk
    order by final_risk;
    title "Expected Loss Breakdown by Risk Segment";
quit;
