# Конфигурации для разных сайтов
CONFIGURATIONS = {
    # ГУ СПб - База знаний по страницам
    'gu_spb_knowledge1': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=1',
        'output_prefix': 'gu_spb_knowledge1',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.element-card .title-usual a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base', 
            '.box._mode-usual',
            'main'
        ]
    },
    
    'gu_spb_knowledge2': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=2',
        'output_prefix': 'gu_spb_knowledge2',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge3': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=3',
        'output_prefix': 'gu_spb_knowledge3',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge4': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=4',
        'output_prefix': 'gu_spb_knowledge4',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge5': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=5',
        'output_prefix': 'gu_spb_knowledge5',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge6': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=6',
        'output_prefix': 'gu_spb_knowledge6',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge7': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=7',
        'output_prefix': 'gu_spb_knowledge7',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge8': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=8',
        'output_prefix': 'gu_spb_knowledge8',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge9': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=9',
        'output_prefix': 'gu_spb_knowledge9',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge10': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=10',
        'output_prefix': 'gu_spb_knowledge10',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge11': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=11',
        'output_prefix': 'gu_spb_knowledge11',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge12': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=12',
        'output_prefix': 'gu_spb_knowledge12',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge13': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=13',
        'output_prefix': 'gu_spb_knowledge13',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge14': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=14',
        'output_prefix': 'gu_spb_knowledge14',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge15': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=15',
        'output_prefix': 'gu_spb_knowledge15',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge16': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=16',
        'output_prefix': 'gu_spb_knowledge16',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge17': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=17',
        'output_prefix': 'gu_spb_knowledge17',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge18': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=18',
        'output_prefix': 'gu_spb_knowledge18',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge19': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=19',
        'output_prefix': 'gu_spb_knowledge19',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge20': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=20',
        'output_prefix': 'gu_spb_knowledge20',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    'gu_spb_knowledge21': {
        'url': 'https://gu.spb.ru/knowledge-base/?PAGEN_1=21',
        'output_prefix': 'gu_spb_knowledge21',
        'list_selectors': [
            {
                'selector': 'div.element-card a.ambient__link-ctrl',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.text-container',
            '.paragraph-base',
            'main'
        ]
    },
    
    # ГУ СПб - МФЦ жизненные ситуации
    'gu_spb_mfc': {
        'url': 'https://gu.spb.ru/mfc/life_situations/',
        'output_prefix': 'gu_spb_mfc',
        'list_selectors': [
            {
                'selector': 'div.life-situation-item a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.life-situation-item a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.content-block',
            '.text-container',
            'main'
        ]
    },
    
    # ГУ СПб - МФЦ услуги для граждан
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
            'main'
        ]
    },
    
    # ГУ СПб - МФЦ услуги страницы 1-35
    'gu_spb_mfc_services_pages': {
        'url': 'https://gu.spb.ru/mfc/services/individual/?PAGEN_1=',
        'output_prefix': 'gu_spb_mfc_services_page',
        'multiple_pages': True,
        'start_page': 1,
        'end_page': 35,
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
            'main'
        ]
    },
    
    # Правительство СПб - Помощник
    'gov_spb_helper': {
        'url': 'https://www.gov.spb.ru/helper/',
        'output_prefix': 'gov_spb_helper',
        'list_selectors': [
            {
                'selector': '.col-lg-4 h2 a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.unstyled-list a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.content-block',
            '.text-block',
            'main'
        ]
    },
    
    # Правительство СПб - Социальные вопросы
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
    
    # Правительство СПб - Культура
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
    },
    
    # КонсультантПлюс
    'consultant': {
        'url': 'https://www.consultant.ru/',
        'output_prefix': 'consultant',
        'list_selectors': [
            {
                'selector': 'a[href*="/document/"]',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            },
            {
                'selector': '.news-item a',
                'fields': {
                    'title': '',
                    'link': '@href'
                }
            }
        ],
        'content_selectors': [
            '.document-page',
            '.text',
            'main'
        ]
    }
}