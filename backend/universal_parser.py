import requests
from bs4 import BeautifulSoup
import json
import time
import os
import re
import hashlib
from urllib.parse import urljoin, urlparse

class UniversalParser:
    def __init__(self):
        self.headers = {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
        }
        self.visited_urls = set()
        self.items_count = 0 

    def _make_request_with_retry(self, url, max_retries=3):
        for attempt in range(max_retries):
            try:
                response = requests.get(url, headers=self.headers, timeout=30)
                if response.status_code == 200:
                    return response
            except Exception as e:
                print(f"  Ошибка запроса {url}: {e}")
            time.sleep(1)
        return None

    def _should_parse_url(self, url, config):
        parsed = urlparse(url)
        if 'allowed_domains' in config:
            if not any(domain in parsed.netloc for domain in config['allowed_domains']):
                return False
        
        path = parsed.path
        if 'url_patterns' in config:
            if not any(re.search(p, path) for p in config['url_patterns']):
                return False
        if 'ignore_patterns' in config:
            if any(re.search(p, path) for p in config['ignore_patterns']):
                return False
        return True

    def _extract_content(self, soup, config):
        """Улучшенное извлечение контента с учетом структуры Tilda"""
        content = {}
        min_length = config.get('min_content_length', 100)
        
        # Специальная обработка для карточек Tilda (t336, t334)
        cards = []
        
        # Собираем все карточки с описаниями
        for card_selector in ['.t336__block', '.t334__col']:
            for card in soup.select(card_selector):
                title_elem = card.select_one('.t336__title, .t334__title')
                text_elem = card.select_one('.t336__text, .t334__text')
                link_elem = card.select_one('a')
                
                if title_elem or text_elem:
                    card_text = ''
                    if title_elem:
                        card_text += title_elem.get_text(strip=True) + '\n'
                    if text_elem:
                        card_text += text_elem.get_text(strip=True)
                    
                    if len(card_text) > min_length:
                        cards.append(card_text)
        
        if cards:
            content['main_content'] = '\n\n---\n\n'.join(cards)[:100000]
            content['cards_count'] = len(cards)
            print(f"  [DEBUG] Найдено {len(cards)} карточек с описаниями")
            return content
        
        # Если нет карточек, ищем обычный контент
        for selector in config.get('content_selectors', []):
            try:
                elements = soup.select(selector)
                if elements:
                    all_text = []
                    for element in elements:
                        # Удаляем скрипты, стили, навигацию
                        for tag in element.select('script, style, nav, header, footer, .t282, .t228, .t190, .t381'):
                            tag.decompose()
                        
                        text = element.get_text(" ", strip=True)
                        if len(text) > min_length:
                            all_text.append(text)
                    
                    if all_text:
                        content['main_content'] = '\n\n'.join(all_text)[:100000]
                        print(f"  [DEBUG] Найден контент по селектору '{selector}': {sum(len(t) for t in all_text)} символов")
                        return content
            except Exception as e:
                continue
        
        return content

    def _save_item_to_file(self, item, config, city):
        """Сохраняет каждый результат в ОТДЕЛЬНЫЙ JSON файл"""
        base_dir = f"data/{city}"
        os.makedirs(base_dir, exist_ok=True)
        
        # Создаем уникальное имя на основе URL (хэш) + кусочек заголовка
        url_id = hashlib.md5(item['url'].encode()).hexdigest()[:8]
        # Очищаем заголовок для имени файла
        clean_title = re.sub(r'[^\w\s-]', '', item['title'])[:20].strip().replace(' ', '_')
        
        filename = os.path.join(base_dir, f"{config['output_prefix']}_{clean_title}_{url_id}.json")
        
        try:
            with open(filename, 'w', encoding='utf-8') as f:
                json.dump(item, f, ensure_ascii=False, indent=2)
            self.items_count += 1
            print(f"  [SAVE] ✓ Сохранено: {filename}")
        except Exception as e:
            print(f"  [ERROR] Не удалось сохранить файл: {e}")

    def parse_site_recursive(self, url, config, city='piter', depth=0):
        if depth > config.get('max_depth', 2) or url in self.visited_urls:
            return
        
        self.visited_urls.add(url)
        print(f"{'  ' * depth}[Глубина {depth}] Анализ: {url}")
        
        response = self._make_request_with_retry(url)
        if not response:
            return
        
        soup = BeautifulSoup(response.text, 'html.parser')
        content = self._extract_content(soup, config)
        
        if content:
            title_elem = soup.select_one('h1') or soup.select_one('title')
            title = title_elem.get_text(strip=True) if title_elem else url
            
            item = {
                'url': url,
                'title': title,
                'city': city,
                'site': config.get('output_prefix', 'unknown'),
                'timestamp': time.strftime("%Y-%m-%d %H:%M:%S"),
                'main_content': content.get('main_content', '')
            }
            
            self._save_item_to_file(item, config, city)

        if depth < config.get('max_depth', 2):
            links = set()
            for sel in config.get('list_selectors', []):
                for element in soup.select(sel['selector']):
                    href = element.get('href') if element.name == 'a' else (element.find('a').get('href') if element.find('a') else None)
                    if href:
                        full_url = urljoin(url, href)
                        if self._should_parse_url(full_url, config):
                            links.add(full_url)
            
            for link in links:
                time.sleep(0.3)
                self.parse_site_recursive(link, config, city, depth + 1)

    def parse_site(self, config, city='piter'):
        self.visited_urls.clear()
        self.items_count = 0
        
        if config.get('recursive', False):
            start_urls = config.get('start_urls', [config['url']])
            for start_url in start_urls:
                self.parse_site_recursive(start_url, config, city)
            # Возвращаем список-пустышку длиной в количество найденных элементов для статистики
            return [None] * self.items_count 
        else:
            response = self._make_request_with_retry(config['url'])
            if response:
                soup = BeautifulSoup(response.text, 'html.parser')
                content = self._extract_content(soup, config)
                if content:
                    item = {'url': config['url'], 'title': config['output_prefix'], 'city': city, 
                            'site': config['output_prefix'], 'timestamp': time.strftime("%Y-%m-%d %H:%M:%S"),
                            'main_content': content.get('main_content', '')}
                    self._save_item_to_file(item, config, city)
                    return [item]
            return []