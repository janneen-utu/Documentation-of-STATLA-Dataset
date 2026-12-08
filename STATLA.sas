libname lib '\\utuhome.utu.fi\janeng\Henkilökohtaiset\ViLLE\Julkaisu Learning Analytics\Analyysit, julkaisu 2';
libname library '\\utuhome.utu.fi\janeng\Henkilökohtaiset\ViLLE\Julkaisu Learning Analytics\Analyysit, julkaisu 2';

proc contents data=lib.JE_DATA;run;

data work;
set lib.JE_DATA;
rename VUOSI=YEAR question_5=BACKG_1;
rename question_7_row_1=BACKG_2;
rename question_8=BACKG_3;
rename question_10=BACKG_4;
rename S1-S51 = STARS_1-STARS_51;
rename C1-C23=CEQ_1-CEQ_23;
rename T1=PERF_1 T2=PERF_2 T3=PERF_3 T4=PERF_4 T5=PERF_5;
rename H1=PERF_6 H2=PERF_7 H3=PERF_8 H4=PERF_9 H5=PERF_10 H6=PERF_11 PST_MOODLE=PERF_12 PST_VILLE=PERF_13;
rename question_11_row_1=PERF_14 question_11_row_2=PERF_15 question_11_row_3=PERF_16;
rename question_12=PERF_17;
rename E1=PERF_18 E2=PERF_19 E3=PERF_20 E4=PERF_21 E5=PERF_22;
rename E6=PERF_23 E7=PERF_24 E8=PERF_25 E9=PERF_26 E10=PERF_27 E11=PERF_28;
rename PST_EXAM=PERF_29;
rename S1S_100r=ATT_1 S2S_100r=ATT_2 S3S_100r=ATT_3 S4S_100r=ATT_4;
rename C1S_100r=TEACH_1 C2S_100r=TEACH_2  C3S_100r=TEACH_3  C4S_100r=TEACH_4  C5S_100r=TEACH_5 ;
STARS_16=0;
STARS_18=0; 
STARS_19=0; 
STARS_2=0; 
STARS_20=0;
STARS_23=0;
STARS_30=0;
STARS_6=0;
STARS_7=0;
    PERF_30 = input(studentGrade, best32.);
run;

proc datasets library=work nolist;
    modify work;
    attrib _all_ label=' ' format=;
quit;

proc contents data=work;run;

data work2;
*format BACKG_1 BACKG_1f. BACKG_3 BACKG_3f. BACKG_4 BACKG_4f. STARS_1-STARS_51 LIK. CEQ_1-CEQ_23 LIK.;

*label YEAR="Data Collection Year" BACKG_1="Academic years studied" BACKG_2="Number of total credits so far"
BACKG_3="Mathematics in general upper secondary school" 
BACKG_4="Previous experience on learning environments such as used during the course"
ATT_1="Worth of statistics, 0-100" ATT_2="Interpretation anxiety, 0-100" ATT_3="Test and class anxiety, 0-100" 
ATT_4="computational self-concept, 0-100" TEACH_1="Good teaching, 0-100" TEACH_2="Clear goals and standards, 0-100" 
TEACH_3="Appropriate workload, 0-100" TEACH_4="Appropriate assessment, 0-100" TEACH_5="Generic skills, 0-100";
set work;
keep YEAR BACKG_1 BACKG_2 BACKG_3 BACKG_4 PERF_1-PERF_30 STARS_1-STARS_51 CEQ_1-CEQ_23 ATT_1 ATT_2 ATT_3
ATT_4 TEACH_1 TEACH_2 TEACH_3 TEACH_4 TEACH_5 PERF_1-PERF_30;
run;

proc contents data=work2;run;

*proc freq data=lib.JE_DATA;*table S1;run;
*proc freq data=work2;*table STARS_1;;run;
%let vars   = YEAR, BACKG_1, BACKG_2, BACKG_3, BACKG_4;
%let vars2b = ATT_1, ATT_2, ATT_3, ATT_4; 
%let vars3b = TEACH_1, TEACH_2, TEACH_3, TEACH_4, TEACH_5;

%macro varlist(prefix, max);
    %do i = 1 %to &max;
        &prefix.&i %if &i < &max %then %str(,);
    %end;
%mend;

proc sql;
    create table work3 as
    select &vars,
           %varlist(STARS_, 51),
           &vars2b,
           %varlist(CEQ_, 23),
           &vars3b,
           %varlist(PERF_, 30)
    from work2;
quit;

proc contents data=work3;run;

proc export data=work3
    outfile="c:/temp/STATLA.csv"
    dbms=csv
    replace;
run;

* Data Import from .csv format;

proc import datafile="c:/temp/STATLA.csv"
    out=STATLA_raw
    dbms=csv
    replace;
    getnames=yes;
run;

* Formats of categorical variables;

proc contents data=statla_raw;run;


