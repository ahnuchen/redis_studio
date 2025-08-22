// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get new_connection => 'Neue Verbindung';

  @override
  String get refresh_connection => 'Aktualisieren';

  @override
  String get edit_connection => 'Verbindung bearbeiten';

  @override
  String get duplicate_connection => 'Verbindung kopieren';

  @override
  String get del_connection => 'Verbindung löschen';

  @override
  String get close_connection => 'Verbindung schließen';

  @override
  String get add_new_line => 'Neue Zeile hinzufügen';

  @override
  String get dump_to_clipboard => 'Als Befehl kopieren';

  @override
  String get redis_version => 'Redis Version';

  @override
  String get process_id => 'Prozess ID';

  @override
  String get used_memory => 'Benutzter Speicher';

  @override
  String get used_memory_peak => 'Benutzte Speicher-Spitze';

  @override
  String get used_memory_lua => 'Benutzte Speicher-Lua';

  @override
  String get connected_clients => 'Verbundene Clients';

  @override
  String get total_connections_received => 'Totale Verbindungen';

  @override
  String get total_commands_processed => 'Totale Kommandos';

  @override
  String get key_statistics => 'Wichtige Statistiken';

  @override
  String get all_redis_info => 'Alle Redis Infos';

  @override
  String get server => 'Server';

  @override
  String get memory => 'Speicher';

  @override
  String get stats => 'Statistik';

  @override
  String get settings => 'Einstellungen';

  @override
  String get ui_settings => 'Aussehen';

  @override
  String get feature_settings => 'Funktion';

  @override
  String get common_settings => 'Allgemein';

  @override
  String get confirm_to_delete_row_data =>
      'Soll die Zeile wirklich gelöscht werden?';

  @override
  String get delete_success => 'Löschen erfolgreich';

  @override
  String get delete_failed => 'Löschen fehlgeschlagen';

  @override
  String get modify_success => 'Ändern erfolgreich';

  @override
  String get modify_failed => 'Löschen fehlgeschlagen';

  @override
  String get add_success => 'Hinzufügen erfolgreich';

  @override
  String get add_failed => 'Hinzufügen fehlgeschlagen';

  @override
  String get value_exists => 'Wert existiert';

  @override
  String get value_not_exists => 'Der Wert existiert nicht';

  @override
  String get refresh_success => 'Aktualisierung erfolgreich';

  @override
  String get click_enter_to_rename =>
      'Klicken oder Enter drücken zum Umbenennen';

  @override
  String get click_enter_to_ttl =>
      'Klicken oder Enter drücken zum Modifizieren TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Bestätigen zum löschen $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Bestätigen zum umbenennen $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Zeile bearbeiten';

  @override
  String get auto_refresh => 'Auto Aktualisierung';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Auto Aktualisierung Schalter, Aktualisiere alle $interval Sekunden';
  }

  @override
  String get key_not_exists => 'Schlüssel existiert nicht';

  @override
  String get collapse_all => 'Alle einklappen';

  @override
  String get expand_all => 'Alle ausklappen';

  @override
  String get json_format_failed => 'Json parsen fehlgeschlagen';

  @override
  String get msgpack_format_failed => 'Msgpack parsen fehlgeschlagen';

  @override
  String get php_unserialize_format_failed =>
      'PHP Unserialisieren fehlgeschlagen';

  @override
  String get clean_up => 'Bereinigen';

  @override
  String get redis_console => 'Redis Konsole';

  @override
  String get confirm_to_delete_connection =>
      'Soll die Verbindung gelöscht werden?';

  @override
  String get connection_exists => 'Verbindungs Konfiguration existiert bereits';

  @override
  String get close_to_edit_connection =>
      'Verbindung muss vor bearbeitung geschlossen werden';

  @override
  String get close_to_connection => 'Soll die Verbindung geschlossen werden?';

  @override
  String get ttl_delete => 'TTL<=0 setzen - löscht den Schlüssel direkt';

  @override
  String get max_page_reached => 'Maximale Seiten anzahl';

  @override
  String get add_new_key => 'Neuer Schlüssel';

  @override
  String get enter_new_key => 'Ersten Schlüssel-Namen eingeben';

  @override
  String get key_type => 'Schlüssel typ';

  @override
  String get save => 'Speichern';

  @override
  String get enter_to_search => 'Eingabe zur Suche';

  @override
  String get export_success => 'Exportieren erfolgreich';

  @override
  String get select_import_file => 'Datei auswählen';

  @override
  String get import_success => 'Importierung erfolgreich';

  @override
  String get put_file_here =>
      'Ziehen sie die Datei hierher oder Klicken zur Selektierung';

  @override
  String get config_connections => 'Verbindungen';

  @override
  String get import => 'Importieren';

  @override
  String get export => 'Exportieren';

  @override
  String get open => 'Öffnen';

  @override
  String get close => 'Schließen';

  @override
  String get open_new_tab => 'Im neuen Fenster öffnen';

  @override
  String get exact_search => 'Exakte Suche';

  @override
  String get enter_to_exec =>
      'Enter drücken um Kommando auszuführen, Hoch - Runter zum wechseln der Historie';

  @override
  String get pre_version => 'Version';

  @override
  String get manual_update => 'Handbuch-Download';

  @override
  String get retry_too_many_times =>
      'Zu viele Versuche, die Verbindung wieder herzustellen. Bitte überprüfen Sie den Server-Status';

  @override
  String get key_to_search => 'Schlüsselwort-Suche';

  @override
  String get search_connection => 'Verbindung suchen';

  @override
  String get begin_update => 'Aktualisierung';

  @override
  String get ignore_this_version => 'Ignoriere diese Version';

  @override
  String get check_update => 'Aktualisierung prüfen';

  @override
  String get update_checking => 'Nach Updates suchen ...';

  @override
  String get update_available => 'Neue Version gefunden';

  @override
  String get update_not_available => 'Ihre App ist auf dem neuesten Stand';

  @override
  String get update_error => 'Aktualisierung fehlgeschlagen';

  @override
  String get update_downloading => 'Herunterladen ...';

  @override
  String get update_download_progress => 'Download Fortschritt';

  @override
  String get update_downloaded =>
      '\'Update Download abgeschlossen, bitte starten Sie Ihre App neu.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac unterstützt keine automatische Aktualisierung, bitte manuell <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">herunterladen</a> und neu installieren,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Schrift familie';

  @override
  String get font_faq_title => 'Anweisungen zum Einstellen der Schriftart';

  @override
  String get font_faq =>
      '\'1. Mehrere Schriftarten können eingestellt werden<br>';

  @override
  String get private_key_faq =>
      '\'RSA format private key is supported, which starts with <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Dunkel modus';

  @override
  String get load_more_keys => 'mehr laden';

  @override
  String get key_name => 'Schlüssel-Name';

  @override
  String get project_home => 'Projekt Home';

  @override
  String get cluster_faq =>
      'Wählen Sie einen beliebigen Knoten im Cluster zum Ausfüllen aus, und andere Knoten werden automatisch identifiziert.';

  @override
  String get redis_status => 'Redis Info';

  @override
  String confirm_flush_db(Object db) {
    return 'Bestätigen Sie, um alle Schlüssel in db ($db) zu löschen ?';
  }

  @override
  String get flushdb => 'Speichere Datenbank';

  @override
  String flushdb_prompt(Object txt) {
    return 'Eingabe \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Info-Befehlsausführungsausnahme (kann deaktiviert worden sein), Redis-Info kann nicht angezeigt werden';

  @override
  String get page_zoom => 'Seite vergrößern';

  @override
  String get scan_disabled =>
      'Ausnahme bei der Ausführung von Scan-Befehlen (kann deaktiviert worden sein), Schlüsselliste kann nicht angezeigt werden';

  @override
  String get key_type_not_support =>
      'Die visuelle Anzeige wird für diesen Typ wird nicht unterstützt. Bitte benutzen Sie die Konsole.';

  @override
  String get delete_folder => 'Scannen und Löschen des gesamten Ordners';

  @override
  String get multiple_select => 'Mehrere Auswahl';

  @override
  String get copy => 'Kopieren';

  @override
  String get copy_success => 'Erfolgreich kopieren';

  @override
  String get keys_to_be_deleted => 'Zu löschende Schlüssel';

  @override
  String get delete_all => 'Alle löschen';

  @override
  String get clear_cache => 'Cache leeren';

  @override
  String get mark_color => 'Farbe markieren';

  @override
  String get key_no_permission =>
      'Die Berechtigung zum Lesen von Dateien ist abgelaufen. Wählen Sie die Schlüsseldatei erneut manuell aus';

  @override
  String get toggle_check_all => 'Alle auswählen | Alle abwählen';

  @override
  String get select_lang => 'Sprache auswählen';

  @override
  String get clear_cache_tip =>
      'Wenn es ein Problem mit dem Client gibt, wird diese Operation alle Verbindungen und Konfigurationen löschen, um den Client wiederherzustellen';

  @override
  String get detail => 'Detail';

  @override
  String get separator_tip =>
      'Das Trennzeichen der Baumansicht wird auf leer gesetzt, um den Baum zu deaktivieren und Schlüssel als Liste anzuzeigen';

  @override
  String get confirm_modify_unvisible_content =>
      'Der Inhalt enthält unsichtbare Zeichen, die Sie sicher in der \"Hex View\" bearbeiten können. Wenn die weitere Bearbeitung im \"Text View\" zu Codierungsfehlern führen kann, fahren Sie sicher fort?';

  @override
  String get keys_per_loading => 'Anzahl der Schlüssel';

  @override
  String get keys_per_loading_tip =>
      'Die Anzahl der Schlüssel, die jedes Mal geladen werden. Eine zu große Einstellung kann die Leistung beeinträchtigen';

  @override
  String get host => 'Adresse';

  @override
  String get port => 'Hafen';

  @override
  String get username => 'Nutzername';

  @override
  String get password => 'Passwort';

  @override
  String get connection_name => 'Benutzerdefinierter Name';

  @override
  String get separator => 'Separator';

  @override
  String get timeout => 'Auszeit';

  @override
  String get private_key => 'Privat Schlüssel';

  @override
  String get public_key => 'Öffentlicher Schlüssel';

  @override
  String get authority => 'Genehmigung';

  @override
  String get redis_node_password => 'Passwort des Redis-Knotens';

  @override
  String get master_group_name => 'Name der Gruppe Master';

  @override
  String get command_log => 'Log';

  @override
  String get sentinel_faq =>
      'Sie können einen von mehreren Sentinels auswählen. Bitte geben Sie die Sentinel-Konfiguration für Adresse, Port und Passwort ein. Das Redis-Knoten-Passwort ist das Passwort des vom Sentinel überwachten Master-Knotens.';

  @override
  String get hotkey => 'Hotkey';

  @override
  String get persist => 'Ablaufzeit entfernen';

  @override
  String get custom_formatter => 'Benutzerdefinierter Formatierer';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Anpassen';

  @override
  String get hide_window => 'Fenster ausblenden';

  @override
  String get minimize_window => 'Fenster minimieren';

  @override
  String get maximize_window => 'Fenster maximieren';

  @override
  String get load_all_keys => 'alle laden';

  @override
  String get show_load_all_keys =>
      'Schaltfläche aktivieren, um alle Schlüssel zu laden';

  @override
  String get load_all_keys_tip =>
      'Alle Schlüssel auf einmal laden. Wenn die Anzahl der Schlüssel zu groß ist, kann der Client stecken bleiben. Bitte verwenden Sie es richtig';

  @override
  String tree_node_overflow(Object num) {
    return 'Zu viele Schlüssel oder Ordner, behalten Sie nur $num für die Anzeige. Wenn Ihr Schlüssel nicht hier ist, wird eine unscharfe Suche empfohlen, oder den Trenner setzen, um die Schlüssel in Ordner zu verteilen';
  }

  @override
  String get connection_readonly =>
      'Readonly-Modus. Das Hinzufügen, Bearbeiten und Löschen ist untersagt';

  @override
  String get memory_analysis => 'Gedächtnisanalyse';

  @override
  String get begin => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get restart => 'Neu starten';

  @override
  String max_display(Object num) {
    return 'Maximale Anzahl von Displays: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Maximale Anzahl an Scans: $num';
  }

  @override
  String get close_left => 'Schließen Sie die linken Registerkarten';

  @override
  String get close_right => 'Schließen Sie die rechten Registerkarten';

  @override
  String get close_other => 'Schließen Sie andere Registerkarten';

  @override
  String get slow_log => 'Langsame Abfrage';

  @override
  String get load_current_folder => 'Nur aktuellen Ordner laden';

  @override
  String get custom_name => 'Benutzerdefinierter Name';

  @override
  String get theme_select => 'Farbdesign';

  @override
  String get theme_system => 'System';

  @override
  String get theme_light => 'Licht';

  @override
  String get theme_dark => 'Dunkel';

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
