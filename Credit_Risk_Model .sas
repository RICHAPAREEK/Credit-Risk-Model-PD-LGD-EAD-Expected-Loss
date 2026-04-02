/* ------CREDIT RISK MODEL — PD, LGD, EAD, EXPECTED LOSS -----*/

libname bank '/home/u63461142/sasuser.v94/Credit Risk Basic Model';


 
/*   DATA IMPORT    */

proc import datafile='/home/u63461142/sasuser.v94/Credit Risk Basic Model/loan_data.csv'
    out=bank.loan_data
    dbms=csv
    replace;
    getnames=yes;
run;


/*   DATA CLEANING */


/* Compute median income (for imputation) */
proc means data=bank.loan_data noprint;
    var income;
    output out=bank.median_income(keep=median_income) median=median_income;
run;


/* Clean and prepare dataset */
data bank.clean_data;

    /* Load median value once */
    if _n_ = 1 then set bank.median_income;

    /* Read main dataset */
    set bank.loan_data;

    /* --------------------------------------------------------
       1. MISSING VALUE HANDLING
       -------------------------------------------------------- */
    if income = . then income = median_income;
    if credit_score = . then delete;
    if loan_amount = . then delete;

    /* --------------------------------------------------------
       2. DATA VALIDATION (LOGICAL CHECKS)
       -------------------------------------------------------- */
    if age < 18 then delete;
    if loan_amount <= 0 then delete;

    /* --------------------------------------------------------
       3. OUTLIER TREATMENT
       -------------------------------------------------------- */
    if income > 1000000 then delete;

    /* --------------------------------------------------------
       4. CATEGORICAL CLEANING
       -------------------------------------------------------- */
    if employment_type not in ("Salaried","Self-employed") then delete;

run;

/*  FEATURE ENGINEERING */
   
data bank.feature_data;
    set bank.clean_data;

    /* EMI = simple monthly installment proxy */
    emi = loan_amount / loan_tenure;

    /* Debt-to-Income ratio */
    debt_to_income = emi / income;

    /* Credit score based risk band */
    if credit_score >= 750 then risk_band = "Low";
    else if credit_score >= 600 then risk_band = "Medium";
    else risk_band = "High";

run;



/*   EXPLORATORY DATA ANALYSIS (EDA) */
 

proc means data=bank.feature_data n nmiss mean median std min max;
    var income loan_amount emi debt_to_income credit_score age;
    title "Descriptive Statistics — Key Variables";
run;

proc freq data=bank.feature_data;
    tables risk_band default_flag / missing;
    title "Frequency — Risk Band and Default Flag";
run;

/* Default rate by risk band */
proc sql;
    select risk_band,
           count(*) as total_customers,
           sum(default_flag) as defaulters,
           calculated defaulters / calculated total_customers as default_rate format=percent8.2
    from bank.feature_data
    group by risk_band
    order by risk_band;
    title "Default Rate by Risk Band";
quit;



/* TRAIN / TEST SPLIT (70/30) */

 

proc surveyselect data=bank.feature_data
    out=bank.split_data
    method=srs
    samprate=0.7
    outall
    seed=42;
run;

data bank.train bank.test;
    set bank.split_data;
    if Selected = 1 then output bank.train;
    else output bank.test;
run;

proc freq data=bank.split_data;
    tables Selected;
    title "Train/Test Split Check";
run;



/* LOGISTIC REGRESSION MODEL (PD MODEL) */

  
proc contents data=bank.feature_data;
run;

proc logistic data=bank.train descending outmodel=bank.pd_model plots=roc;
    class employment_type  / param=ref;

    model default_flag =
        age income loan_amount credit_score
        past_defaults debt_to_income
        / lackfit ctable pprob=0.5;

    title "Logistic Regression — PD Model (Training Set)";
run;



/*    SCORE ON TEST SET */
 

proc logistic inmodel=bank.pd_model;
    score data=bank.test out=bank.scored_test fitstat;
run;

data bank.scored_test;
    set bank.scored_test;
    prob_default = P_1;
run;



/*  MODEL VALIDATION */
  
 
/* 1. ROC Curve and AUC — computed from SCORED TEST SET */
  

proc logistic data=bank.scored_test descending;
    model default_flag(event='1') = prob_default
        / nofit outroc=bank.roc_curve;
    roc 'PD Model' pred=prob_default;
    title "ROC Curve — PD Model on Test Set";
run;

/*2.  Extract AUC and Gini — stored in a summary dataset */


ods output 
    ROCAssociation=bank.auc_table
    ROCcurve=bank.roc_curve;

proc logistic data=bank.train descending plots(only)=roc;

    model default_flag =
        age income loan_amount credit_score
        past_defaults debt_to_income;

    roc;

run;
proc contents data=bank.auc_table;
run;

proc print data=bank.auc_table;
run;

proc sql;
    create table bank.auc_summary as
    select 
        Area as AUC format=8.4,
        2*Area - 1 as Gini format=8.4
    from bank.auc_table
    where ROCModel = "Model";
quit;

