library(tidyverse)

wave_results <- read_csv(
  "results/religiosity_by_wave.csv",
  show_col_types = FALSE
)

wave_results


backcast_data <- wave_results %>%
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

print(backcast_data, n = Inf)



training_data <- backcast_data %>%
  filter(year < 2020)

testing_data <- backcast_data %>%
  filter(year == 2020)

print(training_data, n = Inf)

print(testing_data, n = Inf)



training_data %>%
  count(dimension, source)


naive_predictions <- training_data %>%
  group_by(dimension, source) %>%
  slice_max(
    order_by = year,
    n = 1,
    with_ties = FALSE
  ) %>%
  ungroup() %>%
  transmute(
    dimension,
    source,
    predicted = percentage,
    model = "Naive"
  )

print(naive_predictions)


linear_predictions <- training_data %>%
  group_by(dimension) %>%
  group_modify(~ {
    
    model <- lm(
      percentage ~ year,
      data = .x
    )
    
    tibble(
      source = c("EVS", "WVS"),
      predicted = rep(
        as.numeric(
          predict(
            model,
            newdata = data.frame(year = 2020)
          )
        ),
        2
      )
    )
  }) %>%
  ungroup() %>%
  mutate(model = "Linear trend")

print(linear_predictions)


adjusted_predictions <- training_data %>%
  group_by(dimension) %>%
  group_modify(~ {
    
    model <- lm(
      percentage ~ year + source,
      data = .x
    )
    
    new_data <- tibble(
      year = c(2020, 2020),
      source = c("EVS", "WVS")
    )
    
    tibble(
      source = new_data$source,
      predicted = as.numeric(
        predict(model, newdata = new_data)
      )
    )
  }) %>%
  ungroup() %>%
  mutate(model = "Source-adjusted trend")

print(adjusted_predictions)


backcast_results <- bind_rows(
  naive_predictions,
  linear_predictions,
  adjusted_predictions
) %>%
  mutate(
    raw_prediction = predicted,
    predicted = pmin(100, pmax(0, predicted))
  ) %>%
  left_join(
    testing_data %>%
      select(
        dimension,
        source,
        actual = percentage
      ),
    by = c("dimension", "source")
  ) %>%
  mutate(
    error = predicted - actual,
    absolute_error = abs(error),
    squared_error = error^2
  ) %>%
  arrange(dimension, model, source)

print(backcast_results, n = Inf, width = Inf)




model_performance <- backcast_results %>%
  group_by(dimension, model) %>%
  summarise(
    MAE = mean(absolute_error),
    RMSE = sqrt(mean(squared_error)),
    .groups = "drop"
  ) %>%
  arrange(dimension, MAE)

print(model_performance, n = Inf)



overall_performance <- backcast_results %>%
  group_by(model) %>%
  summarise(
    MAE = mean(absolute_error),
    RMSE = sqrt(mean(squared_error)),
    .groups = "drop"
  ) %>%
  arrange(MAE)

print(overall_performance)


print(backcast_results, n = Inf, width = Inf)

print(model_performance, n = Inf)

print(overall_performance)


best_models <- model_performance %>%
  group_by(dimension) %>%
  slice_min(
    order_by = MAE,
    n = 1,
    with_ties = FALSE
  ) %>%
  ungroup()

print(best_models)




backcast_plot <- ggplot(
  backcast_results,
  aes(
    x = model,
    y = predicted,
    fill = model
  )
) +
  geom_col(width = 0.65) +
  geom_point(
    aes(y = actual),
    color = "black",
    size = 3
  ) +
  facet_grid(dimension ~ source) +
  scale_y_continuous(
    limits = c(0, 100)
  ) +
  labs(
    title = "Back-casting Religiosity in Ukraine",
    subtitle = "Predicted versus actual survey estimates in 2020",
    x = "Forecasting model",
    y = "Percentage",
    caption = "Black points represent actual observed values."
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 35,
      hjust = 1
    ),
    legend.position = "none"
  )

print(backcast_plot)




performance_plot <- ggplot(
  model_performance,
  aes(
    x = dimension,
    y = MAE,
    fill = model
  )
) +
  geom_col(position = "dodge") +
  labs(
    title = "Forecasting Model Performance",
    subtitle = "Evaluation using held-out 2020 survey data",
    x = "Religiosity dimension",
    y = "Mean absolute error (percentage points)",
    fill = "Model"
  ) +
  theme_minimal()

print(performance_plot)



write_csv(
  backcast_results,
  "results/backcast_predictions.csv"
)

write_csv(
  model_performance,
  "results/backcast_model_performance.csv"
)

write_csv(
  overall_performance,
  "results/backcast_overall_performance.csv"
)

write_csv(
  best_models,
  "results/backcast_best_models.csv"
)


ggsave(
  "results/backcast_predictions.png",
  plot = backcast_plot,
  width = 12,
  height = 10,
  dpi = 300
)

ggsave(
  "results/backcast_model_performance.png",
  plot = performance_plot,
  width = 10,
  height = 6,
  dpi = 300
)


list.files(
  "results",
  pattern = "backcast"
)




