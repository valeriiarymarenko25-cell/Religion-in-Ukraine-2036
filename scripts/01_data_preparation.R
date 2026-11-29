library(tidyverse)
library(haven)
library(readxl)
library(janitor)
library(survey)
library(broom)


getwd()

list.files(recursive = TRUE)


# Import the WVS Trend File

wvs <- readRDS("data raw/Trends_VS_1981_2022_Rds_v4_1.rds")


# Inspect the dataset

dim(wvs)
names(wvs)
View(wvs)


# Identify relevant variables

variables <- c(
  "S003",
  "S002",
  "S020",
  "X002",
  "X003",
  "X001",
  "F050",
  "F024",
  "F028",
  "S017"
)

# Check whether the variables exist

data.frame(
  variable = variables,
  available = variables %in% names(wvs)
)


# Extract variable labels

available_variables <- intersect(variables, names(wvs))

for (v in available_variables) {
  cat(v, ":", attr(wvs[[v]], "label"), "\n")
}


# Inspect country codes

attr(wvs$S003, "labels")


# Filter observations for Ukraine

ukraine_wvs <- wvs %>%
  filter(S003 == 804)

# Check the size of the Ukrainian sample

dim(ukraine_wvs)

# Open the Ukrainian dataset

View(ukraine_wvs)


# Identify available survey years and waves

ukraine_wvs %>%
  count(S020, S002, name = "sample_size") %>%
  arrange(S020)

names(ukraine_wvs)[grepl("S002", names(ukraine_wvs))]

attr(ukraine_wvs$S002VS, "label")
attr(ukraine_wvs$S002VS, "labels")

ukraine_wvs %>%
  count(S020, S002VS, name = "sample_size") %>%
  arrange(S020)

variables <- c(
  "S003", "S002VS", "S020",
  "X002", "X003", "X001",
  "F050", "F024", "F028", "S017"
)

data.frame(
  variable = variables,
  available = variables %in% names(ukraine_wvs)
)

for (v in variables) {
  cat(v, ":", attr(ukraine_wvs[[v]], "label"), "\n")
}

attr(ukraine_wvs$F050, "labels")

table(ukraine_wvs$F050, useNA = "always")

attr(ukraine_wvs$F024, "labels")

table(ukraine_wvs$F024, useNA = "always")

attr(ukraine_wvs$F028, "labels")

table(ukraine_wvs$F028, useNA = "always")

table(ukraine_wvs$S020,
      ukraine_wvs$F050,
      useNA = "ifany")

table(ukraine_wvs$S020,
      ukraine_wvs$F024,
      useNA = "ifany")

table(ukraine_wvs$S020,
      ukraine_wvs$F028,
      useNA = "ifany")

# Year of birth

attr(ukraine_wvs$X002, "label")
summary(ukraine_wvs$X002)

# Survey weights

attr(ukraine_wvs$S017, "label")
summary(ukraine_wvs$S017)

# Extract all variable labels

variable_labels <- sapply(wvs, function(x) {
  label <- attr(x, "label")
  if (is.null(label)) "" else label
})

religion_variables <- data.frame(
  variable = names(wvs),
  label = sapply(wvs, function(x) {
    lab <- attr(x, "label")
    if (is.null(lab)) "" else lab
  })
)

religion_variables %>%
  filter(grepl(
    "religion|religious|denomination|affiliation|church",
    label,
    ignore.case = TRUE
  ))


"F025" %in% names(ukraine_wvs)

attr(ukraine_wvs$F025, "label")

attr(ukraine_wvs$F025, "labels")

table(
  ukraine_wvs$S020,
  ukraine_wvs$F025,
  useNA = "ifany"
)

file.info("data raw/ZA7503_v3-0-0.sav")$size / 1024^2

readBin(
  "data raw/ZA7503_v3-0-0.sav",
  what = "raw",
  n = 4
)

install.packages("foreign")

evs <- foreign::read.spss(
  "data raw/ZA7503_v3-0-0.sav",
  use.value.labels = FALSE,
  to.data.frame = TRUE
)

dim(evs)

packageVersion("haven")

dim(evs)

evs_required <- c(
  "S003", "S002VS", "S020",
  "X002", "X003", "X001",
  "F050", "F024", "F025",
  "F028", "S017"
)

data.frame(
  variable = evs_required,
  available = evs_required %in% names(evs)
)

evs_labels <- attr(evs, "variable.labels")

evs_variables <- data.frame(
  variable = names(evs_labels),
  label = unname(evs_labels)
)

evs_variables %>%
  filter(grepl(
    "country|wave|survey year|year survey|year of birth|weight|believe in.*God|denomination|attend religious services",
    label,
    ignore.case = TRUE
  ))

merge_syntax <- readLines(
  "data raw/EVS_WVS_Merge Syntax_Spss_June2024.sps",
  warn = FALSE
)

cat(merge_syntax, sep = "\n")

# Standardize EVS wave variable name

evs <- evs %>%
  rename(S002VS = s002vs)

# Filter EVS data for Ukraine

ukraine_evs <- evs %>%
  filter(S003 == 804)

# Check dimensions

dim(ukraine_evs)

# EVS survey years and waves

ukraine_evs %>%
  count(S020, S002VS)

# Believing
table(ukraine_evs$F050, useNA = "always")

# Belonging
table(ukraine_evs$F024, useNA = "always")

# Religious denomination
table(ukraine_evs$F025, useNA = "always")

# Religious practice
table(ukraine_evs$F028, useNA = "always")

# Survey weights
summary(ukraine_evs$S017)

table(ukraine_evs$S020,
      ukraine_evs$F050, useNA = "ifany")

table(ukraine_evs$S020,
      ukraine_evs$F024, useNA = "ifany")

table(ukraine_evs$S020,
      ukraine_evs$F025, useNA = "ifany")

table(ukraine_evs$S020,
      ukraine_evs$F028, useNA = "ifany")


# Select variables required for the research

common_variables <- c(
  "S003",
  "S002VS",
  "S020",
  "X002",
  "X003",
  "X001",
  "F050",
  "F024",
  "F025",
  "F028",
  "S017"
)

# Prepare WVS data

wvs_selected <- ukraine_wvs %>%
  select(all_of(common_variables)) %>%
  mutate(across(everything(), as.numeric)) %>%
  mutate(source = "WVS")

# Prepare EVS data

evs_selected <- ukraine_evs %>%
  select(all_of(common_variables)) %>%
  mutate(across(everything(), as.numeric)) %>%
  mutate(source = "EVS")

# Create integrated Ukrainian dataset

ukraine_combined <- bind_rows(
  wvs_selected,
  evs_selected
)

dim(ukraine_combined)

# Check survey coverage

ukraine_combined %>%
  count(S020, S002VS, source) %>%
  arrange(S020, source)

# Check weight quality by survey

ukraine_combined %>%
  group_by(S020, source) %>%
  summarise(
    n = n(),
    missing_weights = sum(is.na(S017)),
    invalid_weights = sum(S017 <= 0, na.rm = TRUE),
    mean_weight = mean(S017, na.rm = TRUE),
    min_weight = min(S017, na.rm = TRUE),
    max_weight = max(S017, na.rm = TRUE),
    .groups = "drop"
  )

# Save integrated Ukrainian dataset

dir.create("data processed", showWarnings = FALSE)

saveRDS(
  ukraine_combined,
  "data processed/ukraine_combined.rds"
)





