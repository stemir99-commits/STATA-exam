** TAKE-HOME EXAM**

version 18

clear all

log using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM.smcl"

********** POINT 3 **********

use "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\carcom16.dta", clear
sort nquest nord
save, replace
use "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\lavoro.dta", clear
sort nquest nord
merge 1:1 nquest nord using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\carcom16.dta", update
keep if _merge == 3
drop _merge

merge m:1 nquest using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\alld2_fam.dta", update
keep if _merge == 3
drop _merge

merge m:1 nquest using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\risfam16.dta", update
keep if _merge == 3
drop _merge

merge m:1 nquest using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\q16c2.dta", update
keep if _merge == 3
drop _merge

merge m:1 nquest using "C:\Users\rober\OneDrive\Desktop\CCA-Econ\STATA\EXAM\ind16_stata\ricfam16.dta", update
keep if _merge == 3
drop _merge

********** POINT 4 **********
summarize eta
tabulate sex
tabulate area3
tabulate ncomp
summarize nperc
tabulate studio

bysort nquest: gen income = y[1]
preserve
bysort nquest: keep if _n == 1 
summarize income
restore

gen under_14 = eta < 15
bysort nquest: egen count_under14 = total(under_14)
preserve 
bysort nquest: keep if _n == 1 
summarize count_under14
restore

**Tentativi sbagliati di prima
// Conta quante persone hanno meno di 14 anni per ciascun valore di nquest
bysort nquest (eta): gen count_under_14 = sum(under_14)

// Mantieni il conteggio massimo per ciascun gruppo
bysort nquest (eta): replace count_under_14 = count_under_14[_N]
 
gen figlipar = parent if parent == 6 & eta <= 14 | parent == 7 & eta <= 14
egen uniqueparents = group(figlipar nquest)
bysort nquest (uniqueparents): gen unique_count = _n == 1
bysort nquest (uniqueparents): replace unique_count = sum(unique_count)
bysort nquest (uniqueparents): replace unique_count = unique_count[_N]

gen figli = .
replace figli = 1 if unique_count == 1
replace figli = 2 if unique_count == 2
replace figli = 3 if unique_count == 3
replace figli = 4 if unique_count == 4
replace figli = 5 if unique_count == 5
**Fino a qui

* Generate summary statistics for financial literacy questions (for head of household)
preserve
keep if nord == 1
tabulate qtasso
tabulate qint
tabulate qrisk1
restore

********** POINT 5 **********

label variable qtasso "Savings Account Understanding"
label variable qint "Interest Rate Comprehension"
label variable qrisk1 "Risk Awareness (Shares vs. Mutual Funds)"
label variable sex "Gender"
label variable area3 "Area of Residence"
label variable cleta5 "Age Class"

label define qtasso_lbl 1 "Less than 102 euros" 2 "Exactly 102 euros" 3 "More than 102 euros" 4 "Don't know" 5 "No answer"
label values qtasso qtasso_lbl

label define qint_lbl 1 "More" 2 "Less" 3 "The same" 4 "Don't know" 5 "No answer"
label values qint qint_lbl

label define qrisk_lbl 1 "True" 2 "False" 3 "Don't know" 4 "No answer"
label values qrisk1 qrisk_lbl

label define sex_lbl 1 "Male" 2 "Female"
label values sex sex_lbl

label define area_lbl 1 "North" 2 "Center" 3 "South and Islands"
label values area3 area_lbl

label define cleta5_lbl 1 "age<=34" 2 "35 to 44" 3 "45 to 54" 4 "55 to 64" 5 "age>65"
label values cleta5 cleta5_lbl

*Financial literacy questions by gender, ...

preserve
keep if nord == 1
gen FinQ1 = (qtasso == 3)
gen FinQ2 = (qint == 2)
gen FinQ3 = (qrisk1 == 2)
bysort sex: tabulate FinQ1
bysort sex: tabulate FinQ2
bysort sex: tabulate FinQ3
estpost tabstat FinQ1 FinQ2 FinQ3, listwise by(sex) 
esttab using table.tex, replace tex title("Financial awareness by gender") label
restore

