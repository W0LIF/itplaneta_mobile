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
        # Список слов в URL, которые мы игнорируем (мусорные ссылки)
        self.trash_url_parts = [
            'about', 'antikorrupcionnaya', 'vakansii', 'news', 'novosti',
            'personal-data', 'feedback', 'remember', 'auth', 'search',
            'vacancy', 'vacancies', 'press', 'media', 'blog', 'forum',
            'comment', 'register', 'login', 'logout', 'profile', 'user',
            'account', 'cart', 'basket', 'checkout', 'payment', 'delivery',
            'telephone', 'fax', 'email', 'contact', 'callback', 'support',
            'help', 'faq', 'questions', 'answers', 'reviews', 'feedback'
        ]
        # Расширения файлов для игнорирования
        self.ignore_extensions = [
            '.png', '.jpg', '.jpeg', '.gif', '.bmp', '.svg', '.webp', '.ico',
            '.pdf', '.doc', '.docx', '.xls', '.xlsx', '.ppt', '.pptx',
            '.zip', '.rar', '.7z', '.tar', '.gz', '.mp3', '.mp4', '.avi',
            '.mov', '.wmv', '.flv', '.webm', '.css', '.js', '.xml'
        ]

    def _is_valid_url(self, url, base_domain=None):
        """Проверяет, не является ли URL мусорным"""
        try:
            parsed = urlparse(url)
            url_lower = url.lower()
            
            # Проверка домена если указан
            if base_domain and parsed.netloc and parsed.netloc != base_domain:
                return False
            
            # Проверка на мусорные части URL
            if any(part in url_lower for part in self.trash_url_parts):
                return False
            
            # Проверка на расширения файлов
            if any(url_lower.endswith(ext) for ext in self.ignore_extensions):
                return False
            
            # Игнорируем якоря и параметры
            if '#' in url:
                return False
            
            # Игнорируем слишком длинные URL (обычно это мусор)
            if len(url) > 200:
                return False
            
            # Проверка на пустые или служебные ссылки
            if parsed.path in ['', '/', '//'] or parsed.path in ['/index.html', '/index.php', '/index']:
                return False
            
            # Проверка на наличие цифровых идентификаторов (иногда это мусор)
            path_parts = parsed.path.split('/')
            digit_count = sum(1 for part in path_parts if part.isdigit())
            if digit_count > len(path_parts) / 2:  # Если больше половины частей - цифры
                return False
            
            return True
            
        except Exception:
            return False

    def _clean_content(self, soup, selectors=None):
        """Очищает контент от мусора и возвращает чистый текст"""
        if selectors:
            for selector in selectors:
                element = soup.select_one(selector)
                if element:
                    # Удаляем мусорные элементы внутри
                    for trash in element(['script', 'style', 'nav', 'header', 'footer', 'aside',
                                         'noscript', 'iframe', 'meta', 'link', 'button']):
                        trash.decompose()
                    
                    text = element.get_text(separator=' ', strip=True)
                    
                    # Дополнительная очистка
                    lines = [line.strip() for line in text.split('\n') if line.strip()]
                    text = ' '.join(lines)
                    
                    # Убираем множественные пробелы
                    text = ' '.join(text.split())
                    
                    return text
        
        # Если селекторы не сработали, пробуем основные контейнеры
        for container in ['main', 'article', '.content', '#content', '.text']:
            element = soup.select_one(container)
            if element:
                for trash in element(['script', 'style', 'nav', 'header', 'footer']):
                    trash.decompose()
                return element.get_text(separator=' ', strip=True)
        
        return None

    def _make_request_with_retry(self, url, max_retries=3):
        """Выполняет запрос с повторными попытками"""
        for attempt in range(max_retries):
            try:
                response = requests.get(url, headers=self.headers, timeout=30)
                if response.status_code == 200:
                    return response
                elif response.status_code == 404:
                    return None  # Страница не найдена - не повторяем
                else:
                    print(f"Ошибка {response.status_code} (попытка {attempt + 1}/{max_retries})")
            except requests.exceptions.Timeout:
                print(f"Таймаут запроса (попытка {attempt + 1}/{max_retries})")
            except requests.exceptions.RequestException as e:
                print(f"Ошибка запроса: {e} (попытка {attempt + 1}/{max_retries})")
            
            if attempt < max_retries - 1:
                time.sleep(2 ** attempt)  # Экспоненциальная задержка
        
        return None

    def _parse_useful_links(self, url):
        """Парсит полезные ссылки consultant"""
        try:
            response = self._make_request_with_retry(url)
            if not response or response.status_code != 200:
                return []
        
            soup = BeautifulSoup(response.text, 'html.parser')
            sections = []
        
            section_elements = soup.select('.useful-links__section')

            for section in section_elements:
                section_data = {}
            
                header = section.select_one('.useful-links__header')
                if header:
                    section_data['section_title'] = header.get_text(strip=True)
            
                links = []
                link_elements = section.select('.useful-links__list_dashed a')
            
                for link in link_elements:
                    href = link.get('href', '')
                    if not href or self._is_valid_url(urljoin(url, href)):
                        continue
                        
                    link_data = {
                        'title': link.get_text(strip=True),
                        'link': urljoin(url, href),
                        'description': ''
                    }
                
                    parent_li = link.find_parent('li')
                    if parent_li:
                        full_text = parent_li.get_text(strip=True)
                        link_text = link.get_text(strip=True)
                        if full_text.startswith(link_text):
                            description = full_text[len(link_text):].strip()
                            if description and not description.startswith('('):
                                link_data['description'] = description
                
                    links.append(link_data)
            
                additional_links = section.select('.useful-links__list_small-margin a')
                for link in additional_links:
                    href = link.get('href', '')
                    if not href or self._is_valid_url(urljoin(url, href)):
                        continue
                        
                    link_data = {
                        'title': link.get_text(strip=True),
                        'link': urljoin(url, href),
                        'description': 'additional_link'
                    }
                    links.append(link_data)
            
                section_data['links'] = links
            
                if links:
                    sections.append(section_data)
        
            return sections
        
        except Exception as e:
            print(f"Ошибка при парсинге полезных ссылок: {e}")
            return []
    
    def parse_site(self, config):
        """Основной метод парсинга по конфигурации"""
        url = config['url']
        list_selectors = config['list_selectors']
        content_selectors = config.get('content_selectors', [])
        output_prefix = config['output_prefix']
        
        # Определяем базовый домен для фильтрации
        base_domain = urlparse(url).netloc

        # Специальная обработка для полезных ссылок consultant
        if output_prefix == 'consultant_useful_links':
            sections = self._parse_useful_links(url)
            self._save_results(sections, output_prefix)
            return sections
    
        # Парсим список элементов
        items = self._parse_list(url, list_selectors, base_domain)
    
        # Если нужно парсить контент - парсим каждый элемент
        if content_selectors and items:
            detailed_items = []
            for i, item in enumerate(items):
                if 'link' in item and item['link'] and self._is_valid_url(item['link'], base_domain):
                    print(f"Парсим контент элемента {i+1}/{len(items)}: {item['link']}")
                    
                    # Проверяем, не мусорная ли ссылка
                    if self._is_valid_url(item['link'], base_domain):
                        content = self._parse_content(item['link'], content_selectors)
                        if content and len(content) > 100:  # Сохраняем только если контент не пустой
                            item['content'] = content
                        else:
                            print(f"  Контент слишком короткий или пустой")
                    else:
                        print(f"  Пропускаем мусорную ссылку: {item['link']}")
                    
                    detailed_items.append(item)
                    time.sleep(1)
                else:
                    detailed_items.append(item)
            items = detailed_items
    
        # Сохраняем результаты только если есть данные
        if items:
            self._save_results(items, output_prefix)
        
        return items
    
    def _parse_list(self, url, selectors, base_domain=None):
        """Парсит список элементов с главной страницы"""
        try:
            print(f"Загружаем страницу: {url}")
            response = self._make_request_with_retry(url)
            if not response or response.status_code != 200:
                return []
            
            soup = BeautifulSoup(response.text, 'html.parser')
            
            for selector_config in selectors:
                selector = selector_config['selector']
                elements = soup.select(selector)
                if elements:
                    print(f"Найдено {len(elements)} элементов с селектором: {selector}")
                    items = []
                    for element in elements:
                        item_data = {}
                        
                        for field, field_selector in selector_config['fields'].items():
                            try:
                                if isinstance(field_selector, str) and '@' in field_selector:
                                    if field_selector.startswith('@'):
                                        attr_name = field_selector[1:]
                                        value = element.get(attr_name, '')
                                        item_data[field] = value.strip() if value else ''
                                    else:
                                        sel, attr_name = field_selector.split('@', 1)
                                        target_element = element.select_one(sel)
                                        if target_element:
                                            value = target_element.get(attr_name, '')
                                            item_data[field] = value.strip() if value else ''
                                        else:
                                            item_data[field] = ''
                                else:
                                    if field_selector == '':
                                        value = element.get_text(strip=True)
                                        item_data[field] = value
                                    else:
                                        target_element = element.select_one(field_selector)
                                        if target_element:
                                            value = target_element.get_text(strip=True)
                                            item_data[field] = value
                                        else:
                                            item_data[field] = ''
                            except Exception as e:
                                print(f"Ошибка при извлечении поля {field}: {e}")
                                item_data[field] = ''
                        
                        # Обрабатываем относительные ссылки
                        if 'link' in item_data and item_data['link']:
                            if not item_data['link'].startswith('http'):
                                item_data['link'] = urljoin(url, item_data['link'])
                            
                            # Фильтруем мусорные ссылки
                            if not self._is_valid_url(item_data['link'], base_domain):
                                print(f"Пропущена мусорная ссылка: {item_data['link']}")
                                continue
                        
                        # Проверяем наличие минимальных данных
                        if item_data.get('title') and item_data.get('link'):
                            items.append(item_data)
                        else:
                            print(f"Пропущен элемент - нет title или link")
                    
                    if items:
                        return items
                    else:
                        print(f"Элементы найдены, но все отфильтрованы")
            
            return []
            
        except Exception as e:
            print(f"Ошибка при парсинге списка: {e}")
            return []
    
    def _parse_content(self, url, selectors):
        """Парсит контент с внутренней страницы"""
        try:
            response = self._make_request_with_retry(url)
            if not response or response.status_code != 200:
                return None
            
            soup = BeautifulSoup(response.text, 'html.parser')
            
            # Используем очистку контента
            content = self._clean_content(soup, selectors)
            
            if content and len(content) > 100:  # Минимальный порог длины
                return content[:20000]
            
            return None
            
        except Exception as e:
            print(f"Ошибка при загрузке контента: {str(e)}")
            return None
    
    def _save_results(self, items, prefix):
        """Сохраняет результаты только в JSON"""
        if not items:
            print(f"Нет данных для сохранения с префиксом {prefix}")
            return
        
        # Сохраняем только в JSON
        json_filename = f"data/{prefix}.json"
        
        # Создаем папку, если её нет
        os.makedirs(os.path.dirname(json_filename), exist_ok=True)
        
        # Сохраняем в JSON
        with open(json_filename, 'w', encoding='utf-8') as f:
            json.dump(items, f, ensure_ascii=False, indent=2)
        
        print(f"Сохранено {len(items)} элементов в {json_filename}")

