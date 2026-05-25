from fastapi import FastAPI

from config import (
    RAW_TABLE,
    CLEAN_TABLE,
    SUMMARY_TABLE
)

from service import run_etl

app = FastAPI()

@app.get("/")
def home():
    return {
        "message": "FASTAPI RUNNING",
        "tables": {
            "raw": RAW_TABLE,
            "clean": CLEAN_TABLE,
            "summary": SUMMARY_TABLE
        }
    }

@app.get("/etl")
def execute_etl():
    try:
        return run_etl()
    except Exception as e:
        return {
            "message": f"ETL FAILED: {str(e)}"
        }
