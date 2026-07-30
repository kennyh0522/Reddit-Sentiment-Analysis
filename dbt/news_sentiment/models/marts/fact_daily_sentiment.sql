with base as (

    select
        articles.published_date,
        articles.title,
        articles.url,
        sentiments.compound_score,
        sentiments.sentiment_label
    from {{ ref('stg_articles') }} as articles
    join {{ ref('stg_sentiment') }} as sentiments
        using (url)

),

daily_stats as (

    select
        published_date,
        count(*) as article_count,
        round(avg(compound_score), 4) as avg_sentiment,
        countif(sentiment_label = 'positive') as positive_count,
        countif(sentiment_label = 'negative') as negative_count,
        countif(sentiment_label = 'neutral') as neutral_count
    from base
    group by 1

),

most_positive as (

    select
        published_date,
        title as most_positive_headline
    from base
    qualify row_number() over (
        partition by published_date
        order by compound_score desc
    ) = 1

),

most_negative as (

    select
        published_date,
        title as most_negative_headline
    from base
    qualify row_number() over (
        partition by published_date
        order by compound_score asc
    ) = 1

)

select
    daily_stats.*,
    most_positive.most_positive_headline,
    most_negative.most_negative_headline
from daily_stats
left join most_positive using (published_date)
left join most_negative using (published_date)
order by published_date desc