# Конфигурации для разных сайтов
CONFIGURATIONS = {
    'gu_spb_mfc_services': {
        'url': 'https://gu.spb.ru/mfc/services/individual/',
        'output_prefix': 'gu_spb_mfc_services',
        'list_selectors': [
            {
                'selector': '.ambient__link-ctrl._theme-mfc',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': 'a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            '.wrapper-base',
            'main'
        ]
    },
    
    'gov_spb_social': {
        'url': 'https://www.gov.spb.ru/gov/otrasl/trud/socialnye-voprosy/',
        'output_prefix': 'gov_spb_social_issues',
        'list_selectors': [
            {
                'selector': '.block.content .unstyled-list a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.col-lg-4 .unstyled-list a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.block.content',
            '.content-block',
            'main'
        ]
    },
    
    'gov_spb_helper_culture': {
        'url': 'https://www.gov.spb.ru/helper/culture/',
        'output_prefix': 'gov_spb_helper_culture',
        'list_selectors': [
            {
                'selector': '.sidemenu__item a.sidemenu__link',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.block.content a[href^="/helper/"]',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.block.content',
            '.content-block',
            'main'
        ]
    }
}

def main():
    parser = UniversalParser()
    
    # Парсим все сайты из конфигурации
    for site_name, config in CONFIGURATIONS.items():
        print(f"\n{'='*60}")
        print(f"Парсим сайт: {site_name}")
        print(f"URL: {config['url']}")
        print(f"{'='*60}")
        
        try:
            items = parser.parse_site(config)
            print(f"✓ Итог: получено {len(items)} элементов")
        except Exception as e:
            print(f"✗ КРИТИЧЕСКАЯ ОШИБКА при парсинге {site_name}: {e}")
        
        time.sleep(3)  # Пауза между сайтами
    
    print("\nПарсинг всех сайтов завершен")

if __name__ == "__main__":
    main()