// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get new_connection => 'Нове з`єднання';

  @override
  String get refresh_connection => 'Оновити';

  @override
  String get edit_connection => 'Редагувати з`єднання';

  @override
  String get duplicate_connection => 'Копіювати підключення';

  @override
  String get del_connection => 'Видалити з`єднання';

  @override
  String get close_connection => 'Закрити з`єднання';

  @override
  String get add_new_line => 'Додати новий рядок';

  @override
  String get dump_to_clipboard => 'Копіювати як команду';

  @override
  String get redis_version => 'Версія Redis';

  @override
  String get process_id => 'ID процесу';

  @override
  String get used_memory => 'Використано пам`яті';

  @override
  String get used_memory_peak => 'Максимальний обсяг пам`яті';

  @override
  String get used_memory_lua => 'Використання пам`яті Lua';

  @override
  String get connected_clients => 'Підключено клієнтів';

  @override
  String get total_connections_received => 'Кількість з`єднань';

  @override
  String get total_commands_processed => 'Кількість команд';

  @override
  String get key_statistics => 'Статистика по ключам';

  @override
  String get all_redis_info => 'Вся інформація Redis';

  @override
  String get server => 'Сервер';

  @override
  String get memory => 'Оперативна пам`ять';

  @override
  String get stats => 'Статистика';

  @override
  String get settings => 'Налаштування';

  @override
  String get ui_settings => 'Зовнішній вигляд';

  @override
  String get feature_settings => 'Функція';

  @override
  String get common_settings => 'Генеральний';

  @override
  String get confirm_to_delete_row_data => 'Підтвердити видалення даних рядка?';

  @override
  String get delete_success => 'Успішно видалено';

  @override
  String get delete_failed => 'Видалити не вдалося';

  @override
  String get modify_success => 'Успішно змінено';

  @override
  String get modify_failed => 'Зміни не вдалося';

  @override
  String get add_success => 'Успішно додано';

  @override
  String get add_failed => 'Додати не вдалося';

  @override
  String get value_exists => 'Значення вже існує';

  @override
  String get value_not_exists => 'Значення не існує';

  @override
  String get refresh_success => 'Успішно оновлено';

  @override
  String get click_enter_to_rename =>
      'Натисніть сюди або Enter, щоб перейменувати ключ';

  @override
  String get click_enter_to_ttl =>
      'Натисніть сюди або Enter, щоб змінити час життя ключа TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Підтвердіть видалення $key?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Підтвердити перейменування $oldKey -> $newKey?';
  }

  @override
  String get edit_line => 'Редагувати рядок';

  @override
  String get auto_refresh => 'Автоматичне оновлення';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Автоматичне оновлення, оновлення кожні $interval секунд';
  }

  @override
  String get key_not_exists => 'Ключ не існує';

  @override
  String get collapse_all => 'Згорнути все';

  @override
  String get expand_all => 'Розгорнути все';

  @override
  String get json_format_failed => 'Не вдалося форматувати в JSON';

  @override
  String get msgpack_format_failed => 'Не вдалося форматувати в MessagePack';

  @override
  String get php_unserialize_format_failed =>
      'PHP Unserialize форматування невдале';

  @override
  String get clean_up => 'Очистити';

  @override
  String get redis_console => 'Redis консоль';

  @override
  String get confirm_to_delete_connection =>
      'Ви впевнені, що хочете видалили з`єднання?';

  @override
  String get connection_exists => 'Налаштування з таким з`єднанням вже існує';

  @override
  String get close_to_edit_connection =>
      'Ви повинні закрити з`єднання перед змінами. Ви хочете продовжити?';

  @override
  String get close_to_connection => 'Підтвердження закриття з`єднання?';

  @override
  String get ttl_delete => 'Встановлення TTL <= 0 видалить ключ. Ви впевнені?';

  @override
  String get max_page_reached => 'Досягнуто максимальну кількість сторінок';

  @override
  String get add_new_key => 'Новий ключ';

  @override
  String get enter_new_key => 'Будь ласка, спочатку введіть нове ім`я ключа';

  @override
  String get key_type => 'Тип ключа';

  @override
  String get save => 'Зберегти';

  @override
  String get enter_to_search => 'Введіть ключ для пошуку';

  @override
  String get export_success => 'Успішно експортовано';

  @override
  String get select_import_file => 'Виберіть файл';

  @override
  String get import_success => 'Успішно імпортовано';

  @override
  String get put_file_here =>
      'Перетягніть файли сюди або натисніть, щоб вибрати';

  @override
  String get config_connections => 'Налаштування з`єднання';

  @override
  String get import => 'Імпорт';

  @override
  String get export => 'Експорт';

  @override
  String get open => 'Відкрити';

  @override
  String get close => 'Закрити';

  @override
  String get open_new_tab => 'Відкрити в новому вікні';

  @override
  String get exact_search => 'Точний пошук';

  @override
  String get enter_to_exec =>
      'Натисніть Enter для виконання команди, клавіші вгору і вниз для перемикання історії команд';

  @override
  String get pre_version => 'Версія';

  @override
  String get manual_update => 'Сторінка для зкачування';

  @override
  String get retry_too_many_times =>
      'Занадто багато спроб з`єднатись. Будь ласка, перевірте стан сервера';

  @override
  String get key_to_search => 'Пошук за ключовими словами';

  @override
  String get search_connection => 'Пошук підключення';

  @override
  String get begin_update => 'Оновити';

  @override
  String get ignore_this_version => 'Ігнорувати цю версію';

  @override
  String get check_update => 'Перевірити оновлення';

  @override
  String get update_checking => 'Перевірка оновлень, будь ласка, чекайте ...';

  @override
  String get update_available => 'Знайдена нова версія';

  @override
  String get update_not_available => 'У Вас остання версія програми';

  @override
  String get update_error => 'Оновлення не вдалося';

  @override
  String get update_downloading => 'Завантаження ...';

  @override
  String get update_download_progress => 'Прогрес завантаження';

  @override
  String get update_downloaded =>
      '\'Оновлення завершено, запустіть програму, будь ласка.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'MacOS не підтримує автоматичне оновлення, <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">скачайте</a> і перевстановіть додаток вручну, ';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Шрифти';

  @override
  String get font_faq_title => 'Інструкції з налаштування шрифту';

  @override
  String get font_faq => '\'1. Можна встановити кілька шрифтів. <br>';

  @override
  String get private_key_faq =>
      '\'В даний час підтримуються закриті RSA ключі, що починаються з <pre> ----- BEGIN RSA PRIVATE KEY ----- </ pre> ';

  @override
  String get dark_mode => 'Темна тема';

  @override
  String get load_more_keys => 'завантажити ще';

  @override
  String get key_name => 'Ім`я ключа';

  @override
  String get project_home => 'Сторінка додатка';

  @override
  String get cluster_faq =>
      'Виберіть будь-який вузол в кластері і заповніть його, він автоматично визначить інші вузли';

  @override
  String get redis_status => 'Інформація Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Ви впевнені, що видалили всі ключі в db $db?';
  }

  @override
  String get flushdb => 'Видалити всі ключі';

  @override
  String flushdb_prompt(Object txt) {
    return 'введіть \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Виняток при виконанні команди Info (можливо, було відключено), інформація про Redis не відображається';

  @override
  String get page_zoom => 'Масштаб сторінки';

  @override
  String get scan_disabled =>
      'Виняток при виконанні команди Scan (можливо, було відключено), неможливо відобразити список ключів';

  @override
  String get key_type_not_support =>
      'показ цього типу поки не підтримується, використовуйте консоль';

  @override
  String get delete_folder => 'Сканувати та видаляти цілу папку';

  @override
  String get multiple_select => 'Вибрати кілька';

  @override
  String get copy => 'Копіювати';

  @override
  String get copy_success => 'Копіювання успішно';

  @override
  String get keys_to_be_deleted => 'Ключі для видалення';

  @override
  String get delete_all => 'Видалити все';

  @override
  String get clear_cache => 'Oчистити кеш';

  @override
  String get mark_color => 'Позначити колір';

  @override
  String get key_no_permission =>
      'Термін дії дозволу на читання файлу закінчився, будь-ласка, виберіть файл ключа вручну';

  @override
  String get toggle_check_all => 'вибрати все | скасувати вибір усіх';

  @override
  String get select_lang => 'Оберіть мову';

  @override
  String get clear_cache_tip =>
      'Коли виникає проблема з клієнтом, ця операція видалить усі з\\\'єднання та конфігурації для відновлення клієнта';

  @override
  String get detail => 'деталь';

  @override
  String get separator_tip =>
      'Розділювач дерева, встановлений на порожній, щоб вимкнути дерево та клавіші відображення як список';

  @override
  String get confirm_modify_unvisible_content =>
      'Вміст містить невидимі символи, ви можете безпечно редагувати їх у \"Hex View\". Якщо продовження редагування у \"Text View\" може спричинити помилки кодування, впевнено продовжувати?';

  @override
  String get keys_per_loading => 'Кількість ключів';

  @override
  String get keys_per_loading_tip =>
      'Кількість клавіш, що завантажуються кожного разу. Занадто велике значення може вплинути на продуктивність';

  @override
  String get host => 'Aдресу';

  @override
  String get port => 'Порт';

  @override
  String get username => 'Ім\\\'я користувача';

  @override
  String get password => 'Пароль';

  @override
  String get connection_name => 'Спеціальна назва';

  @override
  String get separator => 'Cепаратор';

  @override
  String get timeout => 'Час вийшов';

  @override
  String get private_key => 'Приватний ключ';

  @override
  String get public_key => 'Відкритий ключ';

  @override
  String get authority => 'Авторизація';

  @override
  String get redis_node_password => 'Пароль вузла Redis';

  @override
  String get master_group_name => 'Назва групи Master';

  @override
  String get command_log => 'Журнал';

  @override
  String get sentinel_faq =>
      'Ви можете вибрати один із декількох сторожових. Будь ласка, заповніть конфігурацію сторожової адреси, порту та пароля. Пароль вузла Redis - це пароль головного вузла, який контролює сторожовий.';

  @override
  String get hotkey => 'Гаряча клавіша';

  @override
  String get persist => 'Видаліть термін дії';

  @override
  String get custom_formatter => 'Спеціальне форматування';

  @override
  String get edit => 'Pедагувати';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Hалаштувати';

  @override
  String get hide_window => 'Сховати вікно';

  @override
  String get minimize_window => 'Згорнути вікно';

  @override
  String get maximize_window => 'Розгорнути вікно';

  @override
  String get load_all_keys => 'завантажити все';

  @override
  String get show_load_all_keys =>
      'Кнопка «Увімкнути», щоб завантажити всі ключі';

  @override
  String get load_all_keys_tip =>
      'Завантажте всі ключі одночасно. Якщо кількість ключів занадто велика, клієнт може застрягти. Будь ласка, використовуйте його правильно';

  @override
  String tree_node_overflow(Object num) {
    return 'Занадто багато ключів або папок, тільки $num дисплея. Якщо ваш ключ не тут, рекомендується використовувати нечіткий пошук, або встановити роздільник для поширення ключів у теки';
  }

  @override
  String get connection_readonly =>
      'Режим лише для читання. Додавання, редагування та видалення заборонено';

  @override
  String get memory_analysis => 'Аналіз пам\\\'яті';

  @override
  String get begin => 'Почніть';

  @override
  String get pause => 'Пауза';

  @override
  String get restart => 'Перезавантажте';

  @override
  String max_display(Object num) {
    return 'Максимальна кількість показів: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Максимальна кількість сканувань: $num';
  }

  @override
  String get close_left => 'Закрити ліві вкладки';

  @override
  String get close_right => 'Закрити праві вкладки';

  @override
  String get close_other => 'Закрийте інші вкладки';

  @override
  String get slow_log => 'Повільний запит';

  @override
  String get load_current_folder => 'Завантажувати лише поточну папку';

  @override
  String get custom_name => 'Спеціальна назва';

  @override
  String get theme_select => 'Тема кольорів';

  @override
  String get theme_system => 'Система';

  @override
  String get theme_light => 'Світло';

  @override
  String get theme_dark => 'Темно';

  @override
  String get never_expires => 'Never Expires';

  @override
  String get expired => 'Expired';

  @override
  String get days => 'days';

  @override
  String get hours => 'hours';

  @override
  String get minutes => 'minutes';

  @override
  String get seconds => 'seconds';

  @override
  String get string_value => 'String Value';

  @override
  String get hash_fields => 'Hash Fields';

  @override
  String get list_items => 'List Items';

  @override
  String get set_members => 'Set Members';

  @override
  String get sorted_set_members => 'Sorted Set Members';

  @override
  String get member => 'Member';

  @override
  String get score => 'Score';

  @override
  String get add_field => 'Add Field';

  @override
  String get add_item => 'Add Item';

  @override
  String get add_member => 'Add Member';

  @override
  String get loading => 'Loading...';

  @override
  String get no_keys_found => 'No keys found';

  @override
  String get not_connected => 'Not connected';

  @override
  String get connect_to_redis => 'Connect to Redis';

  @override
  String get no_memory_analysis => 'No memory analysis available';

  @override
  String get start_analysis => 'Start Analysis';

  @override
  String get keyspace => 'Keyspace';

  @override
  String get uptime => 'Uptime';

  @override
  String get role => 'Role';

  @override
  String get mode => 'Mode';

  @override
  String get mem_fragmentation_ratio => 'Fragmentation Ratio';

  @override
  String get keyspace_hits => 'Keyspace Hits';

  @override
  String get keyspace_misses => 'Keyspace Misses';

  @override
  String get blocked_clients => 'Blocked Clients';

  @override
  String get database => 'Database';

  @override
  String get string => 'String';

  @override
  String get hash => 'Hash';

  @override
  String get list => 'List';

  @override
  String get set => 'Set';

  @override
  String get zset => 'Sorted Set';

  @override
  String get allTypes => 'All Types';

  @override
  String get selectKeyToViewValue => 'Select a key to view its value';

  @override
  String get noSlowQueries => 'No slow queries found';

  @override
  String get redisManager => 'Redis Manager';

  @override
  String get execute => 'Execute';

  @override
  String get clear => 'Clear';

  @override
  String get command => 'Command';

  @override
  String get result => 'Result';

  @override
  String get error => 'Error';

  @override
  String get apply => 'Apply';

  @override
  String get showExpired => 'Show Expired';

  @override
  String get useSshTunnel => 'Use SSH Tunnel';

  @override
  String get sshHost => 'SSH Host';

  @override
  String get sshPort => 'SSH Port';

  @override
  String get sshUsername => 'SSH Username';

  @override
  String get sshPassword => 'SSH Password';

  @override
  String get sshPrivateKey => 'SSH Private Key';

  @override
  String get sshPassphrase => 'SSH Passphrase';

  @override
  String get useSsl => 'Use SSL';

  @override
  String get sslCaCert => 'SSL CA Certificate';

  @override
  String get sslClientCert => 'SSL Client Certificate';

  @override
  String get sslClientKey => 'SSL Client Key';

  @override
  String get sslServerName => 'SSL Server Name';

  @override
  String get sslVerifyServer => 'Verify Server Certificate';

  @override
  String get ttl => 'TTL';

  @override
  String get treeViewSettings => 'Tree View Settings';

  @override
  String get keySeparator => 'Key Separator';

  @override
  String get sentinelNodes => 'Sentinel Nodes';

  @override
  String get addSentinelNode => 'Add Sentinel Node';

  @override
  String get enterName => 'Enter Name';

  @override
  String get optional => 'Optional';
}
