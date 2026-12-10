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

These are historical outputs from the supplied analysis. A GitHub Actions rerun on December 10, 2026 reproduced the model closely: test RMSE $48,460.42, out-of-bag RMSE $49,815.66, and 81.57% out-of-bag variance explained. Median income ranks highest by permutation importance and increase in node purity. Housing age and coordinates also rank highly by permutation importance. Importance is predictive, not causal.

## Visualizations

The analysis produces four PNG figures: numeric histograms, numeric boxplots, boxplots grouped by ocean proximity, and random forest variable importance. The [Reproduce figures workflow](https://github.com/ihateSAS/california-housing-ml/actions/workflows/reproduce.yml) regenerates these from the R analysis and commits them to the `figures/` directory on a successful run. Recorded metrics remain separate from newly generated results.

The raw housing variables show right-skewed count and income distributions. Inland block groups generally have lower median house values than coastal categories. Median income has the strongest observed association with housing value (Pearson r approximately 0.69). The island category has only five observations and should not be interpreted as representative.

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

The script reads `data/housing.csv` and writes fresh figures and metrics to `results/generated/`. Package and R versions of the original run were not recorded; results may vary across versions. The repackaged script completed successfully on a GitHub Actions Linux runner.

## Data and limitations

The dataset contains 20,640 block-group observations and 10 original fields, including ocean proximity. There are 207 missing bedroom counts. Housing values are capped at $500,001. This is historical census data, not current market pricing.

The original pipeline estimates the imputation median and scaling parameters before splitting the data. This introduces preprocessing leakage; for a stricter evaluation, fit those transformations on training observations only. A random geographic split also does not establish generalization to unseen regions. The island category has only five observations. The similar out-of-bag and test errors do not by themselves rule out overfitting.

## Dataset attribution

The underlying data trace to the 1990 California census and R. Kelley Pace and Ronald Barry, “Sparse Spatial Autoregressions,” *Statistics & Probability Letters*, 33(3), 291–297 (1997). The supplied CSV exactly matches the Git blob of the [housing dataset distributed with Hands-On Machine Learning](https://github.com/ageron/handson-ml2/blob/master/datasets/housing/housing.csv). The upstream repository declares Apache-2.0; a copy of its license is preserved in [data/UPSTREAM-LICENSE.txt](data/UPSTREAM-LICENSE.txt). The dataset-specific documentation does not explicitly grant a separate redistribution license for the underlying source data. No new license is asserted for third-party data; confirm applicable terms before public release. The original code is not being assigned an open-source license without the author's choice.
