# Evently · Команда для вашего события

На одной площадке заказчик собирает команду для события, а специалисты рассказывают о своей работе. Здесь можно найти ведущего, фотографа, диджея или хостес, сравнить предложения и оценить бюджет.

[Сценарий защиты и разбор кода](DEFENSE.md) · [Задание Narxoz](https://canvas.narxoz.kz/courses/7447/assignments/173503) · [Источники фото](docs/PHOTOS.md)

![Каталог Evently](docs/catalog.png)

## Как попробовать

1. Введите «свадьбы Алматы», выберите профессию, задайте бюджет и посмотрите доступные варианты. Для сброса нажмите логотип.
2. Откройте анкету. Листайте портфолио и сохраните специалиста сердечком. «Составить запрос» формирует сообщение с форматом, датой и количеством гостей. Отправку в мессенджере выполняет пользователь.
3. Перейдите в «Оборудование», дождитесь загрузки с DummyJSON и выберите аксессуар. В «Подборке» можно скопировать смету с отдельными суммами в тенге и долларах.
4. В настройках смените тему, сохраните личную заметку и перезапустите приложение.
5. Выберите «Я специалист» и заполните анкету. Она появится первой в каталоге. В «Моей анкете» можно изменить или удалить её.

В приложении 12 вымышленных анкет в трёх городах. Имена, опыт, цены и рейтинги демонстрационные. Фотографии иллюстрируют услуги. Приложение не оформляет бронирование и не принимает платежи. Данные новой анкеты в стандартной сборке остаются на устройстве. Для общего каталога см. ниже.

<p>
  <img src="docs/phone.png" width="23%" alt="Поиск специалистов">
  <img src="docs/detail.png" width="23%" alt="Карточка ведущего">
  <img src="docs/saved.png" width="23%" alt="Расчёт бюджета">
  <img src="docs/dark.png" width="23%" alt="Тёмная тема">
</p>

## Запуск в Android Studio

Сборка проверялась с Flutter 3.50.3, Dart 3.14.3, Android SDK 36 и JDK 21. Для сборки из исходников нужен Dart от 3.14.0 до 4.0.0. При наличии готового APK его можно перетащить на включённый эмулятор x86_64 без установки Flutter. После установки откройте **Evently**, идентификатор пакета `kz.narxoz.evently`.

Для разработки откройте в Android Studio именно папку с `pubspec.yaml`, включите плагины Flutter и Dart и выберите эмулятор в Device Manager. Запустите `lib/main.dart` или выполните в терминале из корня проекта

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run
```

Для iOS 15+ используйте Mac с Xcode. В симуляторе выберите устройство и выполните flutter run. На физическом iPhone укажите свою команду подписания в Runner. Идентификатор пакета на обеих платформах — kz.narxoz.evently.

Для получения отдельных APK под эмулятор x86_64 и телефон arm64 выполните

```sh
flutter build apk --release --target-platform android-arm64,android-x64 --split-per-abi
```

Архивы APK появятся в `build/app/outputs/flutter-apk/`. Для учебной установки используется отладочная подпись. В Google Play понадобится собственный ключ.

## Веб-версия и общие анкеты

Для быстрого локального запуска выполните `flutter run -d chrome`. По умолчанию карточка специалиста хранится на текущем устройстве. Для обмена анкетами между клиентами используйте встроенный в проект сервер на Python 3.10+ с SQLite.

```sh
flutter build web --no-web-resources-cdn --dart-define=PROFILE_API=/api/profiles
python3 server/evently.py
```

Откройте http://localhost:3000 в двух разных браузерах. В первом нажмите «Я специалист», заполните форму и опубликуйте анкету. Во втором обновите каталог. Для общего доступа с телефона укажите при сборке мобильного приложения полный HTTPS-адрес сервера в параметре `--dart-define=PROFILE_API=https://example.org/api/profiles`, заменив домен на свой. Для веб-хранилища нужен HTTPS или localhost.

В сборке без параметра PROFILE_API для теста на том же компьютере можно использовать http://127.0.0.1:3000/?directory=1 при запущенном сервере. По умолчанию сервер слушает только 127.0.0.1. Запуск демоверсии не публикует данные в интернете.

Сервер сохраняет данные в profiles.sqlite3. Задать другой файл и порт можно переменными EVENTLY_DB и PORT. Анкеты и контакты доступны всем клиентам этого сервера. Для демонстрации используйте вымышленные данные. Менять анкету можно с исходного устройства по ключу из защищённого хранилища. Снимки в чужих подборках остаются после изменения исходной карточки. Для публичной эксплуатации потребуются учётные записи, восстановление доступа и модерация.

## Устройство проекта

| Область | Реализация |
| --- | --- |
| Данные | [Product](lib/models/product.dart) разбирает числовые цены и сохраняет снимки. [services.dart](lib/data/services.dart) содержит локальные услуги в тенге. |
| Сеть | [CatalogApi](lib/services/catalog_api.dart) использует http.Client, UTF-8, таймаут 12 секунд, проверку статуса и структуры JSON. [ProfileApi](lib/services/profile_api.dart) подключает сервер анкет. |
| Состояние | [EventlyStore](lib/providers/evently_store.dart) объединяет запросы и уведомляет подписчиков Provider. Карта закладок исключает дубликаты. |
| Интерфейс | [Shell](lib/screens/shell.dart) хранит вкладки в IndexedStack. Navigator открывает карточку и анкету. [Catalog](lib/screens/catalog.dart) сочетает фильтры с поиском через 300 мс и поддерживает обновление жестом. |
| Адаптивность | [ProductGrid](lib/widgets/products.dart) выбирает от одной до четырёх колонок. [Gallery](lib/widgets/gallery.dart) поддерживает жесты и кнопки. |
| Хранение | [main.dart](lib/main.dart) читает тему и подборку до запуска интерфейса. [LocalStorage](lib/services/local_storage.dart) использует SharedPreferencesAsync для темы и JSON, flutter_secure_storage для личной заметки и ключа анкеты. |
| Нативная часть | AndroidManifest.xml и Info.plist регистрируют narxoz. Встроенный обработчик ссылок Flutter отключён для app_links. Значок и заставка генерируются из assets по pubspec.yaml. |

[Запрос к DummyJSON](https://dummyjson.com/products/category/mobile-accessories?limit=0&select=id,title,description,price,thumbnail,rating) возвращает аксессуары. Выбраны ID 99, 101, 103, 109, 110, 111 и 112. Цены оборудования остаются в долларах. При ошибке доступны локальные карточки и кнопка повтора.

## Проверки

```sh
flutter analyze
flutter test
python3 server/test_directory.py
```

Сохраните ведущего и Monopod, включите тёмную тему, напишите заметку и дождитесь подтверждения. Выключите сеть. Остановите приложение, откройте его вручную и проверьте тему, заметку, обе записи и текст карточки оборудования. При отсутствии сети вместо картинки товара может появиться значок. Для проверки ссылки на холодном старте повторите остановку перед открытием URI.

```sh
adb shell am force-stop kz.narxoz.evently
adb shell am start -W -a android.intent.action.VIEW -d 'narxoz://store/product/1001' kz.narxoz.evently
adb shell am start -W -a android.intent.action.VIEW -d 'narxoz://store/product/109' kz.narxoz.evently
xcrun simctl openurl booted 'narxoz://store/product/1001'
xcrun simctl openurl booted 'narxoz://store/product/109'
```

## Ресурсы

[Дополнительные фотографии и условия использования](docs/PHOTOS.md). В интерфейсе используется шрифт Golos Text с открытой лицензией OFL. Источники исходной коллекции приведены ниже.

Логотип создан для Evently. Исходный вектор находится в design/mark.svg. Фотографии предоставлены Pexels, шрифт Golos Text распространяется по SIL OFL. Предыдущие задания в Git перенесены в папку coursework и исключены из ZIP с исходниками.

- [cover.jpg](https://images.pexels.com/photos/1763075/pexels-photo-1763075.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [host.jpg](https://images.pexels.com/photos/169198/pexels-photo-169198.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [photo.jpg](https://images.pexels.com/photos/3379934/pexels-photo-3379934.jpeg)
- [video.jpg](https://images.pexels.com/photos/3062541/pexels-photo-3062541.jpeg)
- [dj.jpg](https://images.pexels.com/photos/2381596/pexels-photo-2381596.jpeg)
- [stage.jpg](https://images.pexels.com/photos/167491/pexels-photo-167491.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [present.jpg](https://images.pexels.com/photos/164879/pexels-photo-164879.jpeg)
- [model.jpg](https://images.pexels.com/photos/1449791/pexels-photo-1449791.jpeg)
- [social.jpg](https://images.pexels.com/photos/1092671/pexels-photo-1092671.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [welcome.jpg](https://images.pexels.com/photos/2788792/pexels-photo-2788792.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [party.jpg](https://images.pexels.com/photos/1190297/pexels-photo-1190297.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [show.jpg](https://images.pexels.com/photos/1190298/pexels-photo-1190298.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [speech.jpg](https://images.pexels.com/photos/2774556/pexels-photo-2774556.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [lens.jpg](https://images.pexels.com/photos/90946/pexels-photo-90946.jpeg?auto=compress&cs=tinysrgb&w=1200)
- [fonts/Golos.ttf](https://raw.githubusercontent.com/google/fonts/main/ofl/golostext/GolosText%5Bwght%5D.ttf)
- [fonts/OFL.txt](https://raw.githubusercontent.com/google/fonts/main/ofl/golostext/OFL.txt)
