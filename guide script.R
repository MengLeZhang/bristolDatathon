library(sparklyr)

sc <- spark_connect(master = "local")
spark_disconnect(sc)

### example

library(tidyverse)

sc <- spark_connect(master = "local")

## copies the table of the dataset in spark memory?
tbl_mtcars <- copy_to(sc, mtcars, "spark_mtcars")

## can use to see -- call table 
tbl_mtcars

spark_disconnect(sc)

## this allows R to read a table abd load it into spark

# Do not run the next following command. It is for example purposes only.
# spark_read_csv(sc, name = "test_table",  path = "/test/path/test_file.csv")


## Prepare data -- the whole point is that we can use R to prepare data ----
## 3 ways but first let's get data into SPARK


sc <- spark_connect(master = "local")
flights_tbl <- copy_to(sc, nycflights13::flights, "spark_flights")


## dplyr -- sends commands from R directly to SPARK. Translate directly to SPARK SQL

delay <- flights_tbl %>%
  group_by(tailnum) %>%
  summarise(
    count = n(), 
    dist = mean(distance, na.rm = TRUE), 
    delay = mean(arr_delay, na.rm = TRUE)
  ) %>%
  filter(count > 20, dist < 2000, !is.na(delay)) 

delay

## view the query in SPARK SQL

dplyr::show_query(delay)


## directl SQL commands
library(DBI)

dbGetQuery(sc, "SELECT carrier, sched_dep_time, dep_time, dep_delay FROM spark_flights LIMIT 5")

## SPARK feature transfomers (this is spark specific commands)
## below creates new col if one col if over a certan size
flights_tbl %>% 
  ft_binarizer("dep_delay", "over_one", threshold = 1) %>% 
  select(dep_delay, over_one) %>% 
  head(5)


## end
spark_disconnect(sc)


# "modelling data" ------
## init data

library(sparklyr)
sc <- spark_connect(master = "local")
mtcars_tbl <- copy_to(sc, mtcars, overwrite = TRUE)

## SPARK has stuff for stream lining the data workflow 

# 1) partitioning data to test and training 
partitions <- mtcars_tbl %>%
  select(mpg, wt, cyl) %>% 
  sdf_random_split(training = 0.5, test = 0.5, seed = 1099)

partitions$training
partitions %>% str # note this isn;t data in R but a query


## 2) training

fit <- partitions$training %>%
  ml_linear_regression(mpg ~ .)

fit %>% summary
### model

## 3) predict

pred <- ml_predict(fit, partitions$test)

head(pred)

#### end --- 

# sparcwarc

library(sparkwarc)

library(sparkwarc)
library(sparklyr)
library(DBI)
library(dplyr)

sc <- spark_connect(master = "local")

## * Using Spark: 2.1.0

## sample
spark_read_warc(
  sc,
  "warc",
  system.file("samples/sample.warc.gz", package = "sparkwarc"),
  repartition = 8)


dbGetQuery(sc, "SELECT count(value) FROM WARC WHERE length(regexp_extract(value, '<html', 0)) > 0")

sparkwarc_paths

cc_regex <- function(ops) {
  ops %>%
    filter(regval != "") %>%
    group_by(regval) %>%
    summarize(count = n()) %>%
    arrange(desc(count)) %>%
    head(100)
}

cc_stats <- function(regex) {
  tbl(sc, "warc") %>%
    transmute(regval = regexp_extract(
      #value, ## i think the col we are looking for is content
      content,
      regex, 1)) %>%
    cc_regex()
}

cc_stats("http-equiv=\"Content-Language\" content=\"(.*)\"")
cc_stats("<script .*src=\".*/(.+)\".*")

cc_stats("src")
cc_stats("WARC-Target-URI: http://([^/]+)/.*")
## the data
tbl(sc, "warc") %>%
  transmute(t = 1)

## conclusion: we need to know what regulard expressiosn we're looking for 

tbl(sc, "sparkwarc_paths") 

tbl(sc, "warc") %>%
  filter(tags == "script", attribute == "src") %>%
  transmute(js = regexp_extract(value, "[^/]+[.]js", 0)) %>%
  group_by(js) %>%
  summarize(count = n()) %>%
  arrange(desc(count)) %>%
  transmute(
    js = substr(js, 1, 30),
    count = count) %>%
  filter(js != "", !js %like% "%�%") 
