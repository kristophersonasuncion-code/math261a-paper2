# ==============================================================================
# MATH 261A Paper 2 — Script 01: Data Cleaning & Merging
# Input:  Raw 2025-26 CDE files in data/raw/
# Output: data/cleaned/ca_hs_ag_2526.rds (N = 1,268 traditional public HS)
# ==============================================================================

library(tidyverse)

# Combine County (2), District (5), and School (7) codes into a 14-digit ID
make_cds <- function(county, district, school) {
  paste0(
    str_pad(str_trim(county), width = 2, pad = "0"),
    str_pad(str_trim(district), width = 5, pad = "0"),
    str_pad(str_trim(school), width = 7, pad = "0")
  )
}

# Replace CDE's privacy asterisk ("*") with NA and convert to numbers
clean_num <- function(x) {
  as.numeric(na_if(str_trim(x), "*"))
}

# 1. Load raw CDE files as character to preserve leading zeros
acgr_raw   <- read_tsv("data/raw/acgr26-v2.txt", col_types = cols(.default = "c"), show_col_types = FALSE)
susp_raw   <- read_tsv("data/raw/suspension26.txt", col_types = cols(.default = "c"), show_col_types = FALSE)
enroll_raw <- read_tsv("data/raw/cdenroll2526.txt", col_types = cols(.default = "c"), show_col_types = FALSE)
el_raw     <- read_tsv("data/raw/fileselsch.txt", col_types = cols(.default = "c"), show_col_types = FALSE)

# 2. Clean and standardize each table to one row per school
acgr_clean <- acgr_raw %>%
  filter(AggregateLevel == "S", ReportingCategory == "TA") %>%
  transmute(
    CDSCode    = make_cds(CountyCode, DistrictCode, SchoolCode),
    SchoolName = str_trim(SchoolName),
    Charter    = str_trim(CharterSchool),
    DASS       = str_trim(DASS),
    AG_Rate    = clean_num(`Met UC/CSU Grad Req's (Rate)`)
  ) %>%
  distinct(CDSCode, .keep_all = TRUE)

susp_clean <- susp_raw %>%
  filter(AggregateLevel == "S", ReportingCategory == "TA") %>%
  transmute(
    CDSCode   = make_cds(CountyCode, DistrictCode, SchoolCode),
    Susp_Rate = clean_num(`Suspension Rate (Total)`)
  ) %>%
  distinct(CDSCode, .keep_all = TRUE)

enroll_clean <- enroll_raw %>%
  filter(AggregateLevel == "S", ReportingCategory == "TA") %>%
  transmute(
    CDSCode   = make_cds(CountyCode, DistrictCode, SchoolCode),
    Total_Enr = clean_num(TOTAL_ENR)
  ) %>%
  distinct(CDSCode, .keep_all = TRUE)

el_clean <- el_raw %>%
  mutate(
    CDSCode  = str_pad(str_trim(CDS), width = 14, pad = "0"),
    EL_Count = clean_num(TOTAL_EL)
  ) %>%
  group_by(CDSCode) %>%
  summarise(EL_Total = sum(EL_Count, na.rm = TRUE), .groups = "drop")

# 3. Merge and filter to traditional public high schools
analysis_df <- acgr_clean %>%
  inner_join(susp_clean, by = "CDSCode") %>%
  inner_join(enroll_clean, by = "CDSCode") %>%
  left_join(el_clean, by = "CDSCode") %>%
  mutate(
    EL_Total = replace_na(EL_Total, 0),
    EL_Pct   = (EL_Total / Total_Enr) * 100
  ) %>%
  filter(
    DASS == "No",
    Charter == "No",
    !is.na(AG_Rate),
    !is.na(Susp_Rate),
    Total_Enr > 0,
    EL_Pct <= 100
  ) %>%
  select(CDSCode, SchoolName, AG_Rate, Susp_Rate, EL_Pct, Total_Enr)

# 4. Save cleaned dataset
saveRDS(analysis_df, "data/cleaned/ca_hs_ag_2526.rds")
cat("Saved clean dataset with N =", nrow(analysis_df), "schools and", ncol(analysis_df), "columns.\n")