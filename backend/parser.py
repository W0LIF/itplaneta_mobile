import requests
from bs4 import BeautifulSoup
import json
import time
import os
from urllib.parse import urljoin, urlparse

class UniversalParser:
    def __init__(self):
        self.headers = {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
        }
        self.visited_urls = set()
        # Список слов в URL, которые мы игнорируем (анти-бред)
        self.trash_url_parts = [
            'about', 'antikorrupcionnaya', 'vakansii', 'news', 'novosti', 
            'personal-data', 'feedback', 'remember', 'auth', 'search'
        ]

    def _make_request_with_retry(self, url, retries=3):
        for i in range(retries):
            try:
                response = requests.get(url, headers=self.headers, timeout=15)
                if response.status_code == 200:
                    return response
            except Exception as e:
                print(f"Попытка {i+1} не удалась для {url}: {e}")
                time.sleep(1)
        return None

    def _is_url_valid(self, url, base_domain):
        parsed = urlparse(url)
        url_lower = url.lower()
        # Проверяем домен, исключаем картинки и "мусорные" разделы
        if parsed.netloc != base_domain: return False
        if any(part in url_lower for part in self.trash_url_parts): return False
        if url_lower.endswith(('.png', '.jpg', '.pdf', '.zip')): return False
        return True

    def parse_site_recursive(self, city, category, start_url, selectors=None, depth=0, max_depth=1):
        if start_url in self.visited_urls or depth > max_depth:
            return
        
        base_domain = urlparse(start_url).netloc
        self.visited_urls.add(start_url)
        print(f"[{depth}] Обработка: {start_url}")

        response = self._make_request_with_retry(start_url)
        if not response: return

        soup = BeautifulSoup(response.text, 'html.parser')
        
        # ЛОГИКА ИЗВЛЕЧЕНИЯ КОНТЕНТА (Твой старый метод + фильтр качества)
        content_text = ""
        if selectors:
            # Ищем только в твоих проверенных селекторах
            for sel in selectors:
                element = soup.select_one(sel)
                if element:
                    # Удаляем мусор внутри блока
                    for trash in element(['script', 'style', 'nav', 'header', 'footer']):
                        trash.decompose()
                    content_text = element.get_text(separator=' ', strip=True)
                    break
        
        # ФИНАЛЬНЫЙ ФИЛЬТР: Сохраняем, только если текст длинный и полезный
        if content_text and len(content_text) > 400: # Порог 400 символов отсечет короткий бред
            data = {
                "url": start_url,
                "city": city,
                "category": category,
                "content": content_text,
                "timestamp": time.strftime("%Y-%m-%d %H:%M:%S")
            }
            
            # Сохранение по твоей структуре
            save_dir = f"data/processed/{city}"
            os.makedirs(save_dir, exist_ok=True)
            filename = f"{category}_{urlparse(start_url).path.strip('/').replace('/', '_') or 'index'}.json"
            
            with open(os.path.join(save_dir, filename), "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False, indent=4)

        # РЕКУРСИЯ
        if depth < max_depth:
            for a in soup.find_all('a', href=True):
                full_url = urljoin(start_url, a['href']).split('#')[0].rstrip('/')
                if self._is_url_valid(full_url, base_domain):
                    time.sleep(0.5)
                    self.parse_site_recursive(city, category, full_url, selectors, depth + 1, max_depth)

# Пример того, как теперь должен выглядеть твой запуск в main.py или parser.py
def start_parsing():
    parser = UniversalParser()
    # Пример конфигурации
    config = {
        "samara": [
            {
                "name": "МФЦ Самара",
                "url": "https://mfc-samara.ru/uslugi/",
                "category": "mfc",
                "content_selectors": [".uslugi-item__content", ".service-detail"] # Бьем только в услуги!
            }
        ]
    }
    
    for city, sites in config.items():
        for site in sites:
            parser.parse_site_recursive(
                city, site['category'], site['url'], 
                selectors=site.get('content_selectors'),
                max_depth=1
            )

if __name__ == "__main__":
    start_parsing()