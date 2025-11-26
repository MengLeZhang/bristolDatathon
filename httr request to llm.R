## LLM

library(httr)
library(jsonlite)


# Set your Groq API key as an environment variable first:
# Sys.setenv(GROQ_API_KEY = "your_api_key_here")

url <- "https://api.groq.com/openai/v1/chat/completions"

headers <- add_headers(
  Authorization = paste("Bearer", groq_api),
  "Content-Type" = "application/json"
)

body <- toJSON(list(
  model = "llama-3.1-8b-instant",   # Example Groq model
  messages = list(
    list(role = "system", content = "You are a helpful assistant."),
    list(role = "user", content = "What is the capital of spain")

  )
), auto_unbox = TRUE)

res <- POST(url, headers, body = body)

# Parse response
parsed <- content(res, as = "parsed", type = "application/json")
cat(parsed$choices[[1]]$message$content)
parsed


## Groq uses a common open ai structure:
# 
# {
#   "model": "llama-3.1-70b-versatile",
#   "messages": [
#     { "role": "system", "content": "You are a helpful assistant." },
#     { "role": "user", "content": "Explain the difference between Version 1 and Version 2 of this text." }
#   ],
#   "temperature": 0.7,
#   "max_tokens": 512
# }


## We have to loop the table