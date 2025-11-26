# Code and documentation for 

Problem 5:

This is a cache of web data, which contains all the UK governmental webpages (.gov.uk) that have been archived by the Common Crawl in two points in time: February-March 2024 (part 1 and part 2 same as Problem 4) and October 2025. Identify changes in a specific policy domain associated with the new government elected in July 2024.

Context: 
- General election was in July 2024 
- Labour change manifesto in June 2024
- Labour general election victory

Data is in .csv and not a WET or WARC format.

https://www.urbaneconomies.co.uk/datathon.html#datathon-materials


Hope to learn:
- How to use LLMs for summarise web data
- processing web data
- big data manipulation using SPARK
- get up to date on gov policy in 2 missions (opportunities/ clean energy)

What specific changes were there?
- 5 missions for government (https://assets.publishing.service.gov.uk/media/6751af4719e0c816d18d1df3/Plan_for_Change.pdf) -- new net zero is my interest
- making Britain a clean energy superpower
- break down barriers to opportunity


## Making Britain a clean energy superpower

> ... securing home-grown energy, protecting billpayers, and putting us on track to at least 95% clean power by 2030, while accelerating the UK to net zero

Actions:
- energy security and protecting bill payers
- decarbonisation as a route to re-industrialisation
- generate clean energy within uk (95% low carbon generation by 2030)
- set up GB energy in Aberdeen
- lift ban on onshore wind
- Clean Power 2030
- reduce barriers to planning
- Warm Home Plan
- carbon capture


# Current workflow

1) Clean html content with script
2) Tokenise and use semantic drift analysis to identify changes 
3) Pass each change -- version 1 and version 2 to an LLM to summarise differences


# Installation

Assuming all files are in WARC format, we need to work with the data. In R we can use sparklyr to use Apache Spark via R. 

- text: R package used for natural language processing (https://www.r-text.org/)    


## Big data

The data and content file is so large that we need a strategy for manipulating it that is scalable. Therefore we'll try spark.

- guide to spark (https://therinspark.com/starting.html)

## sparklyr

Instructions are [here](https://spark.posit.co/get-started/). Runs through basics of how too work with SPARK via R. 

local installs for testing code

My understanding is that SPARK is like a database and data analysis platform in one. Good for big masses of data. 

SPARK is faster than R/python for big data and designed to work across several machines.    


## sparkwarc

this is needed to load warc files in spark

## Example 

https://rpubs.com/jluraschi/billion-tags 

## WARC

WARC contains plaintext WET files which shows the content of the website



# Terms

Embedding: Turning text into a "semantic meanings" for a machine to read. The representation is numeric and a big matrix? Allows similar words to be recognised. 

Transformers: Used to embed text. R can only access these via python or an API.

semantic drift: changes in semantic meaning -- possible to measure if text data is embedded (turned into numerical vectors)


# Copilot suggested workflow


Great scenario — comparing **WET text snapshots** of the same site across time is essentially a **longitudinal text analysis** problem. You want to detect not just surface changes (added/removed words) but also **shifts in meaning**. Here’s a structured workflow you can follow:

---

## 🧭 Workflow for Comparing WET Text Across Time

### 1. **Preprocessing (both time points)**
- **Clean boilerplate**: remove menus, cookie notices, footers (like we discussed earlier).
- **Normalize text**: lowercase, strip HTML, collapse whitespace.
- **Sentence segmentation**: split into sentences or paragraphs.
- **Chunking**: break into manageable units (e.g., 512 tokens) for transformer embeddings.

---

### 2. **Alignment of Content**
- **Exact match detection**: use string similarity (e.g., Jaccard, cosine on TF‑IDF) to align sentences/paragraphs that are unchanged.
- **Near‑match detection**: fuzzy matching (Levenshtein distance, cosine similarity on bag‑of‑words) to align content that has small edits.
- **Unmatched content**: mark as additions (new text) or deletions (removed text).

---

### 3. **Semantic Comparison**
- **Embeddings with transformers**:  
  - Generate embeddings for each chunk at both time points (e.g., using `sentence-transformers` or OpenAI embeddings).  
  - Compare embeddings with cosine similarity to detect semantic drift.  
  - Example: “raising concerns and complaints” → “reporting issues and feedback” may be lexically different but semantically similar.

- **Topic modeling**:  
  - Run LDA or BERTopic on each snapshot.  
  - Compare topic distributions to see if new themes emerged or old ones disappeared.

---

### 4. **Change Detection**
- **Lexical changes**: word frequency differences, n‑gram shifts.
- **Semantic changes**: embedding similarity below a threshold indicates meaning shift.
- **Structural changes**: new sections added, old ones removed (e.g., “COVID‑19 guidance” appearing in 2020 snapshot but gone later).

---

### 5. **Visualization & Reporting**
- **Diff view**: side‑by‑side text comparison with highlights for additions/deletions.
- **Similarity scores**: heatmap of cosine similarity between aligned chunks.
- **Topic drift**: bar charts showing topic prevalence at T1 vs T2.

---

## ⚙️ Example in R (conceptual)

```r
library(text)
library(stringdist)
library(dplyr)

# Assume you have two cleaned text vectors: text_t1, text_t2

# Step 1: Sentence segmentation
sent_t1 <- unlist(tokenizers::tokenize_sentences(text_t1))
sent_t2 <- unlist(tokenizers::tokenize_sentences(text_t2))

# Step 2: Lexical similarity (Jaccard)
similarities <- stringdistmatrix(sent_t1, sent_t2, method = "jaccard")

# Step 3: Embedding similarity (using 'text' package)
emb_t1 <- textEmbed(sent_t1, model = "bert-base-uncased")
emb_t2 <- textEmbed(sent_t2, model = "bert-base-uncased")

cos_sim <- textSimilarity(emb_t1, emb_t2)

# Step 4: Flag changes
changed <- which(cos_sim < 0.8)  # threshold for semantic drift
```

---

## 🔑 Key Insights
- **Surface changes** (menus, footers) are noise — filter them out first.
- **Semantic embeddings** let you detect subtle meaning shifts beyond word edits.
- **Topic modeling** helps capture broader thematic changes over time.
- **Visualization** makes it easier to interpret differences at scale.

---

Mengle, since you’re methodical, I’d suggest starting with **embedding‑based similarity** as your core tool — it’s the most robust way to detect meaning changes. Then layer in lexical diffs for transparency.  

👉 Do you want me to sketch a **step‑by‑step R pipeline** that takes two WET files, cleans them, aligns sentences, and outputs a “semantic diff” report? That would give you a reproducible framework for your longitudinal analysis.


### Next step:

Use LLM on changes sentences to detect changes in phrases and summarise?

Can call an AI from R using API 

```
library(httr)
library(jsonlite)

explain_change <- function(t1, t2) {
  prompt <- paste("Compare the following two versions of text and explain the change in plain language:\n",
                  "Version 1:", t1, "\nVersion 2:", t2)
  
  res <- POST("https://api.openai.com/v1/chat/completions",
              add_headers(Authorization = paste("Bearer", Sys.getenv("OPENAI_API_KEY"))),
              body = toJSON(list(
                model = "gpt-4",
                messages = list(list(role="user", content=prompt))
              ), auto_unbox = TRUE),
              encode = "json")
  
  content(res)$choices[[1]]$message$content
}

# Example
explain_change("Raising concerns and complaints", "Reporting issues and feedback")
```
