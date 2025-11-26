## example

library(text) #text package for embedding
library(stringdist)
library(dplyr)

# Assume you have two cleaned text vectors: text_t1, text_t2
sentences %>% length

tokenizers::tokenize_sentences(clean_text$content)

# Step 1: Sentence segmentation
sent_t1 <- unlist(tokenizers::tokenize_sentences(clean_text$content[1]))
sent_t2 <- unlist(tokenizers::tokenize_sentences(clean_text$content[2]))

# Step 2: Lexical similarity (Jaccard)
similarities <- stringdistmatrix(sent_t1, sent_t2, method = "jaccard")

# Step 3: Embedding similarity (using 'text' package)
emb_t1 <- textEmbed(sent_t1, model = "bert-base-uncased")
emb_t2 <- textEmbed(sent_t2, model = "bert-base-uncased")

cos_sim <- textSimilarity(emb_t1, emb_t2)

# Step 4: Flag changes
changed <- which(cos_sim < 0.8)  # threshold for semantic drift
