#!/usr/bin/env python
# -*- coding: utf-8 -*-

import time
from universal_parser import UniversalParser
from config_sites import CONFIGURATIONS

def parse_mfc_all_pages(parser, city='piter'):
    """Парсит все страницы MFC услуг"""
    all_items = []
    config = CONFIGURATIONS['gu_spb_mfc_services_pages']
    
    print(f"\n{'='*60}")
    print(f"Парсинг всех страниц MFC услуг (1-35)")
    print(f"{'='*60}")
    
    for page_num in range(config['start_page'], config['end_page'] + 1):
        print(f"\n--- Страница {page_num}/{config['end_page']} ---")
        
        page_config = {
            'url': f"{config['url']}{page_num}",
            'output_prefix': f"{config['output_prefix']}_{page_num}",
            'list_selectors': config['list_selectors'],
            'content_selectors': config['content_selectors']
        }
        
        try:
            items = parser.parse_site(page_config, city=city)
            for item in items:
                item['source_page'] = page_num
            all_items.extend(items)
            print(f"✓ Страница {page_num}: {len(items)} элементов")
        except Exception as e:
            print(f"✗ Ошибка на странице {page_num}: {e}")
        
        time.sleep(2)
    
    # Сохраняем все страницы в один файл
    if all_items:
        json_filename = f"backend/data/{city}/gu_spb_mfc_services_ALL.json"
        os.makedirs(os.path.dirname(json_filename), exist_ok=True)
        
        with open(json_filename, 'w', encoding='utf-8') as f:
            json.dump(all_items, f, ensure_ascii=False, indent=2)
        
        print(f"\n✅ Всего спарсено MFC страниц: {len(all_items)}")
        print(f"✅ Общий файл: {json_filename}")
    
    return all_items

def main():
    print("="*60)
    print("ЗАПУСК ПАРСЕРА ДЛЯ САНКТ-ПЕТЕРБУРГА")
    print("="*60)
    
    parser = UniversalParser()
    city = 'piter'  # Фиксированный город
    
    # Парсим все сайты из конфигурации
    total_sites = 0
    total_items = 0
    
    for site_name, config in CONFIGURATIONS.items():
        # Пропускаем специальные конфигурации
        if site_name == 'gu_spb_mfc_services_pages':
            continue
            
        print(f"\n{'#'*60}")
        print(f"Сайт: {site_name}")
        print(f"{'#'*60}")
        
        try:
            items = parser.parse_site(config, city=city)
            total_sites += 1
            total_items += len(items)
            print(f"✓ Получено элементов: {len(items)}")
        except Exception as e:
            print(f"✗ ОШИБКА: {e}")
        
        time.sleep(3)
    
    # Парсим все страницы MFC услуг
    print(f"\n{'#'*60}")
    print("Парсинг всех страниц MFC услуг")
    print(f"{'#'*60}")
    
    try:
        mfc_items = parse_mfc_all_pages(parser, city)
        total_sites += 1
        total_items += len(mfc_items)
    except Exception as e:
        print(f"✗ Ошибка при парсинге MFC страниц: {e}")
    
    print(f"\n{'='*60}")
    print(f"ПАРСИНГ ЗАВЕРШЕН")
    print(f"Обработано сайтов: {total_sites}")
    print(f"Всего элементов: {total_items}")
    print(f"Данные сохранены в: backend/data/{city}/")
    print(f"{'='*60}")

if __name__ == "__main__":
    import os
    import json
    main()