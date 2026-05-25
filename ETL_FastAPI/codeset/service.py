import pandas as pd

from db import postgres_engine, mysql_engine
from config import (
    RAW_TABLE,
    CLEAN_TABLE,
    SUMMARY_TABLE
)

from cleaner import clean_data


def run_etl():

    # CSV 읽기
    df = pd.read_csv(
        "../dataset/Messy_Employee_dataset.csv"
    )

    # 컬럼명 소문자화
    df.columns = df.columns.str.lower()

    print("===== ORIGINAL DATA =====")
    print(df.head())

    # PostgreSQL RAW 저장
    df.to_sql(
        name=RAW_TABLE,
        con=postgres_engine,
        if_exists="replace",
        index=False
    )

    # 데이터 정제
    clean_df = clean_data(df)

    # MySQL 저장
    clean_df.to_sql(
        name=CLEAN_TABLE,
        con=mysql_engine,
        if_exists="replace",
        index=False
    )

    # 부서별 급여합
    dept_salary_df = (
        clean_df
        .groupby("부서")["급여"]
        .sum()
        .reset_index(name="급여합")
    )

    dept_salary_df.to_sql(
        name=SUMMARY_TABLE,
        con=mysql_engine,
        if_exists="replace",
        index=False
    )

    return {
        "message": "ETL SUCCESS"
    }
