# itplaneta_mobile
### Мобильное приложение "AI Городской помощник"

##  О проекте

**AI Городской помощник** - это мобильное приложение для жителей города, которое помогает получать информацию о городских услугах, документах, мероприятиях, транспорте и других аспектах городской жизни с использованием искусственного интеллекта.

##  Основные функции приложения

1. **Авторизация и регистрация** пользователей
2. **Личный кабинет** с профилем и статистикой
3. **AI чат-бот** для ответов на вопросы о городе
4. **Система достижений** за активность
5. **Парсер данных** с городских порталов
6. **Темная/светлая тема**

   
##  Участники команды "КиберМыши"

 **Олег** - Team Lead / Fullstack Developer 
 **Настя** - Frontend Developer / UI/UX Designer 
 **Кира** - Backend Developer  
 **Аня** - Frontend Developer 

## Ссылки на гитхаб
```
Frontend
https://github.com/W0LIF/itplaneta_mobile 
Backend развернут в онлайне на Railway
https://github.com/W0LIF/backendsql
```

## Технологии и версии

### **Flutter & Dart**
```
Flutter SDK: 3.41.2
Dart SDK: 3.11.0
```

### **Платформы**
- **Android**: minSdkVersion 21, targetSdkVersion 34
- **iOS**: deployment target 12.0
- **Web**: Chrome, Edge
- **Windows**: Windows 10/11

### **Основные зависимости**
```yaml
dependencies:
  flutter:
    sdk: flutter
  http: ^1.1.0
  provider: ^6.1.1
  shared_preferences: ^2.2.2
  image_picker: ^1.0.5
  yandex_mapkit: ^4.2.1
  url_launcher: ^6.3.2
```

##  Инструкция по сборке и компиляции
### **Предварительные требования**
#### Для всех платформ:
1. **Установите Flutter SDK** (версия 3.41.2 или выше)
   ```bash
   # Проверьте версию Flutter
   flutter --version
   ```
2. **Настройте переменные окружения**
   - Добавьте Flutter в PATH: `C:\flutter\bin` (Windows)
   - Проверьте установку: `flutter doctor`

### **Клонирование репозитория**
```bash
git clone https://github.com/W0LIF/itplaneta_mobile.git
cd itplaneta_mobile
```
### **Установка зависимостей**
```bash
flutter pub get
```
### **Настройка для разных платформ**

####  **Android**
```bash
# Откройте проект в Android Studio
# Или соберите APK:
flutter build apk --release
# APK будет в: build/app/outputs/flutter-apk/app-release.apk
```

####  **iOS** (требуется macOS)
```bash
# Установите CocoaPods
sudo gem install cocoapods

# Перейдите в папку iOS и установите поды
cd ios
pod install
cd ..

# Соберите приложение
flutter build ios --release
```

####  **Windows**
```bash
# Включите режим разработчика в Windows
# Настройки → Конфиденциальность и безопасность → Для разработчиков → Включить режим разработчика

flutter build windows --release
# Исполняемый файл будет в: build/windows/x64/runner/Release/
```

####  **Web**
```bash
flutter build web --release
# Результат в: build/web/
```

### **Запуск приложения**

#### Режим разработки:
```bash
# Запуск на всех доступных устройствах
flutter run

# Запуск на конкретной платформе
flutter run -d chrome        # Web
flutter run -d windows       # Windows
flutter run -d android       # Android (подключенное устройство или эмулятор)
```
### **тестовые данные для входа**
**Почта: test@gmail.com**
**Пароль: test1234**

