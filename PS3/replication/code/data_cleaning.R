# title: "Problem set 3 data cleaning"
# goal: "load data and prepare for cleaning"
# date: "16.11.2026"

rm(list = ls())


library(tidyverse)
library(modelsummary)
library(ggplot2)
library(haven)
library(car)
library(readxl)
library(tidylog)
library(janitor)

#Contents:   

# 0. Prepare data on survey 1, 2 and baseline 
# 1. Clean data on all experts
# 2. Clean data on baseline survey
# 3. Clean data on survey 1 
# 4. Clean data on survey 2 
# 5. Combine data


# 0.----------------------------------------------------------------------------
# Import data
df_Survey_I <- read_excel("data/raw_data/Voices_Expert_Prolific_12 July 2023_18.56.xlsx")

df_Survey_NonI <- read_excel("data/raw_data/Voices_Expert_NoInstitution_Prolific_20 September 2024_10.51.xlsx ")

df_Survey_Baseline <- read.csv("data/raw_data/Voices_Expert_Baseline_Prolific_1 July 2023.csv")

# Clean Baseline ###############################################################

# Select Age, Gender, Ethnicity, Econ Knowledge, Politics, question1-10

df_Survey_Baseline <- df_Survey_Baseline %>%
  select(Age, Gender, Ethnicity, Education, EconKnowl, Politics, question1,, question2, 
         question3, question4, question5, question6, question7, question8,
         question9, question10)

# wide to long
df_Survey_Baseline <- df_Survey_Baseline %>%
  mutate(ID = row_number()) %>%
  pivot_longer(
    cols = question1:question10,
    names_to = "Question",
    names_pattern = "question([0-9]+)",
    values_to = "Response") %>%
  mutate(
    Question = paste0("Q", Question),
    Expert = NA_character_,
    FemaleExpert = NA_integer_) %>%
  relocate(ID, .before = everything())

# Creating Column with Response Nummeric
df_Survey_Baseline$"Response Num" <- dplyr::recode(
  df_Survey_Baseline$"Response",
  "Strongly disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly agree" = 2,
  .default = NA_real_)
df_Survey_Baseline <- df_Survey_Baseline %>%
  relocate(`Response Num`, .after = Response)

# Clean Survey with Institutions ###############################################

# Correct column names in raw survey data
df_Survey_I <- df_Survey_I %>%
  rename(
    Q3Maskin_Response = `Q3Hoxby_Response...51`,
    Q3Hoxby_Response = `Q3Hoxby_Response...50`,
    CheckQuestion = Q83,
    Q1Altonji_Response = Q1AltonjiResponse
  )

# Make long
df_Survey_I <- df_Survey_I %>%
  slice(-1) %>%
  mutate(ID = row_number()) %>%
  pivot_longer(
    cols = matches("^Q[0-9]+.*_"),
    names_to = c("Question", "Expert"),
    names_pattern = "(Q[0-9]+)(.*?)_.*",
    values_to = "Response",
    values_drop_na = TRUE
  ) %>%
  
  # Correct expert name before creating FemaleExpert
  mutate(
    Expert = dplyr::recode(
      Expert,
      "Golderberg" = "Goldberg"
    ),
    
    FemaleExpert = as.integer(
      Expert %in% c(
        "Baicker", "Bertrand", "Finkelstein",
        "Goldberg", "Hoxby", "Hoynes", "Chevalier"
      )
    )
  )

# Rename Columns
df_Survey_I <- df_Survey_I %>%
  rename(
    Age = "Background_Q1",
    Gender = "Background_Q2",
    Ethnicity = "Background_Q3",
    Education = "Background_Q4",
    Econknowl = "Background_Q5_1",
    Politics = "Background_Q6")

# Select Age, Gender, Ethnicity, Econ Knowledge, Politics, Question, Expert, Response, ID, FemaleExpert
df_Survey_I <- df_Survey_I %>%
  select(Age, Gender, Ethnicity, Education, Econknowl, Politics, Question, Expert, Response, ID, FemaleExpert)

# Take ID to the front
df_Survey_I <- df_Survey_I %>%
  relocate(ID, .before = "Age")

