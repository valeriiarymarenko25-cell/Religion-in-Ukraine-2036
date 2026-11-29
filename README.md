# Religion in Europe, 2036: Ukraine

## 1. Project Overview

This project examines historical changes in religiosity in Ukraine and develops forecasts for 2036 using data from the European Values Study (EVS) and the World Values Survey (WVS).

The research focuses on three dimensions of religiosity: believing, belonging and practice. It also examines differences between birth cohorts and evaluates the predictive performance of alternative forecasting models.

## 2. Research Questions

- How have believing, belonging and religious practice changed in Ukraine between 1996 and 2020?
- How does religiosity differ across birth cohorts?
- Which forecasting models provide the most accurate historical predictions?
- What levels of religiosity can be expected in Ukraine in 2036?

## 3. Data Sources

The analysis uses:

- World Values Survey Time Series, 1981–2022, version 4.1.
- European Values Study Trend File, ZA7503, version 3.0.0.

The combined Ukrainian dataset contains 10,914 observations from seven survey samples collected across six distinct years: 1996, 1999, 2006, 2008, 2011 and 2020.

Official data sources:

- WVS: https://www.worldvaluessurvey.org/WVSEVStrend.jsp
- EVS: https://doi.org/10.4232/1.14021

## 4. Operationalization

| Dimension | Variable | Definition |
|---|---|---|
| Believing | F050 | Belief in God |
| Belonging | F025 | Identification with a religious denomination |
| Practice | F028 | Attendance at religious services at least once a month |
| Birth cohort | X002 | Respondent's year of birth |
| Survey year | S020 | Year of data collection |
| Survey weight | S017 | Weight used to calculate survey estimates |

Respondents were grouped into birth cohorts using ten-year intervals, with a separate category for respondents born before 1950.

Missing and invalid responses were excluded from the corresponding indicator calculations. Weighted percentages were calculated using the available survey weights.

## 5. Methodology

The analysis was conducted in R and consisted of five stages:

1. Data preparation and integration.
2. Operationalization of religiosity indicators.
3. Descriptive analysis by survey year and birth cohort.
4. Back-casting and model evaluation.
5. Forecasting religiosity in 2036.

Three forecasting models were evaluated:

- Naive model.
- Linear trend model.
- Source-adjusted linear trend model.

The 2020 survey observations were withheld during back-casting. Predictions based on earlier observations were compared with actual 2020 estimates using mean absolute error (MAE) and root mean squared error (RMSE).

## 6. Back-casting Results

| Model | MAE | RMSE |
|---|---:|---:|
| Naive | 7.96 | 9.06 |
| Linear trend | 12.00 | 15.90 |
| Source-adjusted trend | 10.70 | 13.90 |

All errors are expressed in percentage points.

The naive model demonstrated the strongest overall predictive performance. However, trend-based models performed better for religious practice.

## 7. Forecast for 2036

| Dimension | Point forecast | Exploratory range | Selected model |
|---|---:|---:|---|
| Believing | 84.0% | 73.7–94.2% | Naive |
| Belonging | 62.0% | 35.5–88.4% | EVS-based naive |
| Practice | 38.9% | 29.9–48.0% | Linear trend |

The findings suggest relative stability in religious belief and belonging, alongside a potential increase in religious practice.

The exploratory uncertainty ranges were constructed using twice the historical absolute prediction error associated with the selected forecasting approaches. These ranges are not formal statistical prediction intervals.

## 8. Visualizations

### Historical trends

![Historical trends](results/historical_trends.png)

### Religiosity by birth cohort

![Cohort trends](results/cohort_trends.png)

### Back-casting performance

![Back-casting performance](results/backcast_model_performance.png)

### Forecast for 2036

![Forecast for 2036](results/forecast_2036.png)

### Generational differences

![Generational differences](results/generational_differences_2020.png)

## 9. Limitations

Several limitations should be considered when interpreting the findings:

- The number of historical survey years is limited.
- EVS and WVS estimates of religious belonging differ substantially.
- The available data do not capture the consequences of Russia's full-scale invasion of Ukraine in 2022.
- The uncertainty ranges are exploratory rather than statistically calibrated prediction intervals.
- Age, period and cohort effects cannot be fully separated.
- Model evaluation is based on only one held-out survey year.
- The forecasts do not directly incorporate future demographic changes, migration or generational replacement.

Therefore, the forecasts should be interpreted as conditional projections rather than definitive predictions.

## 10. Reproducibility

The analysis was conducted in RStudio using R.

Required R packages include:

- tidyverse
- haven
- foreign
- readxl
- janitor
- survey
- broom

Download the original EVS and WVS datasets from their official sources and place them in the `data raw` directory using the filenames specified in the data preparation script.

Run the following command from the main project directory:

`source("scripts/00_run_all.R")`

The scripts will generate the processed data, statistical tables and visualizations.

## 11. Additional Documents

- [Scenario: Religion in Ukraine in 2036](SCENARIO.md)
- [Original personal forecast](MY_FORECAST.md)
- [AI assistance log](AI_log.md)

## 12. Conclusion

The results do not provide clear evidence of a general decline in religiosity in Ukraine by 2036. Instead, the selected models suggest relative stability in religious belief and belonging and a potential increase in religious participation.

Nevertheless, future religious developments will depend on demographic, cultural, political and social changes that cannot be fully captured by historical survey data.