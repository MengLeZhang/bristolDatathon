## initial clean for team
# Load libraries
library(stringr)
library(tidyverse)
library(tokenizers)
library(data.table)

# Path to data
data_path1 <- 
  "raw data/problem4_govuk_split1.csv"
data_path2 <- 
  "raw data/problem4_govuk_split2.csv"

data_path3 <-
  "raw data/problem5_govuk.csv"

file1_df_test = data_path1 %>% fread(nrows = 2)

file1_df_test %>% str

file1_df =  data_path1 %>% fread(select = c('url'))
## just the url alone is huge
## takes a whilte -- why not spark

file1_df = data_path1 %>% 
  read_csv(col_select = c(url, parent_url, content), n_max = 1e3)
file2_df = data_path2 %>%
  read_csv(col_select = c(url, parent_url, content), n_max = 1e3)

file3_df = data_path3 %>%
  read_csv(col_select = c(url, parent_url, content), n_max = 1e3)


raw_text = bind_rows(file1_df, file2_df, file3_df %>% mutate(yr2025 = T))


# Step 1: Basic cleanup


clean_text <- 
  raw_text %>%
  mutate(
    content = content %>% str_replace_all("\n", " ") %>%              # replace newlines with spaces
    str_replace_all("<.*?>", " ") %>%           # remove HTML tags if present
    str_replace_all("\\s+", " ") %>%            # collapse multiple spaces
    str_trim()                                  # trim leading/trailing spaces
  )

# Step 2: Remove boilerplate patterns

## load in boiler plate patterns
source('boilerplate patterns.r')
clean_text
  
clean_text = 
  clean_text %>%
  mutate(content = str_remove_all(content, regex(paste(boilerplate_patterns, collapse="|"), ignore_case = TRUE))) %>%
  mutate(content = str_squish(content))   # normalize whitespace


# Step 3: Normalize punctuation and spacing
clean_text <- 
  clean_text %>%
  mutate(content =
           content %>%
  str_replace_all("0items", "0 items") %>%
  str_replace_all("…", "") %>%
  str_replace_all("\\s+", " ")
  )


# Step 4: save the file 
clean_text %>% write_csv('crawl 2024 (init clean).csv')



