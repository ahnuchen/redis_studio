// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get new_connection => 'Nuova Connessione';

  @override
  String get refresh_connection => 'Ricaricare';

  @override
  String get edit_connection => 'Modificare Connessione';

  @override
  String get duplicate_connection => 'Copia connessione';

  @override
  String get del_connection => 'Elimina Connessione';

  @override
  String get close_connection => 'Chiudere Connessione';

  @override
  String get add_new_line => 'Inserisci Nuova Riga';

  @override
  String get dump_to_clipboard => 'Copia come comando';

  @override
  String get redis_version => 'Versione del Redis';

  @override
  String get process_id => 'ID del Processi';

  @override
  String get used_memory => 'Memoria Usata';

  @override
  String get used_memory_peak => 'Picco di Memoria Utilizzato';

  @override
  String get used_memory_lua => 'Memoria Utilizzato Lua';

  @override
  String get connected_clients => 'Clienti Connessi';

  @override
  String get total_connections_received => 'Connessioni Totali';

  @override
  String get total_commands_processed => 'Comandi Totali';

  @override
  String get key_statistics => 'Principale Statistiche';

  @override
  String get all_redis_info => 'Tutte le Informazioni su Redis';

  @override
  String get server => 'Server';

  @override
  String get memory => 'Memoria';

  @override
  String get stats => 'Statistiche';

  @override
  String get settings => 'Impostazioni';

  @override
  String get ui_settings => 'Aspetto esteriore';

  @override
  String get feature_settings => 'Funzione';

  @override
  String get common_settings => 'Generale';

  @override
  String get confirm_to_delete_row_data =>
      'Confermare per eliminare i dati della riga?';

  @override
  String get delete_success => 'Eliminato con successo';

  @override
  String get delete_failed => 'Eliminazione non riuscita';

  @override
  String get modify_success => 'Modificato con successo';

  @override
  String get modify_failed => 'Modificazione non riuscita';

  @override
  String get add_success => 'Aggiunto con successo';

  @override
  String get add_failed => 'Aggiunzione non riuscita';

  @override
  String get value_exists => 'Valore esistente';

  @override
  String get value_not_exists => 'Il valore non esiste';

  @override
  String get refresh_success => 'Ricaricato con successo';

  @override
  String get click_enter_to_rename =>
      'Fare clic o premere Invio per rinominare';

  @override
  String get click_enter_to_ttl =>
      'Fare clic o premere Invio per modificare TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Conferma per eliminare $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Conferma per rinominare $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Modificare linea';

  @override
  String get auto_refresh => 'Auto aggiornamento';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Interruttore di aggiornamento automatico, Aggiorna ogni $interval secondi';
  }

  @override
  String get key_not_exists => 'La chiave non esiste';

  @override
  String get collapse_all => 'Comprimi tutti';

  @override
  String get expand_all => 'Espandi tutti';

  @override
  String get json_format_failed => 'Analisi Json non riuscita';

  @override
  String get msgpack_format_failed => 'Analisi Msgpack non riuscita';

  @override
  String get php_unserialize_format_failed =>
      'Serializzazione PHP non riuscito';

  @override
  String get clean_up => 'Pulizia';

  @override
  String get redis_console => 'Console del Redis';

  @override
  String get confirm_to_delete_connection =>
      'Confermare per eliminare la connessione?';

  @override
  String get connection_exists =>
      'La configurazione della connessione già esiste';

  @override
  String get close_to_edit_connection =>
      'È necessario chiudere la connessione prima di modificare';

  @override
  String get close_to_connection => 'Confermare per chiudere la connessione?';

  @override
  String get ttl_delete => 'Impostare TTL<=0 Eliminerà la chiave direttamente';

  @override
  String get max_page_reached => 'Pagina massima raggiunta';

  @override
  String get add_new_key => 'Nuova chiave';

  @override
  String get enter_new_key => 'Immettere prima il nuovo nome della chiave';

  @override
  String get key_type => 'Tipo di chiave';

  @override
  String get save => 'Salva';

  @override
  String get enter_to_search => 'Premere Invio per cercare';

  @override
  String get export_success => 'Esportazione riuscita';

  @override
  String get select_import_file => 'Seleziona un file';

  @override
  String get import_success => 'Importazione riuscita';

  @override
  String get put_file_here => 'Trascina il file qui o fai clic per selezionare';

  @override
  String get config_connections => 'Connessioni';

  @override
  String get import => 'Importare';

  @override
  String get export => 'Esportare';

  @override
  String get open => 'Apri';

  @override
  String get close => 'Chiude';

  @override
  String get open_new_tab => 'Apri in una nuova scheda';

  @override
  String get exact_search => 'Ricerca esatta';

  @override
  String get enter_to_exec =>
      'Premi Invio per eseguire i comandi, su e giù per cambiare la cronologia';

  @override
  String get pre_version => 'Versione';

  @override
  String get manual_update => 'Scaricare Manuale';

  @override
  String get retry_too_many_times =>
      'Troppi tentativi di riconnessione. Si prega di controllare lo stato del server';

  @override
  String get key_to_search => 'Ricerca per parole chiave';

  @override
  String get search_connection => 'Cerca connessione';

  @override
  String get begin_update => 'Aggiornare';

  @override
  String get ignore_this_version => 'Ignora questa versione';

  @override
  String get check_update => 'Ricerca aggiornamenti';

  @override
  String get update_checking =>
      'Alla ricerca di aggiornamenti esistenti, aspetta un attimo...';

  @override
  String get update_available => 'Nuova versione trovata';

  @override
  String get update_not_available =>
      'A sua applicazione è stata l\\\'ultima versione recente';

  @override
  String get update_error => 'Aggiornamento non riuscito';

  @override
  String get update_downloading => 'Scaricando...';

  @override
  String get update_download_progress => 'Download in corso';

  @override
  String get update_downloaded =>
      '\'Aggiornamento download completato, riavvia la app per favore.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Il Mac non supporta l\\\'aggiornamento automatico, Si prega di <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">scaricare</a> e reinstallare manualmente,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Famiglia di font';

  @override
  String get font_faq_title => 'Istruzioni per l\\\'impostazione dei fonti';

  @override
  String get font_faq => '\'1. È possibile definire più sorgenti<br>';

  @override
  String get private_key_faq =>
      '\'La chiave privata in formato RSA è compatibile e inizia con <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Modalità scura';

  @override
  String get load_more_keys => 'carica di più';

  @override
  String get key_name => 'Nome della chiave';

  @override
  String get project_home => 'Progetto Home';

  @override
  String get cluster_faq =>
      'Seleziona qualsiasi nodo nel cluster da compilare e gli altri nodi verranno identificati automaticamente.';

  @override
  String get redis_status => 'Informazione su Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Confermare per eliminare tutte le chiavi in ​​db $db?';
  }

  @override
  String get flushdb => 'Flush DB';

  @override
  String flushdb_prompt(Object txt) {
    return 'ingresso \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Eccezione di esecuzione del comando Info (potrebbe essere stata disabilitata), le informazioni redis non possono essere visualizzate';

  @override
  String get page_zoom => 'Zoom della pagina';

  @override
  String get scan_disabled =>
      'Eccezione di esecuzione del comando di scansione (potrebbe essere stata disabilitata), l\\\'elenco delle chiavi non può essere visualizzato';

  @override
  String get key_type_not_support =>
      'La visualizzazione visiva non è supportata per questo tipo. Si prega di utilizzare la console';

  @override
  String get delete_folder => 'Scansiona ed elimina l\\\'intera cartella';

  @override
  String get multiple_select => 'Selezione multipla';

  @override
  String get copy => 'Copia';

  @override
  String get copy_success => 'Copia realizzata con successo';

  @override
  String get keys_to_be_deleted => 'Chiavi da eliminare';

  @override
  String get delete_all => 'Cancella Tutto';

  @override
  String get clear_cache => 'Cancella cache';

  @override
  String get mark_color => 'Segna colore';

  @override
  String get key_no_permission =>
      'Il permesso di lettura del file è scaduto, riseleziona manualmente il file della chiave';

  @override
  String get toggle_check_all => 'Seleziona tutto | Deseleziona tutto';

  @override
  String get select_lang => 'Seleziona la lingua';

  @override
  String get clear_cache_tip =>
      'Quando si verifica un problema con il client, questa operazione eliminerà tutte le connessioni e le configurazioni per ripristinare il client';

  @override
  String get detail => 'Dettaglio';

  @override
  String get separator_tip =>
      'Il separatore della vista ad albero, impostato su vuoto per disabilitare l\\\'albero e visualizzare i tasti come elenco';

  @override
  String get confirm_modify_unvisible_content =>
      'Il contenuto contiene caratteri invisibili, puoi modificare in sicurezza nella \"Hex View\". Se continuare a modificare nella \"Text View\" può causare errori di codifica, continuare?';

  @override
  String get keys_per_loading => 'Numero di chiavi';

  @override
  String get keys_per_loading_tip =>
      'Il numero di chiavi caricate ogni volta. Un\\\'impostazione troppo grande potrebbe influire sulle prestazioni';

  @override
  String get host => 'Indirizzo';

  @override
  String get port => 'Porta';

  @override
  String get username => 'Nome utente';

  @override
  String get password => 'Parola d\\\'ordine';

  @override
  String get connection_name => 'Nome personalizzato';

  @override
  String get separator => 'Delimitatore';

  @override
  String get timeout => 'Tempo scaduto';

  @override
  String get private_key => 'Chiave privata';

  @override
  String get public_key => 'Chiave pubblica';

  @override
  String get authority => 'Autorità';

  @override
  String get redis_node_password => 'Password del nodo Redis';

  @override
  String get master_group_name => 'Nome del gruppo Master';

  @override
  String get command_log => 'Accedi';

  @override
  String get sentinel_faq =>
      'Puoi scegliere una delle molteplici sentinelle. Si prega di compilare la configurazione sentinella per l\\\'indirizzo, la porta e la password. La password del nodo Redis è la password del nodo Master monitorato dalla sentinella.';

  @override
  String get hotkey => 'Tasto di scelta rapida';

  @override
  String get persist => 'Rimuovi l\\\'ora di scadenza';

  @override
  String get custom_formatter => 'Formattatore personalizzato';

  @override
  String get edit => 'Modifica';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Personalizzare';

  @override
  String get hide_window => 'Nascondi finestra';

  @override
  String get minimize_window => 'Riduci finestra';

  @override
  String get maximize_window => 'Massimizza finestra';

  @override
  String get load_all_keys => 'carica tutto';

  @override
  String get show_load_all_keys =>
      'Abilita pulsante per caricare tutte le chiavi';

  @override
  String get load_all_keys_tip =>
      'Carica tutte le chiavi contemporaneamente. Se il numero di chiavi è troppo grande, il client potrebbe rimanere bloccato. Si prega di usarlo correttamente';

  @override
  String tree_node_overflow(Object num) {
    return 'Troppi tasti o cartelle, tenere solo $num per la visualizzazione. Se la tua chiave non è qui, si raccomanda la ricerca sfocata, o impostare il separatore per distribuire le chiavi in cartelle';
  }

  @override
  String get connection_readonly =>
      'Modalità di sola lettura. È vietato aggiungere, modificare ed eliminare';

  @override
  String get memory_analysis => 'Analisi della memoria';

  @override
  String get begin => 'Inizio';

  @override
  String get pause => 'Pausa';

  @override
  String get restart => 'Ricomincia';

  @override
  String max_display(Object num) {
    return 'Numero massimo di visualizzazioni: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Numero massimo di scansioni: $num';
  }

  @override
  String get close_left => 'Chiudi le schede a sinistra';

  @override
  String get close_right => 'Chiudi le schede a destra';

  @override
  String get close_other => 'Chiudi altre schede';

  @override
  String get slow_log => 'Interrogazione lenta';

  @override
  String get load_current_folder => 'Carica solo la cartella corrente';

  @override
  String get custom_name => 'Nome personalizzato';

  @override
  String get theme_select => 'Tema colore';

  @override
  String get theme_system => 'Sistema';

  @override
  String get theme_light => 'Luce';

  @override
  String get theme_dark => 'Scuro';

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
