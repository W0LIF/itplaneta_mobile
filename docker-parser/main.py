# FAST API СОЗДАНИЕ ЛОКАЛЬНОГО ХОСТА
from fastapi import FastAPI
import os

app = FastAPI()

@app.get("/")
def home():
    return {
        "status": "Работает!", 
        "city": os.getenv("PARSER_CITY", "не задан"),
        "info": "Это локальный сервер FastAPI внутри Docker"
    }

@app.get("/check-data")
def check_data():
    # Проверяем, видит ли сервер ваши спарсенные файлы
    city = os.getenv("PARSER_CITY", "piter")
    path = f"./data/{city}/"
    if os.path.exists(path):
        files = os.listdir(path)
        return {"directory": path, "files_count": len(files), "files": files}
    return {"error": f"Папка {path} не найдена"}