library(tidyverse)

ukraine_clean <- readRDS(
  "data processed/ukraine_clean.rds"
)

dir.create("results", showWarnings = FALSE)

weighted_pct <- function(x, w) {
  
  valid <- !is.na(x) &
    !is.na(w) &
    is.finite(w) &
    w > 0
  
  if (!any(valid)) {
    return(NA_real_)
  }
  
  100 * weighted.mean(x[valid], w[valid])
}


wave_results <- ukraine_clean %>%
  group_by(year, wave, source) %>%
  summarise(
    sample_size = n(),
    
    n_believing = sum(!is.na(believing)),
    n_belonging = sum(!is.na(belonging)),
    n_practice = sum(!is.na(practice)),
    
    believing_pct = weighted_pct(believing, weight),
    belonging_pct = weighted_pct(belonging, weight),
    practice_pct = weighted_pct(practice, weight),
    
    belonging_direct_pct = weighted_pct(
      belonging_direct, weight
    ),
    
    .groups = "drop"
  ) %>%
  arrange(year, source)

print(wave_results, width = Inf)


cohort_results <- ukraine_clean %>%
  filter(!is.na(cohort)) %>%
  group_by(year, wave, source, cohort) %>%
  summarise(
    sample_size = n(),
    
    n_believing = sum(!is.na(believing)),
    n_belonging = sum(!is.na(belonging)),
    n_practice = sum(!is.na(practice)),
    
    believing_pct = weighted_pct(believing, weight),
    belonging_pct = weighted_pct(belonging, weight),
    practice_pct = weighted_pct(practice, weight),
    
    .groups = "drop"
  ) %>%
  arrange(year, source, cohort)

print(cohort_results, n = Inf, width = Inf)


belonging_comparison <- wave_results %>%
  select(
    year,
    source,
    belonging_pct,
    belonging_direct_pct
  ) %>%
  mutate(
    difference = belonging_pct - belonging_direct_pct
  )

print(belonging_comparison)


comparison_2020 <- wave_results %>%
  filter(year == 2020) %>%
  select(
    source,
    believing_pct,
    belonging_pct,
    practice_pct
  )

print(comparison_2020)


wave_long <- wave_results %>%
  select(
    year, wave, source,
    believing_pct,
    belonging_pct,
    practice_pct
  ) %>%
  pivot_longer(
    cols = ends_with("_pct"),
    names_to = "dimension",
    values_to = "percentage"
  ) %>%
  mutate(
    dimension = recode(
      dimension,
      believing_pct = "Believing",
      belonging_pct = "Belonging",
      practice_pct = "Practice"
    )
  )


historical_plot <- ggplot(
  wave_long,
  aes(
    x = year,
    y = percentage,
    color = source,
    group = source
  )
) +
  geom_line(linewidth = 1, na.rm = TRUE) +
  geom_point(size = 3, na.rm = TRUE) +
  facet_wrap(~ dimension, ncol = 1) +
  scale_y_continuous(limits = c(0, 100)) +
  scale_x_continuous(
    breaks = c(1996, 1999, 2006, 2008, 2011, 2020)
  ) +
  labs(
    title = "Historical Trends in Religiosity in Ukraine",
    subtitle = "EVS and WVS, 1996–2020",
    x = "Survey year",
    y = "Weighted percentage",
    color = "Survey source"
  ) +
  theme_minimal()

print(historical_plot)


cohort_long <- cohort_results %>%
  pivot_longer(
    cols = c(
      believing_pct,
      belonging_pct,
      practice_pct
    ),
    names_to = "dimension",
    values_to = "percentage"
  ) %>%
  mutate(
    valid_n = case_when(
      dimension == "believing_pct" ~ n_believing,
      dimension == "belonging_pct" ~ n_belonging,
      dimension == "practice_pct" ~ n_practice
    ),
    
    dimension = recode(
      dimension,
      believing_pct = "Believing",
      belonging_pct = "Belonging",
      practice_pct = "Practice"
    )
  )



cohort_plot <- cohort_long %>%
  filter(valid_n >= 50) %>%
  ggplot(
    aes(
      x = year,
      y = percentage,
      color = cohort,
      group = cohort
    )
  ) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2) +
  facet_grid(dimension ~ source) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Religiosity by Birth Cohort in Ukraine",
    subtitle = "Only estimates with at least 50 valid responses",
    x = "Survey year",
    y = "Weighted percentage",
    color = "Birth cohort"
  ) +
  theme_minimal()

print(cohort_plot)

write_csv(
  wave_results,
  "results/religiosity_by_wave.csv"
)

write_csv(
  cohort_results,
  "results/religiosity_by_cohort.csv"
)

write_csv(
  belonging_comparison,
  "results/belonging_comparison.csv"
)

write_csv(
  comparison_2020,
  "results/survey_comparison_2020.csv"
)

ggsave(
  "results/historical_trends.png",
  plot = historical_plot,
  width = 10,
  height = 10,
  dpi = 300
)

ggsave(
  "results/cohort_trends.png",
  plot = cohort_plot,
  width = 14,
  height = 10,
  dpi = 300
)


list.files("results")