proc print data=bank.auc_summary noobs;
    title "Model Performance — AUC and Gini Coefficient";
run;



/*2.1 Plot the ROC curve */
proc sgplot data=bank.roc_curve;
    series x=_1MSPEC_ y=_SENSIT_ / lineattrs=(color=steelblue thickness=2);
    lineparm x=0 y=0 slope=1 / lineattrs=(color=gray pattern=dash);
run;
/* 2.2: KS Statistic */
proc npar1way data=bank.scored_test edf;
    class default_flag;
    var prob_default;
    title "KS Statistic — Defaulters vs Non-Defaulters";
run;


/* 2.3: Confusion Matrix at 0.5 cutoff */

data bank.confusion;
    set bank.scored_test;
    predicted_default = (prob_default >= 0.5);
run;

proc freq data=bank.confusion;
    tables predicted_default * default_flag / nocol nopercent;
    title "Confusion Matrix — Predicted vs Actual (Cutoff = 0.5)";
run;


/*     RISK SEGMENTATION (FINAL PD OUTPUT) */
  

data bank.final_pd;
    set bank.scored_test;

    if prob_default < 0.2 then final_risk = "Low";
    else if prob_default < 0.5 then final_risk = "Medium";
    else final_risk = "High";
run;


/*    LGD (Loss Given Default) */
 /*  NOTE: Simplified rule-based . In production, LGD is
         modelled using regression (e.g., beta regression).
         Rationale: Higher DTI → borrower more stressed → 
         bank recovers less → higher LGD */

data bank.lgd_data;

    set bank.final_pd;

    if debt_to_income < 0.3 then lgd = 0.30;
    else if debt_to_income < 0.6 then lgd = 0.55;
    else lgd = 0.80;

run;



/*     EAD (Exposure at Default) */
/*    NOTE: Simplified proxy using loan amount and utilization. */
/*          In production, EAD uses Credit Conversion Factors (CCF). */
/*          Rationale: Higher DTI → borrower likely draws more */
/*          of available credit before defaulting. */


data bank.ead_data;
    set bank.lgd_data;

    if debt_to_income > 0.6 then ead = loan_amount * 0.95;
    else if debt_to_income > 0.3 then ead = loan_amount * 0.80;
    else ead = loan_amount * 0.65;

run;


/*  EXPECTED LOSS (EL = PD × LGD × EAD) */
/*    This is the Basel II/III standard formula  */

data bank.el_data;
    set bank.ead_data;

    expected_loss = prob_default * lgd * ead;

run;

/* Summary of Expected Loss */

proc means data=bank.el_data mean sum min max;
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
    from bank.el_data
    group by final_risk
    order by final_risk;
    title "Expected Loss Breakdown by Risk Segment";
quit;


/*  VISUALIZATIONS */

/*  1.Customer count by risk segment */

proc sgplot data=bank.el_data;
    vbar final_risk / fillattrs=(color=steelblue);
    xaxis label="Risk Category";
    yaxis label="Number of Customers";
    title "Customer Distribution by Risk Category";
run;


/* 2.  Default rate by risk band */

proc sgplot data=bank.el_data;
    vbar final_risk / response=default_flag stat=mean
                      fillattrs=(color=tomato);
    yaxis label="Default Rate" values=(0 to 1 by 0.1);
    xaxis label="Risk Category";
    title "Default Rate by Risk Category";
run;

/* 3. Credit score vs default */

proc sgplot data=bank.feature_data;
    vbox credit_score / category=default_flag;
    title "Credit Score Distribution by Default";
run;
/* 4. Debt-to-Income distribution */

proc sgplot data=bank.el_data;
    histogram debt_to_income / fillattrs=(color=mediumseagreen);
    density debt_to_income;
    xaxis label="Debt-to-Income Ratio";
    title "Distribution of Debt-to-Income Ratio";
run;

/* 5.  DTI by risk band — box plot */

proc sgplot data=bank.el_data;
    vbox debt_to_income / category=risk_band
                          fillattrs=(color=lightskyblue);
    xaxis label="Risk Band";
    yaxis label="Debt-to-Income Ratio";
    title "DTI Distribution by Risk Band";
run;

/* 6.  Expected Credit Loss (ECL) by risk band */

proc sgplot data=bank.el_data;
    vbar final_risk / response=expected_loss stat=sum
                      fillattrs=(color=darkorange);
    yaxis label="Total Expected Loss (INR)";
    xaxis label="Risk Category";
    title "Total Expected Loss by Risk Segment";
run;

/* 7. PD score distribution — model output */

proc sgplot data=bank.el_data;
    histogram prob_default / group=default_flag transparency=0.4;
    density prob_default / group=default_flag;
    xaxis label="Predicted Probability of Default";
    title "PD Score Distribution — Defaulters vs Non-Defaulters";
run;


/* FINAL SAMPLE OUTPUT CHECK */


proc print data=bank.el_data (obs=10);
    var credit_score risk_band prob_default lgd ead expected_loss final_risk;
    title "Sample Output — Top 10 Records";
run;