# Creating Column with Response Nummeric
df_Survey_I$"Response Num" <- dplyr::recode(
  df_Survey_I$"Response",
  "Strongly disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly agree" = 2,
  .default = NA_real_)
df_Survey_I <- df_Survey_I %>%
  relocate(Response, .before = `Response Num`)

# Change Golderberg to Goldberg
df_Survey_I <- df_Survey_I %>%
  mutate(Expert = dplyr::recode(
    Expert,
    "Golderberg" = "Goldberg"))

# Clean Survey with Non Institution ###########################################

# Remove extra Questions
df_Survey_NonI <- df_Survey_NonI %>%
  select(-Q347, -Q349_1, -Q349_2, -Q349_3, -Q349_4, -Q348_1, -Q348_2, -Q348_3, -Q348_4)

# Make long
df_Survey_NonI <- df_Survey_NonI %>%
  slice(-1) %>% 
  mutate(ID = row_number()) %>%
  pivot_longer(
    cols = matches("^Q[0-9]+.*_"),
    names_to = c("Question", "Expert"),
    names_pattern = "(Q[0-9]+)(.*?)_.*",
    values_to = "Response",
    values_drop_na = TRUE)

# Make a female Dummy
df_Survey_NonI <- df_Survey_NonI %>%
  mutate(FemaleExpert=ifelse(Expert%in%c("Baicker","Bertrand","Finkelstein","Goldberg","Hoxby","Hoynes","Chevalier"),1,0))

# Rename Columns
df_Survey_NonI <- df_Survey_NonI %>%
  rename(
    Age = "Background_Q1",
    Gender = "Background_Q2",
    Ethnicity = "Background_Q3",
    Education = "Background_Q4",
    Econknowl = "Background_Q5_1",
    Politics = "Background_Q6")

# Select Age, Gender, Ethnicity, Econ Knowledge, Politics, Question, Expert, Response, ID, FemaleExpert
df_Survey_NonI <- df_Survey_NonI %>%
  select(Age, Gender, Ethnicity, Education, Econknowl, Politics, Question, Expert, Response, ID, FemaleExpert)

# Take ID to the front
df_Survey_NonI <- df_Survey_NonI %>%
  relocate(ID, .before = "Age")

# Creating Column with Response Nummeric
df_Survey_NonI$"Response Num" <- dplyr::recode(
  df_Survey_NonI$"Response",
  "Strongly disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly agree" = 2,
  .default = NA_real_)
df_Survey_NonI <- df_Survey_NonI %>%
  relocate(Response, .before = `Response Num`)

# Change Golderberg to Goldberg
df_Survey_NonI <- df_Survey_NonI %>%
  mutate(Expert = dplyr::recode(
    Expert,
    "Golderberg" = "Goldberg"))

# Clean data on all experts ----------------------------------------------------
df_expert_1 <- read_excel("data/raw_data/q1.xlsx")
df_expert_2 <- read_excel("data/raw_data/q2.xlsx")
df_expert_3 <- read_excel("data/raw_data/q3.xlsx")
df_expert_4 <- read_excel("data/raw_data/q4.xlsx")
df_expert_5 <- read_excel("data/raw_data/q5.xlsx")
df_expert_6 <- read_excel("data/raw_data/q6.xlsx")
df_expert_7 <- read_excel("data/raw_data/q7.xlsx")
df_expert_8 <- read_excel("data/raw_data/q8.xlsx")
df_expert_9 <- read_excel("data/raw_data/q9.xlsx")
df_expert_10 <- read_excel("data/raw_data/q10.xlsx")

# Cleaning for Question 1
# Select Name of Expert, Response, Confidence
df_expert_1 <- df_expert_1 %>%
  select(1,3,4) # Selecting only the first question, otherwise include 6 and 7

# Rename Columns to Expert, Response Expert, Confidence Expert
df_expert_1 <-df_expert_1 %>%
  rename(Expert = 1,
         "Response Expert" = 2,
         Confidence = 3)

# Creating Column with Q1 and Response Expert Nummeric
df_expert_1$"Response Expert Num" <- dplyr::recode(
  df_expert_1$"Response Expert",
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)

