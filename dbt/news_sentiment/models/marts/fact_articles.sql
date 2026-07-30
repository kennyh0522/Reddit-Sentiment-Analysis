SELECT * EXCEPT (source_name, author)
FROM {{ref("stg_articles")}} AS articles
INNER JOIN {{ref("stg_sentiment")}} AS sentiments
USING (url)