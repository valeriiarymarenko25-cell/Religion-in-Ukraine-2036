# 02 — Operationalization of religiosity

library(tidyverse)

ukraine_clean <- ukraine_wvs %>%
  mutate(
    year = as.numeric(S020),
    wave = as.numeric(S002VS),
    birth_year = as.numeric(X002),
    age = as.numeric(X003),
    weight = as.numeric(S017),
    
    # Believing: belief in God
    believing = case_when(
      F050 == 1 ~ 1,
      F050 == 0 ~ 0,
      TRUE ~ NA_real_
    ),
    
    # Belonging: religious affiliation
    belonging = case_when(
      F025 %in% 1:9 ~ 1,
      F025 == 0 ~ 0,
      TRUE ~ NA_real_
    ),
    
    # Practice: monthly religious attendance
    practice = case_when(
      F028 %in% 1:3 ~ 1,
      F028 %in% 4:8 ~ 0,
      TRUE ~ NA_real_
    ),
    
    # Clean birth year
    birth_year = if_else(
      birth_year > 0 & birth_year <= year,
      birth_year,
      NA_real_
    )
  )

# Verify recoded variables

table(ukraine_clean$believing, useNA = "always")

table(ukraine_clean$belonging, useNA = "always")

table(ukraine_clean$practice, useNA = "always")

# Missing data by survey year

missing_summary <- ukraine_clean %>%
  group_by(year) %>%
  summarise(
    sample_size = n(),
    
    believing_missing =
      100 * mean(is.na(believing)),
    
    belonging_missing =
      100 * mean(is.na(belonging)),
    
    practice_missing =
      100 * mean(is.na(practice)),
    
    .groups = "drop"
  )

print(missing_summary, width = Inf)

# Create birth cohorts

ukraine_clean <- ukraine_clean %>%
  mutate(
    cohort = cut(
      birth_year,
      breaks = c(
        -Inf, 1950, 1960, 1970,
        1980, 1990, 2000, 2010, Inf
      ),
      labels = c(
        "Before 1950",
        "1950-1959",
        "1960-1969",
        "1970-1979",
        "1980-1989",
        "1990-1999",
        "2000-2009",
        "2010 or later"
      ),
      right = FALSE
    )
  )

# Cohort distribution

table(ukraine_clean$cohort, useNA = "always")

# Cohort distribution by survey year

table(
  ukraine_clean$cohort,
  ukraine_clean$year
)

print(missing_summary, width = Inf)

table(ukraine_clean$cohort, ukraine_clean$year)


library(tidyverse)

ukraine_combined <- readRDS(
  "data processed/ukraine_combined.rds"
)

ukraine_clean <- ukraine_combined %>%
  mutate(
    year = as.numeric(S020),
    wave = as.numeric(S002VS),
    birth_year = as.numeric(X002),
    age = as.numeric(X003),
    weight = as.numeric(S017),
    
    believing = case_when(
      F050 == 1 ~ 1,
      F050 == 0 ~ 0,
      TRUE ~ NA_real_
    ),
    
    belonging = case_when(
      F025 %in% 1:9 ~ 1,
      F025 == 0 ~ 0,
      TRUE ~ NA_real_
    ),
    
    belonging_direct = case_when(
      F024 == 1 ~ 1,
      F024 == 0 ~ 0,
      TRUE ~ NA_real_
    ),
    
    practice = case_when(
      F028 %in% 1:3 ~ 1,
      F028 %in% 4:8 ~ 0,
      TRUE ~ NA_real_
    ),
    
    birth_year = if_else(
      birth_year > 0 & birth_year <= year,
      birth_year,
      NA_real_
    )
  )

ukraine_clean <- ukraine_clean %>%
  mutate(
    cohort = cut(
      birth_year,
      breaks = c(
        -Inf, 1950, 1960, 1970,
        1980, 1990, 2000, 2010, Inf
      ),
      labels = c(
        "Before 1950",
        "1950-1959",
        "1960-1969",
        "1970-1979",
        "1980-1989",
        "1990-1999",
        "2000-2009",
        "2010 or later"
      ),
      right = FALSE
    )
  )

missing_summary <- ukraine_clean %>%
  group_by(year, source) %>%
  summarise(
    n = n(),
    missing_believing = mean(is.na(believing)) * 100,
    missing_belonging = mean(is.na(belonging)) * 100,
    missing_belonging_direct = mean(is.na(belonging_direct)) * 100,
    missing_practice = mean(is.na(practice)) * 100,
    missing_cohort = mean(is.na(cohort)) * 100,
    .groups = "drop"
  )

print(missing_summary, width = Inf)


ukraine_clean %>%
  count(year, source, cohort) %>%
  pivot_wider(
    names_from = cohort,
    values_from = n,
    values_fill = 0
  ) %>%
  print(width = Inf)


saveRDS(
  ukraine_clean,
  "data processed/ukraine_clean.rds"
)

file.exists("data processed/ukraine_clean.rds")







