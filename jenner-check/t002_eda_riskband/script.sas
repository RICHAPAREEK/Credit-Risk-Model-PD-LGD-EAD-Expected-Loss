/* Mock loan portfolio standing in for loan_data.csv (same column shape as the
   project's data dictionary: customer_id age income loan_amount loan_tenure
   credit_score past_defaults employment_type city default_flag). */
data work.loan_data;
    length employment_type $13 city $12;
    input customer_id age income loan_amount loan_tenure credit_score
          past_defaults employment_type $ city $ default_flag;
    datalines;
1 43 31000 400000 24 487 3 Salaried Pune 1
2 55 35000 170000 30 672 1 Salaried Mumbai 0
3 26 58000 220000 48 772 2 Salaried Bengaluru 0
4 26 36000 170000 78 518 0 Salaried Bengaluru 0
5 42 57000 670000 36 502 1 Salaried Pune 1
6 27 58000 180000 84 555 1 Self-employed Kolkata 0
7 60 51000 380000 54 577 3 Salaried Mumbai 0
8 56 53000 710000 60 823 1 Salaried Mumbai 0
9 33 70000 360000 36 700 1 Salaried Kolkata 0
10 43 43000 590000 60 754 1 Self-employed Mumbai 0
11 40 52000 590000 30 481 2 Self-employed Hyderabad 1
12 51 40000 600000 66 792 0 Self-employed Pune 0
13 30 53000 180000 48 597 0 Salaried Chennai 0
14 54 27000 250000 72 655 1 Salaried Kolkata 0
15 58 39000 600000 66 633 2 Self-employed Delhi 1
16 34 31000 290000 48 456 1 Salaried Pune 1
17 32 48000 490000 60 762 1 Salaried Hyderabad 0
18 26 51000 700000 78 650 0 Self-employed Mumbai 0
19 48 25000 270000 30 556 1 Salaried Pune 0
20 29 22000 510000 36 724 0 Self-employed Bengaluru 1
21 36 61000 390000 36 774 0 Self-employed Bengaluru 0
22 30 29000 690000 72 688 1 Self-employed Mumbai 0
23 44 69000 310000 72 804 0 Salaried Delhi 0
24 56 45000 240000 78 463 3 Self-employed Hyderabad 0
25 39 55000 380000 36 632 3 Self-employed Hyderabad 1
26 35 37000 670000 66 828 3 Salaried Bengaluru 0
27 24 23000 650000 54 691 0 Self-employed Chennai 0
28 45 45000 200000 48 502 0 Salaried Pune 0
29 23 52000 560000 60 779 0 Salaried Chennai 0
30 35 52000 710000 36 672 3 Self-employed Mumbai 0
31 48 . 400000 30 821 0 Salaried Mumbai 0
32 52 63000 . 84 755 5 Self-employed Delhi 1
33 31 23000 150000 30 719 2 Salaried Chennai 0
34 35 35000 160000 54 558 0 Salaried Kolkata 0
35 39 56000 410000 36 481 4 Self-employed Chennai 1
36 56 48000 670000 78 516 1 Salaried Kolkata 0
37 34 60000 150000 36 538 0 Salaried Bengaluru 1
38 56 55000 500000 72 504 4 Salaried Delhi 1
39 25 28000 470000 72 737 0 Salaried Chennai 0
40 55 60000 470000 48 804 0 Self-employed Bengaluru 0
41 56 38000 500000 48 679 0 Salaried Chennai 0
42 27 64000 300000 66 487 0 Self-employed Kolkata 0
43 32 67000 560000 60 523 0 Salaried Chennai 0
44 29 47000 710000 72 533 5 Salaried Delhi 1
45 55 47000 360000 66 550 0 Salaried Hyderabad 0
46 44 57000 440000 72 810 0 Self-employed Bengaluru 0
47 55 26000 220000 48 503 0 Self-employed Mumbai 0
48 34 39000 630000 36 666 3 Self-employed Chennai 1
49 55 58000 460000 60 495 0 Salaried Chennai 0
50 40 23000 550000 30 583 0 Salaried Mumbai 1
51 30 51000 150000 60 733 1 Self-employed Bengaluru 0
52 56 67000 300000 30 532 0 Salaried Delhi 0
53 42 55000 630000 48 598 1 Salaried Pune 0
54 24 38000 170000 24 459 2 Salaried Bengaluru 1
55 51 28000 570000 66 786 1 Self-employed Bengaluru 0
56 36 36000 360000 48 811 2 Salaried Chennai 0
57 26 30000 150000 30 770 2 Self-employed Chennai 0
58 28 64000 680000 66 709 2 Self-employed Bengaluru 0
59 41 24000 440000 36 530 0 Salaried Pune 0
60 44 57000 350000 48 467 5 Self-employed Delhi 1
61 23 43000 390000 30 693 0 Salaried Delhi 0
62 23 27000 310000 30 523 0 Salaried Chennai 1
63 42 62000 290000 30 749 5 Salaried Hyderabad 0
64 47 70000 350000 72 526 0 Salaried Mumbai 0
65 55 62000 420000 78 521 4 Salaried Kolkata 1
66 37 27000 160000 24 518 2 Salaried Chennai 0
67 58 25000 550000 24 770 1 Salaried Chennai 1
68 52 26000 620000 78 724 0 Salaried Hyderabad 0
69 39 26000 690000 54 570 2 Salaried Delhi 0
70 52 53000 690000 66 489 1 Self-employed Kolkata 1
71 35 26000 530000 36 619 0 Self-employed Bengaluru 0
72 23 52000 180000 72 587 5 Salaried Hyderabad 1
73 54 40000 600000 78 596 1 Self-employed Kolkata 1
74 58 34000 340000 30 692 0 Self-employed Mumbai 0
75 51 39000 390000 48 557 0 Salaried Delhi 0
76 39 45000 230000 84 773 1 Salaried Hyderabad 0
77 54 53000 400000 24 531 0 Self-employed Hyderabad 0
78 42 68000 240000 66 626 0 Salaried Kolkata 0
79 43 70000 360000 66 511 4 Salaried Hyderabad 1
80 41 38000 380000 30 651 0 Salaried Pune 0
81 40 25000 320000 30 476 3 Self-employed Hyderabad 0
82 38 39000 420000 78 611 0 Self-employed Kolkata 0
83 24 70000 550000 66 733 1 Salaried Mumbai 0
84 49 50000 540000 36 779 3 Self-employed Mumbai 0
85 58 30000 250000 72 662 0 Self-employed Pune 0
86 39 47000 560000 48 604 1 Self-employed Mumbai 1
87 33 26000 280000 78 704 1 Self-employed Pune 0
88 51 49000 230000 78 548 0 Salaried Pune 0
89 43 37000 380000 54 741 0 Salaried Hyderabad 0
90 47 48000 620000 78 557 0 Self-employed Kolkata 1
;
run;

/* Cleaning + feature engineering, from Credit_Risk_Model.sas.
   (bank libname + PROC IMPORT replaced by work.loan_data below.) */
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

/* EXPLORATORY DATA ANALYSIS, from Credit_Risk_Model.sas */
proc means data=work.feature_data n nmiss mean median std min max;
    var income loan_amount emi debt_to_income credit_score age;
    title "Descriptive Statistics — Key Variables";
run;

proc freq data=work.feature_data;
    tables risk_band default_flag / missing;
    title "Frequency — Risk Band and Default Flag";
run;

/* Default rate by risk band */
proc sql;
    select risk_band,
           count(*) as total_customers,
           sum(default_flag) as defaulters,
           calculated defaulters / calculated total_customers as default_rate format=percent8.2
    from work.feature_data
    group by risk_band
    order by risk_band;
    title "Default Rate by Risk Band";
quit;
