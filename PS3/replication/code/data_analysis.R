# Data Analysis
# Goal: replication of table 2 and figure 3, Extension
rm(list = ls())
library(tidyverse) #collection of packages designed for data science
library(dplyr)
library(readxl)
library(fixest)
library(ggplot2)
library(modelsummary)
library(pandoc)


# ============================================================
# 1. LOAD DATA
# ============================================================

df_Experts <- read.csv("data/clean_data/df_Experts_raw.csv")
df_Institutions <- read.csv("data/clean_data/df_Institutions_raw.csv")

df_Institutions <- df_Institutions %>%
  rename(
    y_likert = Response.Num,
    expert_likert = Response.Expert.Num,
    female_expert = FemaleExpert)


# ============================================================
# 2. CORRECT CLEANING
# Applies to Table 2 AND Figure 3
# ============================================================

df_Institutions <- df_Institutions %>%
  mutate(
    
    # Q6: Samuelson -> Finkelstein (authors' assignment)
    female_expert = ifelse(
      Question == "Q6" & Expert == "Samuelson",
      1, female_expert),
    
    expert_likert = ifelse(
      Question == "Q6" & Expert == "Samuelson",
      -1, expert_likert),
    
    # Calculate match and distance
    match = as.integer(y_likert == expert_likert),
    distance = abs(y_likert - expert_likert))


# ============================================================
# 3. TABLE 2 – MATCH AND DISTANCE
# ============================================================

# column 1 (match)
modell1 <- feols(
  match ~ female_expert | ID + Question,
  data = df_Institutions,
  cluster = ~ID)

summary(modell1)

# column 2 (distance)

modell_distance <- feols(
  distance ~ female_expert | ID + Question,
  data = df_Institutions,
  cluster = ~ID)

summary(modell_distance)

# Create table 2
# Column 1: Match
modell1 <- feols(
  match ~ female_expert | ID + Question,
  data = df_Institutions,
  cluster = ~ID)

summary(modell1)

# Column 2: Distance
modell_distance <- feols(
  distance ~ female_expert | ID + Question,
  data = df_Institutions,
  cluster = ~ID)

summary(modell_distance)

# Create Table 2
tab_table2 <- modelsummary(
  list(
    "Match" = modell1,
    "Distance" = modell_distance),
  coef_map = c("female_expert" = "Female expert"),
  estimate = "{estimate}{stars}",
  statistic = "({std.error})",
  fmt = 3,
  stars = c("*" = 0.10, "**" = 0.05, "***" = 0.01),
  gof_map = "nobs",
  add_rows = data.frame(
    term = c("Respondent fixed effects", "Question fixed effects"),
    Match = c("Yes", "Yes"),
    Distance = c("Yes", "Yes")),
  title = "Table 1: Replication of Columns 1 and 3 of Table 2",
  notes = "Standard errors clustered at the respondent level.",
  output = "html")

print(tab_table2)

modelsummary::modelsummary(
  list("Match" = modell1, "Distance" = modell_distance),
  title = "Table 1: Replication of Columns 1 and 3 of Table 2",
  output = "output/Table1_Replication.html")

# ============================================================
# 4. FIGURE 3 – CREATE GROUP VARIABLES
# ============================================================

# Create group variables
df_fig3 <- df_Institutions %>%
  mutate(
    match = as.integer(y_likert == expert_likert),
    
    male = case_when(
      Gender == "Male" ~ 1,
      Gender == "Female" ~ 0,
      TRUE ~ NA_real_),
    
    old = as.integer(Age == "65+ years old"),
    
    degree = case_when(
      Education %in% c(
        "Associates or technical degree",
        "Bachelor’s degree",
        "Graduate or professional degree (MA, MS, MBA, PhD, JD, MD, DDS etc.)") ~ 1,
      is.na(Education) | Education == "Prefer not to say" ~ NA_real_,
      TRUE ~ 0),
    
    white = case_when(
      Ethnicity == "White or Caucasian" ~ 1,
      is.na(Ethnicity) | Ethnicity == "Prefer not to say" ~ NA_real_,
      TRUE ~ 0),
    
    republican = case_when(
      Politics == "Republican" ~ 1,
      is.na(Politics) | Politics == "Prefer not to say" ~ NA_real_,
      TRUE ~ 0),
    
    econ = as.integer(!is.na(Econknowl) & Econknowl >= 6))


