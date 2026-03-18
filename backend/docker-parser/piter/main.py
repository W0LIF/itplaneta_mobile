from fastapi import FastAPI
import os
import json
from langchain_community.retrievers import BM25Retriever
from langchain_core.documents import Document

app = FastAPI()

# Глобальная переменная для поисковика
retriever = None

@app.get("/")
def home():
    return {"status": "Server is running", "info": "Use /init-search to load JSONs"}

@app.post("/init-search")
def init_search():
    global retriever
    
    # Строим путь: выходим из 'piter' (где лежит main.py) и идем в 'data/piter'
    base_dir = os.path.dirname(os.path.abspath(__file__)) # это папка piter
    parent_dir = os.path.dirname(base_dir) # это папка docker-parser
    target_path = os.path.join(parent_dir, "data", "piter")
    
    documents = []
    
    try:
        if not os.path.exists(target_path):
            return {
                "status": "error", 
                "message": f"Папка не найдена по адресу: {target_path}",
                "совет": "Убедись, что папка data лежит в docker-parser"
            }

        json_files = [f for f in os.listdir(target_path) if f.endswith(".json")]
        
        if not json_files:
            return {"status": "error", "message": f"В папке {target_path} нет .json файлов"}

        for filename in json_files:
            file_path = os.path.join(target_path, filename)
            with open(file_path, 'r', encoding='utf-8', errors='ignore') as f:
                data = json.load(f)
                
                # Если в файле один объект, делаем список
                if isinstance(data, dict):
                    data = [data]
                
                for item in data:
                    # Проверяем все возможные ключи (content, main_content)
                    text = item.get("content") or item.get("main_content")
                    title = item.get("title") or "Без названия"
                    link = item.get("link") or item.get("url") or ""
                    
                    if text:
                        doc = Document(
                            page_content=str(text),
                            metadata={"title": str(title), "url": str(link)}
                        )
                        documents.append(doc)
        
        if documents:
            retriever = BM25Retriever.from_documents(documents)
            return {
                "status": "success", 
                "docs_loaded": len(documents), 
                "path_used": target_path
            }
        
        return {"status": "error", "message": "Файлы найдены, но в них нет текста (поле content)"}
        
    except Exception as e:
        return {"status": "error", "message": f"Ошибка: {str(e)}"}

@app.get("/ask")
def ask(query: str):
    global retriever
    if not retriever:
        return {"error": "Сначала нажми Execute в /init-search!"}
    
    try:
        # В новых версиях LangChain используем .invoke() вместо get_relevant_documents
        results = retriever.invoke(query)
        
        if not results:
            return {"query": query, "results": [], "message": "Ничего не найдено"}

        output = []
        for doc in results[:3]:
            title = doc.metadata.get("title") or "Без названия"
            link = doc.metadata.get("url") or doc.metadata.get("link") or "#"
            
            content_text = str(doc.page_content) if doc.page_content else ""
            preview = content_text[:250] + "..." if len(content_text) > 250 else content_text

            output.append({
                "title": title,
                "link": link,
                "preview": preview
            })
            
        return {"query": query, "results": output}

    except Exception as e:
        return {"status": "error", "message": f"Ошибка при поиске: {str(e)}"}