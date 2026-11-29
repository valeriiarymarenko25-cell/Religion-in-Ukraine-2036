library(tidyverse)

wave_results <- read_csv(
  "results/religiosity_by_wave.csv",
  show_col_types = FALSE
)

cohort_results <- read_csv(
  "results/religiosity_by_cohort.csv",
  show_col_types = FALSE
)

backcast_results <- read_csv(
  "results/backcast_predictions.csv",
  show_col_types = FALSE
)

model_performance <- read_csv(
  "results/backcast_model_performance.csv",
  show_col_types = FALSE
)


forecast_data <- wave_results %>%
  select(
    year,
    source,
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
  ) %>%
  filter(!is.na(percentage))

print(forecast_data, n = Inf)




believing_forecast <- forecast_data %>%
  filter(
    dimension == "Believing",
    year == 2020
  ) %>%
  summarise(
    dimension = "Believing",
    forecast_year = 2036,
    predicted = mean(percentage),
    model = "Naive"
  )

print(believing_forecast)

belonging_forecast <- forecast_data %>%
  filter(
    dimension == "Belonging",
    source == "EVS",
    year == 2020
  ) %>%
  transmute(
    dimension,
    forecast_year = 2036,
    predicted = percentage,
    model = "EVS-based naive"
  )

print(belonging_forecast)



practice_data <- forecast_data %>%
  filter(dimension == "Practice") %>%
  group_by(year) %>%
  summarise(
    percentage = mean(percentage),
    .groups = "drop"
  )

print(practice_data)



practice_model <- lm(
  percentage ~ year,
  data = practice_data
)

summary(practice_model)



practice_forecast <- tibble(
  dimension = "Practice",
  forecast_year = 2036,
  predicted = as.numeric(
    predict(
      practice_model,
      newdata = data.frame(year = 2036)
    )
  ),
  model = "Linear trend"
)

print(practice_forecast)


forecast_results <- bind_rows(
  believing_forecast,
  belonging_forecast,
  practice_forecast
) %>%
  mutate(
    predicted = pmin(100, pmax(0, predicted))
  )

print(forecast_results)



forecast_errors <- tibble(
  dimension = c(
    "Believing",
    "Belonging",
    "Practice"
  ),
  
  historical_error = c(
    mean(
      backcast_results$absolute_error[
        backcast_results$dimension == "Believing" &
          backcast_results$model == "Naive"
      ]
    ),
    
    mean(
      backcast_results$absolute_error[
        backcast_results$dimension == "Belonging" &
          backcast_results$model == "Naive" &
          backcast_results$source == "EVS"
      ]
    ),
    
    mean(
      backcast_results$absolute_error[
        backcast_results$dimension == "Practice" &
          backcast_results$model == "Linear trend"
      ]
    )
  )
)

print(forecast_errors)




forecast_results <- forecast_results %>%
  left_join(
    forecast_errors,
    by = "dimension"
  ) %>%
  mutate(
    uncertainty_margin = 2 * historical_error,
    
    lower_bound = pmax(
      0,
      predicted - uncertainty_margin
    ),
    
    upper_bound = pmin(
      100,
      predicted + uncertainty_margin
    )
  )

print(forecast_results, width = Inf)



cohort_2020 <- cohort_results %>%
  filter(year == 2020) %>%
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
  ) %>%
  filter(valid_n >= 50)

print(cohort_2020, n = Inf)



generation_plot <- ggplot(
  cohort_2020,
  aes(
    x = cohort,
    y = percentage,
    fill = source
  )
) +
  geom_col(position = "dodge") +
  facet_wrap(~ dimension, ncol = 1) +
  scale_y_continuous(limits = c(0, 100)) +
  labs(
    title = "Generational Differences in Religiosity",
    subtitle = "Ukraine, EVS and WVS 2020",
    x = "Birth cohort",
    y = "Weighted percentage",
    fill = "Survey source"
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )

print(generation_plot)


print(practice_data)

summary(practice_model)

print(forecast_errors)

print(forecast_results, width = Inf)




alternative_forecasts <- forecast_data %>%
  group_by(dimension) %>%
  group_modify(~ {
    
    naive <- .x %>%
      filter(year == max(year)) %>%
      summarise(value = mean(percentage)) %>%
      pull(value)
    
    annual_data <- .x %>%
      group_by(year) %>%
      summarise(
        percentage = mean(percentage),
        .groups = "drop"
      )
    
    linear_model <- lm(
      percentage ~ year,
      data = annual_data
    )
    
    adjusted_model <- lm(
      percentage ~ year + source,
      data = .x
    )
    
    tibble(
      model = c(
        "Naive",
        "Linear trend",
        "Source-adjusted trend"
      ),
      
      predicted = c(
        naive,
        predict(
          linear_model,
          newdata = data.frame(year = 2036)
        ),
        mean(
          predict(
            adjusted_model,
            newdata = data.frame(
              year = c(2036, 2036),
              source = c("EVS", "WVS")
            )
          )
        )
      )
    )
  }) %>%
  ungroup() %>%
  mutate(
    raw_prediction = predicted,
    predicted = pmin(100, pmax(0, predicted))
  )

