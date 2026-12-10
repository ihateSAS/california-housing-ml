# California Housing ML

A random forest regression analysis of California census block-group housing values using R. The goal is to estimate median house value from geographic, demographic, and housing characteristics and examine which predictors contribute most to the model.

## Results

| Metric | Recorded result |
|---|---:|
| Observations | 20,640 |
| Training / test observations | 14,448 / 6,192 |
| Trees | 500 |
| Out-of-bag RMSE | $49,827.70 |
| Test RMSE | $48,438.45 |
| Out-of-bag variance explained | 81.56% |

These are historical outputs from the supplied analysis, not a newly executed run. Median income ranks highest by permutation importance and increase in node purity. Housing age and coordinates also rank highly by permutation importance. Importance is predictive, not causal.

## Workflow

- Inspect distributions, missing values, correlations and location groups.
- Impute missing bedroom counts with the median; one-hot encode ocean proximity.
- Derive rooms and bedrooms per household, then standardize continuous predictors.
- Randomly split observations 70/30 (seed 314).
- Fit a 500-tree random forest and assess out-of-bag and held-out errors.

## Reproduce

From the repository root, install dependencies in R:

```r
install.packages(c("e1071", "randomForest"))
```

Then run:

```sh
Rscript R/housing_regression.R
```

The script reads `data/housing.csv` and writes fresh figures and metrics to `results/generated/`. Package and R versions of the original run were not recorded; results may vary across versions. The repackaged R script has not been executed in the preparation environment.

## Data and limitations

The dataset contains 20,640 block-group observations and 10 original fields, including ocean proximity. There are 207 missing bedroom counts. Housing values are capped at $500,001. This is historical census data, not current market pricing.

The original pipeline estimates the imputation median and scaling parameters before splitting the data. This introduces preprocessing leakage; for a stricter evaluation, fit those transformations on training observations only. A random geographic split also does not establish generalization to unseen regions. The island category has only five observations. The similar out-of-bag and test errors do not by themselves rule out overfitting.

## Dataset attribution

The underlying data trace to the 1990 California census and R. Kelley Pace and Ronald Barry, “Sparse Spatial Autoregressions,” *Statistics & Probability Letters*, 33(3), 291–297 (1997). The supplied CSV exactly matches the Git blob of the [housing dataset distributed with Hands-On Machine Learning](https://github.com/ageron/handson-ml2/blob/master/datasets/housing/housing.csv). Confirm the CSV's redistribution terms before publishing it publicly. No license is asserted for third-party data.
