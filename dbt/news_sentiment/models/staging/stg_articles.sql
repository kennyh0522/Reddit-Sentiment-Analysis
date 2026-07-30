WITH articles AS (
    SELECT * 
    FROM {{source("raw", "articles")}}
)


SELECT 
    url,
    LOWER(source) AS source_name, 
    ingested_at,
    TIMESTAMP(published) AS published_at, 
    DATE(TIMESTAMP(published)) AS published_date,
    title, 
    description, 
    content,
    author

FROM articles
WHERE articles.title IS NOT NULL AND articles.url IS NOT NULL 