# Function for group regressions
regression <- function(variable, labels) {
  
  d <- df_fig3 %>%
    mutate(interaction = female_expert * .data[[variable]])
  
  m <- feols(
    match ~ female_expert + interaction | ID + Question,
    data = d,
    cluster = ~ID)
  
  b <- coef(m)
  V <- vcov(m)
  
  effect <- c(
    b["female_expert"],
    b["female_expert"] + b["interaction"])
  
  standard_error <- c(
    sqrt(V["female_expert", "female_expert"]),
    sqrt(
      V["female_expert", "female_expert"] +
        V["interaction", "interaction"] +
        2 * V["female_expert", "interaction"]))
  
  p <- 2 * pnorm(
    -abs(b["interaction"] /
           sqrt(V["interaction", "interaction"])))
  
  data.frame(
    Group = labels,
    Effect = as.numeric(effect),
    Lower = as.numeric(effect - 1.96 * standard_error),
    Upper = as.numeric(effect + 1.96 * standard_error),
    p = c(p, NA_real_))
}


# Calculate coefficients
results <- bind_rows(
  regression("male", c("Female", "Male")),
  regression("old", c("<65", "65+")),
  regression("degree", c("No", "Yes")),
  regression("white", c("No", "Yes")),
  regression("republican", c("No", "Yes")),
  regression("econ", c("Low", "High")))

# Add main coefficient from Table 1
overall <- data.frame(
  Group = "All",
  Effect = unname(coef(modell1)[1]),
  Lower = unname(coef(modell1)[1] - 1.96 * se(modell1)[1]),
  Upper = unname(coef(modell1)[1] + 1.96 * se(modell1)[1]),
  p = NA_real_)

results <- bind_rows(overall, results)

print(results)


# Positions and labels
results$Position <- c(
  7, 6.2, 5.8, 5.2, 4.8, 4.2, 3.8,
  3.2, 2.8, 2.2, 1.8, 1.2, 0.8)

results$p_label <- ifelse(
  is.na(results$p),
  "",
  paste0("p = ", sprintf("%.2f", results$p)))

labels <- c(
  "All",
  "Gender             Female", "Male",
  "Age                    <65", "65+",
  "Degree               No", "Yes",
  "White                   No", "Yes",
  "Republican          No", "Yes",
  "Econ knowledge   Low", "High")


# Create Figure 1
figure3 <- ggplot(results, aes(x = Effect, y = Position)) +
  
  geom_vline(
    xintercept = 0,
    linetype = "dashed",
    color = "grey65") +
  
  geom_segment(
    aes(x = Lower, xend = Upper, yend = Position),
    linewidth = 0.5) +
  
  geom_point(size = 2.3) +
  
  geom_text(
    aes(label = sprintf("%.3f", Effect)),
    nudge_y = 0.3,
    size = 3) +
  
  geom_text(
    aes(x = 0.047, label = p_label),
    hjust = 0,
    size = 3,
    color = "grey35") +
  
  scale_y_continuous(
    breaks = results$Position,
    labels = labels) +
  
  scale_x_continuous(
    breaks = c(-0.05, -0.025, 0, 0.025),
    labels = c("-0.050", "-0.025", "0.000", "0.025")) +
  
  coord_cartesian(
    xlim = c(-0.06, 0.075),
    ylim = c(0.5, 7.4)) +
  
  labs(
    title = "Figure 1: Replication of Figure 3",
    x = "Coefficient on female expert",
    y = NULL) +
  
  theme_classic(
    base_size = 11,
    base_family = "Arial") +
  
  theme(
    plot.title = element_text(
      family = "Arial",
      size = 11,
      face = "italic",
      color = "grey30",
      hjust = 0.5,
      margin = margin(b = 15)),
    axis.title.x = element_text(
      family = "Arial",
      size = 10,
      face = "plain",
      color = "grey30"),
    axis.text = element_text(
      family = "Arial",
      size = 10,
      face = "plain",
      color = "grey30"),
    axis.line.y = element_line(
      color = "grey50",
      linewidth = 0.5),
    axis.ticks.y = element_line(
      color = "grey50",
      linewidth = 0.4),
    plot.margin = margin(10, 20, 10, 10))


# Show and save
print(figure3)

ggsave(
  "output/Figure1_Replication.png",
  plot = figure3,
  width = 10,
  height = 6,
  dpi = 300)

# ============================================================
# EXTENSION: AUTHORITY GAP BY EXPERT POSITION
# ============================================================

# Match variable
# Classify expert positions
df_robustness <- df_Institutions %>%
  mutate(
    position_type = case_when(
      expert_likert %in% c(-2, 2) ~ "Extreme",
      expert_likert %in% c(-1, 1) ~ "Moderate",
      expert_likert == 0 ~ "Uncertain",
      TRUE ~ NA_character_))

