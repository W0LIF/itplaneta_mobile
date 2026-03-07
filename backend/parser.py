import os
import json
import httpx
import trafilatura
import re
from bs4 import BeautifulSoup
from urllib.parse import urljoin, urlparse

class RecursiveCityParser:
    def __init__(self, max_depth=1):
        # ОПРЕДЕЛЯЕМ ПУТЬ: берем папку, где лежит этот файл (backend)
        self.base_dir = os.path.dirname(os.path.abspath(__file__))
        
        # Настраиваем пути к существующим папкам (data/raw и data/processed как на скрине)
        self.data_dir = os.path.join(self.base_dir, "data")
        self.raw_dir = os.path.join(self.data_dir, "raw")
        self.processed_dir = os.path.join(self.data_dir, "processed")
        
        # На всякий случай проверяем их наличие 
        os.makedirs(self.raw_dir, exist_ok=True)
        os.makedirs(self.processed_dir, exist_ok=True)
        
        self.max_depth = max_depth
        self.visited_urls = set()

    def _get_safe_filename(self, url):
        parsed = urlparse(url)
        path = parsed.path.strip('/').replace('/', '_')
        if not path: path = 'index'
        return f"{parsed.netloc.replace('.', '_')}_{path}"

    def _clean_html_garbage(self, html_content):
        """Удаление Cookie-баннеров и навигации перед извлечением текста"""
        soup = BeautifulSoup(html_content, "html.parser")
        # Список классов и id, которые часто содержат мусор (Cookie, навигация)
        garbage_selectors = [
            'div[class*="cookie"]', 'div[id*="cookie"]', 
            'div[class*="popup"]', 'header', 'footer', 'nav'
        ]
        for selector in garbage_selectors:
            for element in soup.select(selector):
                element.decompose() # Полностью удаляем элемент из структуры
        return str(soup)

    # ЧИСТКА ОТ МУСОРА

    def _clean_content(self, text):
        """Очистка текста от лишних переносов и артефактов пустых таблиц"""
        if not text:
            return ""
        # 1. Убираем артефакты пустых строк таблиц 
        text = re.sub(r'(\|[\s\|]+)+', '\n', text)
        # 2. Заменяем 3 и более переноса строки на два
        text = re.sub(r'\n{3,}', '\n\n', text)
        # 3. Убираем пробелы в начале и конце строк
        text = "\n".join([line.strip() for line in text.split('\n')])
        return text.strip()

    def parse(self, url, city, category, depth=0):
        # Лимит для безопасности и проверка глубины
        if url in self.visited_urls or len(self.visited_urls) > 500 or depth > self.max_depth:
            return
        
        self.visited_urls.add(url)
        base_domain = urlparse(url).netloc
        print(f"[{depth}] Парсим: {url}")

        try:
            # Эмулируем поведение браузера через заголовки
            headers = {'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'}
            response = httpx.get(url, headers=headers, follow_redirects=True, timeout=15.0)
            if response.status_code != 200:
                return

            html_content = response.text
            
            # 1. Сохраняем в папку RAW оригинал
            city_raw_path = os.path.join(self.raw_dir, city)
            os.makedirs(city_raw_path, exist_ok=True)
            with open(os.path.join(city_raw_path, f"{self._get_safe_filename(url)}.html"), "w", encoding="utf-8") as f:
                f.write(html_content)

            # ПРЕДВАРИТЕЛЬНАЯ ОЧИСТКА HTML
            cleaned_html = self._clean_html_garbage(html_content)

            # 2. Сохраняем в папку PROCESSED
            # ОБХОД COOKIE ФАЙЛОВ
            # Настройка trafilatura для более глубокого поиска контента
            clean_text = trafilatura.extract(
                cleaned_html, 
                output_format='markdown', 
                include_tables=True,
                include_comments=False,
                no_fallback=False # Пробовать другие методы, если основной не сработал
            )
            
            if clean_text:
                final_content = self._clean_content(clean_text)
                
                # Если текст слишком короткий (вероятно, ошибка парсинга), пробуем взять всё тело
                if len(final_content) < 150:
                     clean_text_alt = trafilatura.extract(cleaned_html, output_format='markdown', favor_recall=True)
                     final_content = self._clean_content(clean_text_alt) if clean_text_alt else final_content

                city_proc_path = os.path.join(self.processed_dir, city)
                os.makedirs(city_proc_path, exist_ok=True)
                
                result = {
                    "url": url,
                    "city": city,
                    "category": category,
                    "content": final_content
                }
                
                with open(os.path.join(city_proc_path, f"{category}_{self._get_safe_filename(url)}.json"), "w", encoding="utf-8") as f:
                    json.dump(result, f, ensure_ascii=False, indent=4)

            # 3. Рекурсия (только по внутренним ссылкам)
            if depth < self.max_depth:
                soup = BeautifulSoup(html_content, "html.parser")
                for a in soup.find_all("a", href=True):
                    full_url = urljoin(url, a['href']).split('#')[0].rstrip('/')
                    if urlparse(full_url).netloc == base_domain:
                        self.parse(full_url, city, category, depth + 1)

        except Exception as e:
            print(f"Ошибка {url}: {e}")

    def run(self, config_filename="data_links.json"):
        config_path = os.path.join(self.base_dir, config_filename)
        with open(config_path, 'r', encoding='utf-8') as f:
            config = json.load(f)
            
        for city, sites in config.items():
            for site in sites:
                print(f"\n--- Город: {city}, Сайт: {site['name']} ---")
                self.parse(site['url'], city, site['category'])

if __name__ == "__main__":
    parser = RecursiveCityParser(max_depth=1)
    parser.run()