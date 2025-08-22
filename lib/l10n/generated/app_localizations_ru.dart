// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get new_connection => 'Новое подключение';

  @override
  String get refresh_connection => 'Обновить';

  @override
  String get edit_connection => 'Редактировать подключение';

  @override
  String get duplicate_connection => 'Копировать соединение';

  @override
  String get del_connection => 'Удалить подключение';

  @override
  String get close_connection => 'Закрыть соединение';

  @override
  String get add_new_line => 'Добавить новую строку';

  @override
  String get dump_to_clipboard => 'Копировать как команду';

  @override
  String get redis_version => 'Версия Redis';

  @override
  String get process_id => 'ID процесса';

  @override
  String get used_memory => 'Использовано памяти';

  @override
  String get used_memory_peak => 'Пиковый объем памяти';

  @override
  String get used_memory_lua => 'Использование памяти Lua';

  @override
  String get connected_clients => 'Подключено клиентов';

  @override
  String get total_connections_received => 'Количество подключений';

  @override
  String get total_commands_processed => 'Количество команд';

  @override
  String get key_statistics => 'Статистика по ключам';

  @override
  String get all_redis_info => 'Вся информация Redis';

  @override
  String get server => 'Сервер';

  @override
  String get memory => 'Оперативная память';

  @override
  String get stats => 'Статистика';

  @override
  String get settings => 'Настройки';

  @override
  String get ui_settings => 'Внешность';

  @override
  String get feature_settings => 'Функция';

  @override
  String get common_settings => 'Общий';

  @override
  String get confirm_to_delete_row_data =>
      'Подтвердить удаление данной строки?';

  @override
  String get delete_success => 'Успешно удалено';

  @override
  String get delete_failed => 'Удалить не удалось';

  @override
  String get modify_success => 'Успешно изменено';

  @override
  String get modify_failed => 'Измененить не удалось';

  @override
  String get add_success => 'Успешно добавлено';

  @override
  String get add_failed => 'Добавить не удалось';

  @override
  String get value_exists => 'Значение существует';

  @override
  String get value_not_exists => 'Значение не существует';

  @override
  String get refresh_success => 'Успешно обновлено';

  @override
  String get click_enter_to_rename =>
      'Нажмите сюда или нажмите Enter, чтобы переименовать ключ.';

  @override
  String get click_enter_to_ttl =>
      'Нажмите сюда или нажмите Enter, чтобы изменить время жизни ключа.';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Подтвердите удаление $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Подтвердить переименование $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Редактировать строку';

  @override
  String get auto_refresh => 'Автоматическое обновление';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Автоматическое обновление, обновление каждые $interval секунды';
  }

  @override
  String get key_not_exists => 'Ключ не существует';

  @override
  String get collapse_all => 'Свернуть все';

  @override
  String get expand_all => 'Развернуть все';

  @override
  String get json_format_failed => 'Не удалось форматировать в JSON';

  @override
  String get msgpack_format_failed => 'Не удалось форматировать в Msgpack';

  @override
  String get php_unserialize_format_failed =>
      'PHP Unserialize форматирование не удалось';

  @override
  String get clean_up => 'Очистить';

  @override
  String get redis_console => 'Redis console';

  @override
  String get confirm_to_delete_connection =>
      'Вы уверены, что хотите удалить подключение?';

  @override
  String get connection_exists =>
      'Настройка с таким подключением уже существует';

  @override
  String get close_to_edit_connection =>
      'Вы должны закрыть соединение перед редактированием. Вы уверены, что хотите продолжить?';

  @override
  String get close_to_connection => 'Подтверждение закрытия соединения?';

  @override
  String get ttl_delete => 'Установка TTL <= 0 удалит ключ. Вы уверены?';

  @override
  String get max_page_reached => 'Достигнуто максимальное количество страниц';

  @override
  String get add_new_key => 'Новый ключ';

  @override
  String get enter_new_key => 'Пожалуйста, сначала введите новое имя ключа';

  @override
  String get key_type => 'Тип ключа';

  @override
  String get save => 'Сохранить';

  @override
  String get enter_to_search => 'Введите ключ для поиска';

  @override
  String get export_success => 'Успешно экспортировано';

  @override
  String get select_import_file => 'Выберите файл';

  @override
  String get import_success => 'Успешно импортировано';

  @override
  String get put_file_here =>
      'Перетащите файлы сюда или нажмите, чтобы выбрать';

  @override
  String get config_connections => 'Настройки подключения';

  @override
  String get import => 'Импорт';

  @override
  String get export => 'Экспорт';

  @override
  String get open => 'Открыть';

  @override
  String get close => 'Закрыть';

  @override
  String get open_new_tab => 'Открыть в новом окне';

  @override
  String get exact_search => 'Точный поиск';

  @override
  String get enter_to_exec =>
      'После ввода команды Redis нажмите клавишу Enter для выполнения, клавиши вверх и вниз для переключения истории команд';

  @override
  String get pre_version => 'Версия';

  @override
  String get manual_update => 'Страница для скачивания';

  @override
  String get retry_too_many_times =>
      'Слишком много попыток переподключения. Пожалуйста, проверьте состояние сервера';

  @override
  String get key_to_search => 'Поиск по ключевым словам';

  @override
  String get search_connection => 'Поиск соединения';

  @override
  String get begin_update => 'Обновить';

  @override
  String get ignore_this_version => 'Игнорировать эту версию';

  @override
  String get check_update => 'Проверить обновление';

  @override
  String get update_checking => 'Проверка обновлений, пожалуйста, подождите...';

  @override
  String get update_available => 'Найдена новая версия';

  @override
  String get update_not_available => 'У Вас последняя версия приложения';

  @override
  String get update_error => 'Обновление не удалось';

  @override
  String get update_downloading => 'Загрузка...';

  @override
  String get update_download_progress => 'Прогресс загрузки';

  @override
  String get update_downloaded =>
      '\'Обновление завершено, перезапустите приложение, пожалуйста.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac не поддерживает автоматическое обновление, <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">скачайте</a> и переустановите приложение вручную,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Семейство шрифтов';

  @override
  String get font_faq_title => 'Инструкции по настройке шрифта';

  @override
  String get font_faq => '\'1. Можно установить несколько шрифтов.<br>';

  @override
  String get private_key_faq =>
      '\'В настоящее время поддерживаются закрытые ключи формата RSA, начинающиеся с <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Темная тема';

  @override
  String get load_more_keys => 'загрузить ещё';

  @override
  String get key_name => 'Имя ключа';

  @override
  String get project_home => 'Страница приложения';

  @override
  String get cluster_faq =>
      'Выберите любой узел в кластере и заполните его, он автоматически определит другие узлы.';

  @override
  String get redis_status => 'Информация Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Вы уверены, что удалили все ключи в db $db?';
  }

  @override
  String get flushdb => 'Удалить все ключи';

  @override
  String flushdb_prompt(Object txt) {
    return 'Вход \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Исключение при выполнении команды Info (возможно, было отключено), информация о Redis не может быть отображена.';

  @override
  String get page_zoom => 'Масштаб страницы';

  @override
  String get scan_disabled =>
      'Исключение при выполнении команды Scan (возможно, было отключено), невозможно отобразить список ключей.';

  @override
  String get key_type_not_support =>
      'показ этого типа пока не поддерживается, используйте консоль';

  @override
  String get delete_folder => 'Сканировать и удалить всю папку';

  @override
  String get multiple_select => 'Множественный выбор';

  @override
  String get copy => 'Копировать';

  @override
  String get copy_success => 'Успешно скопировано';

  @override
  String get keys_to_be_deleted => 'Ключи для удаления';

  @override
  String get delete_all => 'Удалить все';

  @override
  String get clear_cache => 'Oчистить кэш';

  @override
  String get mark_color => 'Цвет отметки';

  @override
  String get key_no_permission =>
      'Срок действия разрешения на чтение файла истек, пожалуйста, повторно выберите ключевой файл вручную';

  @override
  String get toggle_check_all => 'выбрать все | отменить выбор';

  @override
  String get select_lang => 'Выбрать язык';

  @override
  String get clear_cache_tip =>
      'Когда возникает проблема с клиентом, эта операция удалит все подключения и конфигурации для восстановления клиента';

  @override
  String get detail => 'Информация';

  @override
  String get separator_tip =>
      'Разделитель древовидного представления, установлен на пустой, чтобы отключить дерево и отображать ключи в виде списка';

  @override
  String get confirm_modify_unvisible_content =>
      'Контент содержит невидимые символы, вы можете смело редактировать его в «Hex View». Если продолжение редактирования в «Text View» может вызвать ошибки кодирования, обязательно продолжить?';

  @override
  String get keys_per_loading => 'Количество ключей';

  @override
  String get keys_per_loading_tip =>
      'Количество ключей, загружаемых каждый раз. Установка слишком большого размера может повлиять на производительность';

  @override
  String get host => 'Aдрес';

  @override
  String get port => 'Порт';

  @override
  String get username => 'Имя пользователя';

  @override
  String get password => 'Пароль';

  @override
  String get connection_name => 'Имя соединения';

  @override
  String get separator => 'Pазделитель';

  @override
  String get timeout => 'Tайм-аут';

  @override
  String get private_key => 'Закрытый ключ';

  @override
  String get public_key => 'Открытый ключ';

  @override
  String get authority => 'Авторизация';

  @override
  String get redis_node_password => 'Пароль узла Redis';

  @override
  String get master_group_name => 'Master Имя группы';

  @override
  String get command_log => 'Журнал логов';

  @override
  String get sentinel_faq =>
      'Вы можете выбрать один из нескольких дозорных. Пожалуйста, заполните конфигурацию дозорных для адреса, порта и пароля. Пароль узла Redis - это пароль главного узла, который контролируется дозорным.';

  @override
  String get hotkey => 'Горячие клавиши';

  @override
  String get persist => 'Удалить время истечения';

  @override
  String get custom_formatter => 'Пользовательский форматировщик';

  @override
  String get edit => 'Редактировать';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Настроить';

  @override
  String get hide_window => 'Скрыть окно';

  @override
  String get minimize_window => 'Свернуть окно';

  @override
  String get maximize_window => 'Развернуть окно';

  @override
  String get load_all_keys => 'загрузить все';

  @override
  String get show_load_all_keys => 'Кнопка включения для загрузки всех ключей';

  @override
  String get load_all_keys_tip =>
      'Загрузите все ключи одновременно. Если количество ключей слишком велико, клиент может застрять. Пожалуйста, используйте его правильно';

  @override
  String tree_node_overflow(Object num) {
    return 'Слишком много клавиш или папок, оставьте только $num для отображения. Если вашего ключа здесь нет, рекомендуется использовать нечеткий поиск, или Настройка разделителя для разделения ключей в папку';
  }

  @override
  String get connection_readonly =>
      'Режим только для чтения. Добавление, редактирование и удаление запрещено';

  @override
  String get memory_analysis => 'Анализ памяти';

  @override
  String get begin => 'Начинать';

  @override
  String get pause => 'Пауза';

  @override
  String get restart => 'Начать сначала';

  @override
  String max_display(Object num) {
    return 'Максимальное количество дисплеев: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Максимальное количество сканирований: $num';
  }

  @override
  String get close_left => 'Закрыть левые вкладки';

  @override
  String get close_right => 'Закрыть правые вкладки';

  @override
  String get close_other => 'Закрыть другие вкладки';

  @override
  String get slow_log => 'Медленный запрос';

  @override
  String get load_current_folder => 'Загружать только текущую папку';

  @override
  String get custom_name => 'Пользовательское имя';

  @override
  String get theme_select => 'Цветовая тема';

  @override
  String get theme_system => 'Системы';

  @override
  String get theme_light => 'Свет';

  @override
  String get theme_dark => 'Тёмный';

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
