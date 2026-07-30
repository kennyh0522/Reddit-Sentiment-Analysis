SELECT articles.url, articles.source_name, articles.author
FROM {{ref("stg_articles")}} AS articles