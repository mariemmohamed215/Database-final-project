import os

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "root"),
    "password": os.getenv("DB_PASSWORD", "my42@sk.28#ehr"),
    "database": os.getenv("DB_NAME", "fashion_store"),
    "autocommit": True,   # checkout / receiving use explicit transactions
}
SECRET_KEY = os.getenv("SECRET_KEY", "fashion-store-dev-secret-change-me")