print(alternative_forecasts, n = Inf)





uncertainty_sensitivity <- forecast_results %>%
  crossing(
    multiplier = c(1, 1.5, 2, 3)
  ) %>%
  mutate(
    margin = historical_error * multiplier,
    lower = pmax(0, predicted - margin),
    upper = pmin(100, predicted + margin)
  ) %>%
  select(
    dimension,
    predicted,
    multiplier,
    lower,
    upper
  )

print(uncertainty_sensitivity, n = Inf)




forecast_plot <- ggplot(
  forecast_results,
  aes(
    x = dimension,
    y = predicted,
    color = dimension
  )
) +
  geom_errorbar(
    aes(
      ymin = lower_bound,
      ymax = upper_bound
    ),
    width = 0.15,
    linewidth = 1
  ) +
  geom_point(size = 5) +
  geom_text(
    aes(
      label = paste0(round(predicted, 1), "%")
    ),
    nudge_x = 0.2,
    size = 4
  ) +
  scale_y_continuous(
    limits = c(0, 100)
  ) +
  labs(
    title = "Forecast of Religiosity in Ukraine, 2036",
    subtitle = "Point forecasts and exploratory uncertainty ranges",
    x = "Religiosity dimension",
    y = "Predicted percentage",
    caption = "Ranges are based on twice the historical absolute prediction error."
  ) +
  theme_minimal() +
  theme(
    legend.position = "none"
  )

print(forecast_plot)



future_trends_plot <- ggplot() +
  geom_line(
    data = forecast_data,
    aes(
      x = year,
      y = percentage,
      color = source,
      group = source
    ),
    linewidth = 0.8
  ) +
  geom_point(
    data = forecast_data,
    aes(
      x = year,
      y = percentage,
      color = source
    ),
    size = 2.5
  ) +
  geom_errorbar(
    data = forecast_results,
    aes(
      x = forecast_year,
      ymin = lower_bound,
      ymax = upper_bound
    ),
    width = 1,
    linewidth = 0.9
  ) +
  geom_point(
    data = forecast_results,
    aes(
      x = forecast_year,
      y = predicted
    ),
    size = 4,
    shape = 18
  ) +
  geom_vline(
    xintercept = 2020,
    linetype = "dashed",
    color = "grey50"
  ) +
  facet_wrap(
    ~ dimension,
    ncol = 1
  ) +
  scale_y_continuous(
    limits = c(0, 100)
  ) +
  scale_x_continuous(
    breaks = c(
      1996, 2006, 2011,
      2020, 2036
    )
  ) +
  labs(
    title = "Religion in Ukraine: Historical Trends and 2036 Forecast",
    subtitle = "EVS and WVS observations, 1996–2020",
    x = "Year",
    y = "Percentage",
    color = "Survey source",
    caption = "Black diamonds represent forecasts, not observed data."
  ) +
  theme_minimal()

print(future_trends_plot)

alternative_plot <- ggplot(
  alternative_forecasts,
  aes(
    x = dimension,
    y = predicted,
    fill = model
  )
) +
  geom_col(
    position = "dodge"
  ) +
  scale_y_continuous(
    limits = c(0, 100)
  ) +
  labs(
    title = "Alternative Forecasts of Religiosity in 2036",
    subtitle = "Sensitivity to forecasting model selection",
    x = "Religiosity dimension",
    y = "Predicted percentage",
    fill = "Model"
  ) +
  theme_minimal()

print(alternative_plot)



write_csv(
  forecast_results,
  "results/forecast_2036.csv"
)

write_csv(
  alternative_forecasts,
  "results/alternative_forecasts_2036.csv"
)

write_csv(
  uncertainty_sensitivity,
  "results/uncertainty_sensitivity.csv"
)

write_csv(
  cohort_2020,
  "results/generational_differences_2020.csv"
)


ggsave(
  "results/forecast_2036.png",
  plot = forecast_plot,
  width = 9,
  height = 6,
  dpi = 300
)

ggsave(
  "results/historical_and_future_trends.png",
  plot = future_trends_plot,
  width = 10,
  height = 10,
  dpi = 300
)

ggsave(
  "results/alternative_forecasts_2036.png",
  plot = alternative_plot,
  width = 10,
  height = 6,
  dpi = 300
)

ggsave(
  "results/generational_differences_2020.png",
  plot = generation_plot,
  width = 12,
  height = 10,
  dpi = 300
)



list.files("results")

print(forecast_results, width = Inf)

print(alternative_forecasts, n = Inf)









