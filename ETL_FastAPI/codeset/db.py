from sqlalchemy import create_engine
from dotenv import load_dotenv
import os

load_dotenv()

postgres_engine = create_engine(
    os.getenv("POSTGRES_URL")
)

mysql_engine = create_engine(
    os.getenv("MYSQL_URL")
)

# AWS 배포 시
# mysql_engine = create_engine(
#     "mysql+pymysql://xx:kopouser@AWS주소:3306/remotework_dashboard"
# )