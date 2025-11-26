## storing and cleaning using SPARK -- locally for code and then online?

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


file1_df_test = data_path1 %>% fread(nrows = 2)

file1_df_test %>% str

file1_df =  data_path1 %>% fread(select = c('url'))
## just the url alone is huge
## takes a whilte -- why not spark

file1_df = data_path1 %>% read_csv(n_max = 6)
#file2_df = data_path2 %>% read_csv()
file1_df %>% head
#raw_text = bind_rows(file1_df, file2_df)

## don't run (get a snippet for removing boilerplate)
# file_df$content[1:10] %>% write.csv('send for boilerplate patterns.csv')

file1_df_test = data_path1 %>% read_csv(n_max = 6)
file1_df_test %>% write_csv('raw data/test data.csv')

## try spark
library(sparklyr)
sc <- spark_connect(master = "local")

## copies the table of the dataset in spark memory?
tbl_crawl2024_pt1 <- 
  sparklyr::spark_read_csv(sc,
                           name = 'crawl2024_pt1',
                           path = 
                             #data_path1,
                             'raw data/test data.csv',
                           delimiter = ",",
                           header = T,
                           options = list(mode = "PERMISSIVE"),
                           
                           escape = "\"",
                           quote = "\""  ## need this so commas inside fields are not treated as delimiters
                           )

## takes like 7 minutes to just write this

tbl_crawl2024_pt1 %>% head()
### 
? read_csv
## 1) instead of str_replace_all - we use regexp_replace
cleaner_pt1 <- tbl_crawl2024_pt1 %>%
  mutate(
    content = content %>% regexp_replace("\n", " ") %>%              # replace newlines with spaces
      regexp_replace("<.*?>", " ") %>%           # remove HTML tags if present
      regexp_replace("\\s+", " ") %>%            # collapse multiple spaces
    trim()                                  # trim leading/trailing spaces
  )

tbl_crawl2024_pt1 %>% head(100)
cleaner_pt1 %>% head


## 2) remove boiler plate patterns
source('boilerplate patterns.r')

boilerplate_patterns = paste(boilerplate_patterns, collapse="|") # collapse vector with | to supply regex
boilerplate_patterns = paste0('(?i)', boilerplate_patterns) # for case insentive

cleaner_pt1 = 
  cleaner_pt1 %>%
  mutate(content = content %>% regexp_replace(boilerplate_patterns, "")) %>%
  mutate(content = content %>% regexp_replace("\\s+", " "))# %>%            # collapse multiple spaces again)
       
cleaner_pt1 %>% head(2)
cleaner_pt1$content[2]