# Three subsample regressions

mod_extreme <- feols(
  match ~ female_expert | ID + Question,
  data = filter(df_robustness, position_type == "Extreme"),
  cluster = ~ID)

mod_moderate <- feols(
  match ~ female_expert | ID + Question,
  data = filter(df_robustness, position_type == "Moderate"),
  cluster = ~ID)

mod_uncertain <- feols(
  match ~ female_expert | ID + Question,
  data = filter(df_robustness, position_type == "Uncertain"),
  cluster = ~ID)

# Display all models
etable(
  modell1,
  mod_extreme,
  mod_moderate,
  mod_uncertain,
  digits = 3,
  headers = c(
    "Full sample",
    "Extreme",
    "Moderate",
    "Uncertain"))


# Moderate is the reference category
df_robustness <- df_robustness %>%
  mutate(
    position_type = relevel(
      factor(position_type),
      ref = "Moderate"))

# Display table
tab_match <- modelsummary(
  list(
    "Full sample" = modell1,
    "Extreme" = mod_extreme,
    "Moderate" = mod_moderate,
    "Uncertain" = mod_uncertain),
  coef_map = c("female_expert" = "Female expert"),
  estimate = "{estimate}{stars}",
  statistic = "({std.error})",
  fmt = 3,
  stars = TRUE,
  gof_map = "nobs",
  title = "Table 2: Extension – Authority Gap by Expert Position (Match)",
  output = "html")

print(tab_match)

modelsummary::modelsummary(
  list(
    "Full sample" = modell1,
    "Extreme" = mod_extreme,
    "Moderate" = mod_moderate,
    "Uncertain" = mod_uncertain),
  title = "Table 2: Extension – Authority Gap by Expert Position (Match)",
  output = "output/Table2_Extension_Match.html")

# Interaction model
mod_interaction <- feols(
  match ~ female_expert * position_type |
    ID + Question,
  data = df_robustness,
  cluster = ~ID)

summary(mod_interaction)



# Categorize extreme positions
df_Institutions <- df_Institutions %>%
  mutate(
    position_type = case_when(
      expert_likert %in% c(-2, 2) ~ "Extreme",
      expert_likert %in% c(-1, 1) ~ "Moderate",
      expert_likert == 0 ~ "Uncertain",
      TRUE ~ NA_character_))

# Extreme positions
mod_dist_extreme <- feols(
  distance ~ female_expert | ID + Question,
  data = filter(df_Institutions, position_type == "Extreme"),
  cluster = ~ID)

# Moderate positions
mod_dist_moderate <- feols(
  distance ~ female_expert | ID + Question,
  data = filter(df_Institutions, position_type == "Moderate"),
  cluster = ~ID)

# Uncertain positions
mod_dist_uncertain <- feols(
  distance ~ female_expert | ID + Question,
  data = filter(df_Institutions, position_type == "Uncertain"),
  cluster = ~ID)

# Regression table
etable(
  modell_distance,
  mod_dist_extreme,
  mod_dist_moderate,
  mod_dist_uncertain,
  headers = c("Full sample", "Extreme", "Moderate", "Uncertain"),
  dict = c("female_expert" = "Female expert"),
  digits = 3)

# Display table

tab_distance <- modelsummary(
  list(
    "Full sample" = modell_distance,
    "Extreme" = mod_dist_extreme,
    "Moderate" = mod_dist_moderate,
    "Uncertain" = mod_dist_uncertain),
  coef_map = c("female_expert" = "Female expert"),
  estimate = "{estimate}{stars}",
  statistic = "({std.error})",
  fmt = 3,
  stars = TRUE,
  gof_map = "nobs",
  title = "Table 3: Extension – Authority Gap by Expert Position (Distance)",
  output = "html")

print(tab_distance)

modelsummary::modelsummary(
  list(
    "Full sample" = modell_distance,
    "Extreme" = mod_dist_extreme,
    "Moderate" = mod_dist_moderate,
    "Uncertain" = mod_dist_uncertain),
  title = "Table 3: Extension – Authority Gap by Expert Position (Distance)",
  output = "output/Table3_Extension_Distance.html")

# Use extreme values as reference
df_Institutions <- df_Institutions %>%
  mutate(
    position_type = factor(
      position_type,
      levels = c("Extreme", "Moderate", "Uncertain")))

# interaction model
mod_dist_interaction <- feols(
  distance ~ female_expert * position_type | ID + Question,
  data = filter(df_Institutions, !is.na(position_type)),
  cluster = ~ID)

summary(mod_dist_interaction)