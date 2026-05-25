import pandas as pd

def clean_data(df):
    # 원본 데이터 보호를 위해 복사본 사용
    df = df.copy()

    # 이름 합치기 (NaN 대비 fillna 사용)
    df["full_name"] = df["first_name"].fillna("") + " " + df["last_name"].fillna("")
    df["full_name"] = df["full_name"].str.strip()

    # 부서 / 지역 분리 (안전한 분리를 위해 n=1 및 expand=True 사용)
    # 분리가 되지 않는 경우(하이픈 없는 경우)를 대비한 처리
    split_data = df["department_region"].str.split("-", n=1, expand=True)
    df["department"] = split_data[0]
    df["region"] = split_data[1] if split_data.shape[1] > 1 else ""

    # 숫자 변환
    df["age"] = pd.to_numeric(df["age"], errors="coerce")
    df["salary"] = pd.to_numeric(df["salary"], errors="coerce")

    # 성과등급 변환
    score_map = {
        "Poor": 4,
        "Average": 3,
        "Good": 2,
        "Excellent": 1
    }

    df["performance_grade"] = (
        df["performance_score"]
        .map(score_map)
    )

    # 날짜 포맷 (errors='coerce'로 잘못된 날짜 형식 처리)
    df["join_date"] = pd.to_datetime(
        df["join_date"], errors="coerce"
    ).dt.strftime("%Y-%m-%d")

    # 전화번호 포맷 (숫자만 추출하여 한국식 포맷 적용)
    def format_phone(val):
        if pd.isna(val) or str(val).lower() == 'nan':
            return ""
        # 숫자만 추출
        digits = "".join(filter(str.isdigit, str(val)))
        if len(digits) == 11: # 010-1234-5678
            return f"({digits[:3]}) {digits[3:7]}-{digits[7:]}"
        elif len(digits) == 10: # 010-123-4567
            return f"({digits[:3]}) {digits[3:6]}-{digits[6:]}"
        elif digits:
            return digits
        return ""

    df["phone"] = df["phone"].apply(format_phone)

    # 최종 컬럼 선택
    target_columns = [
        "employee_id",
        "full_name",
        "age",
        "department",
        "region",
        "status",
        "join_date",
        "salary",
        "email",
        "phone",
        "performance_grade",
        "remote_work"
    ]

    # 필요한 컬럼만 추출 (없는 컬럼은 에러 방지를 위해 확인 필요할 수 있음)
    clean_df = df[target_columns].copy()

    # 컬럼명 한글화
    clean_df.columns = [
        "사번",
        "이름",
        "나이",
        "부서",
        "지역",
        "재직상태",
        "입사일",
        "급여",
        "이메일",
        "전화번호",
        "성과등급",
        "재택근무"
    ]

    return clean_df

