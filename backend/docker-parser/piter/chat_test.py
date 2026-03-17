import os
import json
from langchain_community.retrievers import BM25Retriever
from langchain_core.documents import Document

def test_search():
    city = "piter" # или samara
    path = f"./backend/data/{city}/"
    
    documents = []
    print("Загружаем JSON...")
    
    for filename in os.listdir(path):
        if filename.endswith(".json"):
            with open(os.path.join(path, filename), 'r', encoding='utf-8') as f:
                data = json.load(f)
                for item in data:
                    doc = Document(
                        page_content=item.get("main_content", ""),
                        metadata={"title": item.get("title", "")}
                    )
                    documents.append(doc)

    # Вместо тяжелого FAISS и Torch используем легкий BM25
    # Он работает мгновенно и не требует векторов
    retriever = BM25Retriever.from_documents(documents)

    print(f"База готова. Загружено: {len(documents)} статей.")
    
    while True:
        query = input("\nО чем спросим базу? (exit для выхода): ")
        if query.lower() == 'exit': break
        
        # Ищем 2 самых подходящих документа
        result = retriever.get_relevant_documents(query)[:2]
        
        for i, doc in enumerate(result):
            print(f"\n[{i+1}] Найдено в: {doc.metadata['title']}")
            print(f"Кусочек текста: {doc.page_content[:200]}...")

if __name__ == "__main__":
    test_search()