df_expert_1 <- df_expert_1 %>%
  mutate(Question = "Q1")

# Question 2
df_expert_2 <- df_expert_2 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_2$`Response Expert Num` <- dplyr::recode(
  df_expert_2$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_2 <- df_expert_2 %>%
  mutate(Question = "Q2")

# Question 3
df_expert_3 <- df_expert_3 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_3$`Response Expert Num` <- dplyr::recode(
  df_expert_3$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_3 <- df_expert_3 %>%
  mutate(Question = "Q3")

# Question 4
df_expert_4 <- df_expert_4 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_4$`Response Expert Num` <- dplyr::recode(
  df_expert_4$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_4 <- df_expert_4 %>%
  mutate(Question = "Q4")

# Question 5
df_expert_5 <- df_expert_5 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_5$`Response Expert Num` <- dplyr::recode(
  df_expert_5$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_5 <- df_expert_5 %>%
  mutate(Question = "Q5")

# Question 6
df_expert_6 <- df_expert_6 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_6$`Response Expert Num` <- dplyr::recode(
  df_expert_6$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_6 <- df_expert_6 %>%
  mutate(Question = "Q6")

# Question 7
df_expert_7 <- df_expert_7 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_7$`Response Expert Num` <- dplyr::recode(
  df_expert_7$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_7 <- df_expert_7 %>%
  mutate(Question = "Q7")

# Question 8
df_expert_8 <- df_expert_8 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_8$`Response Expert Num` <- dplyr::recode(
  df_expert_8$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_8 <- df_expert_8 %>%
  mutate(Question = "Q8")

# Question 9
df_expert_9 <- df_expert_9 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_9$`Response Expert Num` <- dplyr::recode(
  df_expert_9$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_9 <- df_expert_9 %>%
  mutate(Question = "Q9")

# Question 10
df_expert_10 <- df_expert_10 %>%
  select(1, 3, 4) %>%
  rename(
    Expert = 1,
    "Response Expert" = 2,
    Confidence = 3)
df_expert_10$`Response Expert Num` <- dplyr::recode(
  df_expert_10$`Response Expert`,
  "Strongly Disagree" = -2,
  "Disagree" = -1,
  "Uncertain" = 0,
  "Agree" = 1,
  "Strongly Agree" = 2,
  .default = NA_real_)
df_expert_10 <- df_expert_10 %>%
  mutate(Question = "Q10")

# Combine df on experts---------------------------------------------------------

df_expert <- bind_rows(
  df_expert_1,
  df_expert_2,
  df_expert_3,
  df_expert_4,
  df_expert_5,
  df_expert_6,
  df_expert_7,
  df_expert_8,
  df_expert_9,
  df_expert_10)
df_expert <- df_expert %>%
  relocate(Question, `Response Expert Num`, .after = Expert)

df_expert <- df_expert %>%
  mutate(Expert = dplyr::recode(
    Expert,
    "Holmstr√∂m" = "Holmstrom"))

df_expert_merge <- df_expert %>%
  select(Expert, Question, `Response Expert Num`)

# Merge df with Expert----------------------------------------------------------
# Baseline -

# Survey Institutions 
df_Survey_I_Experts <- df_Survey_I %>%
  left_join(
    df_expert_merge,
    by = c("Expert", "Question"))

# Survey Non-Institutions
df_Survey_NonI_Experts <- df_Survey_NonI %>%
  left_join(
    df_expert_merge,
    by = c("Expert", "Question"))

# Export df---------------------------------------------------------------------
# Baseline:
write.csv(df_Survey_Baseline, "data/clean_data/df_Baseline_raw.csv", row.names = FALSE)

# Institutions
write.csv(df_Survey_I_Experts, "data/clean_data/df_Institutions_raw.csv", row.names = FALSE)

# Non Institutions
write.csv(df_Survey_NonI_Experts, "data/clean_data/df_Non_Institutions_raw.csv", row.names = FALSE)

# Experts
write.csv(df_expert, "data/clean_data/df_Experts_raw.csv", row.names = FALSE)


