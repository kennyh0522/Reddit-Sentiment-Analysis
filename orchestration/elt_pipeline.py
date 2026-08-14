from prefect import task, flow
import subprocess
import os
from dotenv import load_dotenv


load_dotenv()
PROJECT_NAME = os.getenv("PROJECT_NAME")
DATASET_NAME = os.getenv("DATASET_NAME")

@task(retries = 2, retry_delay_seconds = 30)
def extract_articles():
    from ingestion.extractor import fetch_articles
    return fetch_articles()

@task
def load_to_bq(articles : list[dict]):
    from ingestion.load import load_articles
    load_articles(articles, PROJECT_NAME, DATASET_NAME)
    
@task
def score_sentiment():
    from ingestion.score import score_articles
    score_articles(PROJECT_NAME, DATASET_NAME)
    
@task
def run_dbt_models():
    result = subprocess.run(["dbt", "run", "--project-dir", "../dbt/news_sentiment"])
    if result.returncode != 0:
        print(f"dbt run error: {result.stderr}")
    
@task
def run_dbt_test():
    result = subprocess.run(["dbt", "test", "--project-dir", "../dbt/news_sentiment"])
    if result.returncode != 0:
        print(f"dbt test error: {result.stderr}")

@flow()
def pipeline():
    articles = extract_articles()
    load_to_bq(articles["articles"])
    score_sentiment()
    run_dbt_models()
    run_dbt_test()
    
if __name__ == "__main__":
    pipeline.from_source(
        source = "https://github.com/kennyh0522/News-Sentiment-Analysis.git",
        entrypoint = "orchestration/elt_pipeline.py:pipeline" 
    ).deploy(
        name = "news_sentiment_pipeline",
        work_pool_name = "serverless-pool",
        cron = "0 7 * * *", # runs at 7:00am
        job_variables={
            "pip_packages": ["google-cloud-bigquery", "prefect-gcp"]
        },
        image = "prefecthq/prefect-client:3-latest"
 
    )
