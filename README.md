# Title

Kristopher Asuncion

## Project Overview

This project investigates the relationship between school suspension rates and UC/CSU A–G college-preparatory completion rates across California’s traditional public high schools during the 2025–2026 academic year ($N = 1,268$). Using school-level records merged from four California Department of Education (CDE) datasets, we estimate nested Ordinary Least Squares (OLS) multiple linear regression models controlling for English Learner (EL) proportion and total student enrollment. Holding EL proportion and enrollment constant, a 1 percentage-point increase in suspension rate is associated with a 1.75 percentage-point decrease in A–G completion ($p < 0.001$), and a nested ANOVA partial $F$-test confirms that adding suspension rate significantly improves model fit ($F(1, 1264) = 76.11$, $p < 0.001$).

## Data

The data used in this project are publicly available from the California Department of Education Data and Statistics website (https://www.cde.ca.gov/ds/)

1.  UC/CSU A-G Completion:  Four-Year Adjusted Cohort Graduation Rate (ACGR) and Outcome Data (acgr26-v2.txt, 2025-26)
2.  Total Enrollment:  Census Day Enrollment Data (cdenroll2526.txt, 2025-26)
3.  English Learners:  English Learners Data (fileselsch.txt, 2025-26)
4.  Suspension Rates:  Suspension Data (suspension26.txt, 2025-26)

The files are public-use aggregate school records released by the California Department of Education.

## External Resources and Generative AI/LLM Disclosure

Generative AI tools (Google Gemini) were used during this project for: 
*assistance in coding the Quarto markdown template, editing grammar, organizing workflow, and citation formatting
*support in coding and debugging R scripts for data cleanup and merging, nested ANOVA comparisons, and regression diagnostic plots. 


## Acknowledgements