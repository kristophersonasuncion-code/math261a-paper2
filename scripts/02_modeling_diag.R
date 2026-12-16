library(tidyverse)
library(car)
library(MASS) # for rlm() if checking robust regression

df <- readRDS("data/cleaned/ca_hs_ag_2526.rds")

model_complete <- lm(AG_Rate ~ Susp_Rate + EL_Pct + Total_Enr, data = df)
model_reduced  <- lm(AG_Rate ~ EL_Pct + Total_Enr, data = df)

summary(model_complete)
summary(model_reduced)
confint(model_complete)
confint(model_reduced)
confint(model_complete, level = 1 - 0.05/4)
vcov(model_complete)



anova(model_reduced, model_complete) # Nested ANOVA Partial F-test
car::vif(model_complete)             # Variance Inflation Factors

# ---------------------------------------------------------
# 2. RESIDUAL, LEVERAGE & COOK'S DISTANCE DIAGNOSTICS
# ---------------------------------------------------------
df_diag <- df %>%
  mutate(
    fitted   = fitted(model_complete),
    resid    = resid(model_complete),
    rstd     = rstandard(model_complete),    # Standardized residuals
    leverage = hatvalues(model_complete),    # Leverage (h_ii)
    cooks_d  = cooks.distance(model_complete) # Cook's distance (D_i)
  )

cat("\n--- TOP 5 SCHOOLS BY COOK'S DISTANCE ---\n")
df_diag %>%
  arrange(desc(cooks_d)) %>%
  dplyr::select(SchoolName, AG_Rate, Susp_Rate, EL_Pct, Total_Enr,
                leverage, rstd, cooks_d) %>%
  head(5) %>%
  print()

# Sensitivity Check: refit excluding top 5 schools by Cook's distance
top_influential <- order(df_diag$cooks_d, decreasing = TRUE)[1:5]
model_no_infl <- lm(AG_Rate ~ Susp_Rate + EL_Pct + Total_Enr,
                    data = df[-top_influential, ])
summary(model_no_infl)

# ---------------------------------------------------------
# 3. DIAGNOSTIC FIGURE FOR PAPER
# ---------------------------------------------------------
dir.create("figures", showWarnings = FALSE)

# Figure 1: 4-Panel OLS Residual & Influence Diagnostics
png("figures/fig_diagnostics.png", width = 2400, height = 2000, res = 300)
par(mfrow = c(2, 2))
plot(model_complete)
dev.off()

cat("\nSaved figures/fig_diagnostics.png.\n")
