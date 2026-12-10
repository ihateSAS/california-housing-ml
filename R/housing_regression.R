# California housing value prediction
# Run from the repository root: Rscript R/housing_regression.R
# Historical preprocessing order retained for comparison with recorded results.

dir.create("results/generated", recursive=TRUE, showWarnings=FALSE)
library(e1071)
library(randomForest)

# Load housing data
housing <- read.csv("data/housing.csv")
dim(housing)
housing$ocean_proximity <- as.factor(housing$ocean_proximity)
class(housing$ocean_proximity)
levels(housing$ocean_proximity)

# Exploratory data analysis
head(housing)
tail(housing)
summary(housing)
numeric_vars <- names(housing)[sapply(housing, is.numeric)]
cor_matrix <- cor(housing[, numeric_vars], use="complete.obs")
round(cor_matrix, 2)
sort(round(cor_matrix[, "median_house_value"], 2), decreasing=TRUE)

png("results/generated/histograms.png", width=1300, height=1152)
par(mfrow=c(3,3))
for (v in numeric_vars) {
  hist(housing[[v]], main=v, xlab=v, col="cornflowerblue")
}
dev.off()

png("results/generated/boxplots.png", width=1300, height=1152)
par(mfrow=c(3,3))
for (v in numeric_vars) {
  boxplot(housing[[v]], main=v, col="lightgreen")
}
dev.off()

png("results/generated/ocean_proximity.png", width=1500, height=750)
par(mfrow=c(1,3))
par(mar=c(8,5.5,3,1), mgp=c(4,1,0))
boxplot(housing_median_age ~ ocean_proximity, data=housing,
        main="Housing Median Age", las=2, xlab="")
boxplot(median_income ~ ocean_proximity, data=housing,
        main="Median Income", las=2, xlab="")
boxplot(median_house_value ~ ocean_proximity, data=housing,
        main="Median House Value", las=2, xlab="")
par(mfrow=c(1,1), mar=c(5,4,4,2)+0.1, mgp=c(3,1,0))
dev.off()

# Feature engineering and preprocessing
housing$total_bedrooms <- impute(housing[, "total_bedrooms", drop=FALSE],
                                 what="median")[, 1]
sum(is.na(housing$total_bedrooms))
cat_housing <- data.frame(row.names=1:nrow(housing))
for (cat in as.character(unique(housing$ocean_proximity))) {
  cat_housing[[cat]] <- as.integer(housing$ocean_proximity == cat)
}
head(cat_housing)
colSums(cat_housing)
housing$ocean_proximity <- NULL
housing$mean_bedrooms <- housing$total_bedrooms / housing$households
housing$mean_rooms <- housing$total_rooms / housing$households
housing$total_bedrooms <- NULL
housing$total_rooms <- NULL
drops <- c("median_house_value")
housing_num <- housing[, !(names(housing) %in% drops)]
scaled_housing_num <- as.data.frame(scale(housing_num))
head(scaled_housing_num)
cleaned_housing <- cbind(cat_housing, scaled_housing_num,
                         median_house_value=housing$median_house_value)
names(cleaned_housing)
dim(cleaned_housing)

# Train/test split
set.seed(314)
n <- nrow(cleaned_housing)
ntrain <- round(n*0.7)
tindex <- sample(n, ntrain)
train <- cleaned_housing[tindex,]
test <- cleaned_housing[-tindex,]
nrow(train)
nrow(test)

# Random forest regression
train_x <- train[, names(train) != "median_house_value"]
train_y <- train[, "median_house_value"]
class(train_x)
class(train_y)
rf <- randomForest(x=train_x, y=train_y, ntree=500, importance=TRUE)
rf
names(rf)

# Model evaluation
rmse <- function(y_hat, y) {
  return(sqrt(mean((y_hat-y)^2)))
}
rmse_train <- sqrt(rf$mse[length(rf$mse)])
rmse_train
test_x <- test[, names(test) != "median_house_value"]
test_y <- test[, "median_house_value"]
y_pred <- predict(rf, test_x)
rmse_test <- rmse(y_pred, test_y)
rmse_test
c(oob=rmse_train, test=rmse_test)
rmse_test / rmse_train

png("results/generated/variable_importance.png", width=1300, height=1152)
varImpPlot(rf, main="Random Forest Variable Importance")
dev.off()
importance(rf)
write.csv(data.frame(metric=c("oob_rmse", "test_rmse", "oob_variance_explained_pct"),
                     value=c(rmse_train, rmse_test, 100 * tail(rf$rsq, 1))),
          "results/generated/metrics.csv", row.names=FALSE)
write.csv(importance(rf), "results/generated/variable_importance.csv")