proc format;
    value BACKG_1f 1 = "1" 2 = "2" 3 = "3 or more";
    value BACKG_3f 1="Ordinary" 2="Advanced" 3="None";
	value BACKG_4f 1="Yes" 2="No";
	value LIK 1=”Very Easy” 2=”Easy” 3=”Not Easy or Difficult” 4=”Difficult” 5=”Very difficult”;
	value LIK2_ 1="Strongly disagree" 2="Somewhat disagree" 3="Nor disagree or agree" 4="Agree" 5="Strongly agree";

run;

* Setting variable and value labels;

proc contents data=work3;run;

data STATLA;
set STATLA_RAW;
format BACKG_1 BACKG_1f. BACKG_3 BACKG_3f. BACKG_4 BACKG_4f. STARS_1-STARS_23 LIK.  STARS_24-STARS_51 LIK2_. CEQ_1-CEQ_23 LIK2_.;

label YEAR="Data Collection Year" BACKG_1="Academic years studied" BACKG_2="Number of total credits so far"
BACKG_3="Mathematics in general upper secondary school" 
BACKG_4="Previous experience on learning environments such as used during the course"

ATT_1="Worth of statistics, 0-100" ATT_2="Interpretation anxiety, 0-100" ATT_3="Test and class anxiety, 0-100" 
ATT_4="computational self-concept, 0-100" 

TEACH_1="Good teaching, 0-100" TEACH_2="Clear goals and standards, 0-100" 
TEACH_3="Appropriate workload, 0-100" TEACH_4="Appropriate assessment, 0-100" TEACH_5="Generic skills, 0-100"

PERF_12="Compulsory Exercises, total" PERF_13="Voluntary Exercises, total"
PERF_14="Total number of hours with the teaching" PERF_15="Total number of hours with home assignments" PERF_16="Total number of hours with preparing for the exam"

PERF_17="Collaboration with other students during the course"

PERF_28="Extra points earned from exercises" PERF_29="Exam points, total" PERF_30="Exam Grade"

;

run;

proc contents data=statla_raw;run;

* Adding variable labels;

%macro stars_labels;
    proc datasets library=work nolist;
        modify STATLA;
        %do i=1 %to 51;
            label STARS_&i = "STARS item &i";
        %end;
    quit;
%mend;

%stars_labels;

%macro ceq_labels;
    proc datasets library=work nolist;
        modify STATLA;
        %do i=1 %to 23;
            label CEQ_&i = "CEQ item &i";
        %end;
    quit;
%mend;

%ceq_labels;

%macro perf_labels1;
    proc datasets library=work nolist;
        modify STATLA;
        %do i=1 %to 5;
            label PERF_&i = "Compulsory exercises week %eval(&i+1)";
        %end;
    quit;
%mend;

%perf_labels1;

%macro perf_labels2;
    proc datasets library=work nolist;
        modify STATLA;
        %do i=6 %to 11;
            label PERF_&i = "Voluntary exercises week %eval(&i-5)";
        %end;
    quit;
%mend;

%perf_labels2;

%macro perf_labels3;
    proc datasets library=work nolist;
        modify STATLA;
        %do i=18 %to 27;
            label PERF_&i = "Exam section %eval(&i-17)";
        %end;
    quit;
%mend;

%perf_labels3;

* Data Describtion;

proc contents data=STATLA;run;

* Example analysis from the article;
* Descriptives;

proc freq data=STATLA;
table BACKG_1 BACKG_3 BACKG_4;
run;

proc means data=STATLA n mean min max;
var BACKG_2;
run;

proc means data=STATLA n mean median std;
var ATT_1-ATT_4 TEACH_1-TEACH_5 PERF_12-PERF_17 PERF_29 PERF_30;
run;

* Cronbach's Alfa;

proc corr data=STATLA nocorr alpha;
var STARS_26 STARS_28 STARS_29 STARS_33 STARS_35 STARS_37 STARS_40 STARS_50;
run;

proc corr data=STATLA nocorr alpha;
var STARS_9 STARS_11 STARS_12 STARS_14;
run;

proc corr data=STATLA nocorr alpha;
var STARS_1 STARS_8;
run;

proc corr data=STATLA nocorr alpha;
var STARS_25 STARS_31 STARS_34 STARS_38 STARS_39 STARS_51;
run;

proc corr data=STATLA nocorr alpha;
var CEQ_1 CEQ_2 CEQ_3 CEQ_4 CEQ_5 CEQ_6;
run;

proc corr data=STATLA nocorr alpha;
var CEQ_7 CEQ_8 CEQ_9 CEQ_10;
run;

proc corr data=STATLA nocorr alpha;
var CEQ_11 CEQ_12 CEQ_13 CEQ_14 CEQ_15 CEQ_16;
run;

proc corr data=STATLA nocorr alpha;
var CEQ_18 CEQ_19;
run;

proc corr data=STATLA nocorr alpha;
var CEQ_20 CEQ_21 CEQ_22 CEQ_23;
run;

* Some correlations;

proc corr data=STATLA;
var ATT_1-ATT_4 PERF_29;
run;

proc corr data=STATLA;
var TEACH_1-TEACH_5 PERF_29;
run;

proc corr data=STATLA;
var PERF_12 PERF_13 PERF_29;
run;