preserve
keep if nord == 1
gen FinQ1 = (qtasso == 3)
gen FinQ2 = (qint == 2)
gen FinQ3 = (qrisk1 == 2)
bysort area3: tabulate FinQ1
bysort area3: tabulate FinQ2
bysort area3: tabulate FinQ3
estpost tabstat FinQ1 FinQ2 FinQ3, listwise by(area3) 
esttab using table.tex, replace tex title("Financial awareness by area") label
restore


preserve
keep if nord == 1
gen FinQ1 = (qtasso == 3)
gen FinQ2 = (qint == 2)
gen FinQ3 = (qrisk1 == 2)
bysort cleta5: tabulate FinQ1
bysort cleta5: tabulate FinQ2
bysort cleta5: tabulate FinQ3
estpost tabstat FinQ1 FinQ2 FinQ3, listwise by(cleta5) 
esttab using table.tex, replace tex title("Financial awareness by age class") label
restore 

********** POINT 6 **********


*Generate a binary variable for the age
gen age_class = (eta > 49)
tabulate age_class
label define age_classlbl 0 "<=49" 1 ">49"
label values age_class age_classlbl


gen fin_lit_score = 0
replace fin_lit_score = fin_lit_score + 1 if qtasso == 3
replace fin_lit_score = fin_lit_score + 1 if qint == 2
replace fin_lit_score = fin_lit_score + 1 if qrisk1 == 2

label variable fin_lit_score "Financial Literacy Score"

preserve
keep if nord == 1
bysort age_class: tabulate fin_lit_score
estpost tabstat fin_lit_score, listwise by(age_class) 
esttab using table.tex, replace tex title("Financial awareness by age class") label
restore 

preserve
keep if nord == 1
bysort sex: tabulate fin_lit_score
estpost tabstat fin_lit_score, listwise by(sex) 
esttab using table.tex, replace tex title("Financial awareness by age class") label
restore 


********** POINT 7 **********
gen indebtedness = mutuoin31 + cond(missing(mutuoin32), 0, mutuoin32) + cond(missing(mutuoin33), 0, mutuoin33)

preserve
keep if nord == 1
bysort area3: tabulate indebtedness
estpost tabstat indebtedness, listwise by(area3) 
esttab using table.tex, replace tex title("Financial awareness by area") label
restore 

preserve
keep if nord == 1
bysort area3: tabulate mutuoin31
estpost tabstat mutuoin31, listwise by(area3) 
esttab using table.tex, replace tex title("Financial awareness by area") label
restore 

preserve
keep if nord == 1
bysort area3: tabulate mutuoin32
estpost tabstat mutuoin32, listwise by(area3) 
esttab using table.tex, replace tex title("Financial awareness by area") label
restore 

preserve
keep if nord == 1
bysort area3: tabulate mutuoin33
estpost tabstat mutuoin33, listwise by(area3) 
esttab using table.tex, replace tex title("Financial awareness by area") label
restore 


*Histogram
graph bar mutuoin31, over(area3)
graph bar mutuoin32, over(area3)
graph bar mutuoin33, over(area3)

*Box-plot 
graph box mutuoin31, over(area3)
graph box mutuoin32, over(area3)
graph box mutuoin33, over(area3)

*Test to see if the differences are significant.
oneway mutuoin31 area3, tabulate

********** POINT 8 **********
preserve
keep if nord == 1
reg indebtedness sex eta studio area3 fin_lit_score, r
*Save in TeX
eststo: reg indebtedness eta sex studio area3 fin_lit_score, r
esttab using "regression_results.tex", replace title("Regressione Lineare sul Livello di Indebitamento")
restore


********** POINT 9 **********
tabstat mutuoin31 sex cleta5 studio area3 fin_lit_score, statistics(mean median sd skewness kurtosis)








