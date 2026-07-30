WITH sentiments AS (
    SELECT * FROM {{source("raw", "articles_sentiment")}}
)


SELECT 
    url,
    title_score,
    description_score,
    content_score, 
    compound_score,
    sentiment_label,
    TIMESTAMP(scored_at) AS scored_at, 
    DATE(scored_at) AS scored_date

FROM sentiments
WHERE sentiments.url IS NOT NULL
