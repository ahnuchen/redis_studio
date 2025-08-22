// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get new_connection => 'Nouvelle connexion';

  @override
  String get refresh_connection => 'Actualiser';

  @override
  String get edit_connection => 'Éditer connexion';

  @override
  String get duplicate_connection => 'Copier la connexion';

  @override
  String get del_connection => 'Supprimer connexion';

  @override
  String get close_connection => 'Fermer connexion';

  @override
  String get add_new_line => 'Ajouter nouvelle ligne';

  @override
  String get dump_to_clipboard => 'Copier en tant que commande';

  @override
  String get redis_version => 'Redis version';

  @override
  String get process_id => 'ID du processus';

  @override
  String get used_memory => 'Mémoire utilisée';

  @override
  String get used_memory_peak => 'Pic de mémoire utilisée';

  @override
  String get used_memory_lua => 'Mémoire utilisée Lua';

  @override
  String get connected_clients => 'Clients connectés';

  @override
  String get total_connections_received => 'Total des connexions reçues';

  @override
  String get total_commands_processed => 'Total des commandes';

  @override
  String get key_statistics => 'Statistiques clés';

  @override
  String get all_redis_info => 'Toutes les informations Redis';

  @override
  String get server => 'Serveur';

  @override
  String get memory => 'Mémoire';

  @override
  String get stats => 'Statistiques';

  @override
  String get settings => 'Paramètres';

  @override
  String get ui_settings => 'Apparence';

  @override
  String get feature_settings => 'Fonction';

  @override
  String get common_settings => 'Général';

  @override
  String get confirm_to_delete_row_data =>
      'Supprimer les données de cette ligne ?';

  @override
  String get delete_success => 'Suppression réussie';

  @override
  String get delete_failed => 'Suppression échouée';

  @override
  String get modify_success => 'Modification réussie';

  @override
  String get modify_failed => 'Modification échouée';

  @override
  String get add_success => 'Ajout réussi';

  @override
  String get add_failed => 'Ajout échoué';

  @override
  String get value_exists => 'La valeur existe';

  @override
  String get value_not_exists => 'La valeur n\\\'existe pas';

  @override
  String get refresh_success => 'Actualisation réussie';

  @override
  String get click_enter_to_rename => 'Cliquez ou pressez Entrée pour renommer';

  @override
  String get click_enter_to_ttl =>
      'Cliquez ou pressez Entrée pour modifier le TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Supprimer $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Renommer $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Éditer la ligne';

  @override
  String get auto_refresh => 'Actualisation automatique';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Interrupteur d\\\'actualisation automatique, actualise toutes les $interval secondes';
  }

  @override
  String get key_not_exists => 'La clé n\\\'existe pas';

  @override
  String get collapse_all => 'Tout fermer';

  @override
  String get expand_all => 'Tout étendre';

  @override
  String get json_format_failed => 'Échec de l\\\'analyse du JSON';

  @override
  String get msgpack_format_failed => 'Échec de l\\\'analyse du Msgpack';

  @override
  String get php_unserialize_format_failed => 'Échec de la désérialisation PHP';

  @override
  String get clean_up => 'Nettoyer';

  @override
  String get redis_console => 'Console Redis';

  @override
  String get confirm_to_delete_connection => 'Supprimer la connexion ?';

  @override
  String get connection_exists => 'Configuration de connexion existe déjà';

  @override
  String get close_to_edit_connection =>
      'Vous devez fermer la connexion avant d\\\'éditer';

  @override
  String get close_to_connection => 'Fermer la connexion ?';

  @override
  String get ttl_delete => 'Définir TTL<=0 supprimera la clé directement';

  @override
  String get max_page_reached => 'Page maximale atteinte';

  @override
  String get add_new_key => 'Nouvelle clé';

  @override
  String get enter_new_key => 'Entrez d\\\'abord votre nouveau nom de clé';

  @override
  String get key_type => 'Type de la clé';

  @override
  String get save => 'Enregistrer';

  @override
  String get enter_to_search => 'Pressez Entrée pour rechercher';

  @override
  String get export_success => 'Exportation réussie';

  @override
  String get select_import_file => 'Sélectionner le fichier';

  @override
  String get import_success => 'Importation réussie';

  @override
  String get put_file_here =>
      'Glissez le fichier ici ou cliquez sur Sélectionner';

  @override
  String get config_connections => 'Connexions';

  @override
  String get import => 'Importation';

  @override
  String get export => 'Exportation';

  @override
  String get open => 'Ouvrir';

  @override
  String get close => 'Fermer';

  @override
  String get open_new_tab => 'Ouvrir dans un nouvel onglet';

  @override
  String get exact_search => 'Recherche exacte';

  @override
  String get enter_to_exec =>
      'Appuyez sur la touche Entrée pour les commandes d\\\'exécution, sur les touches haut et bas pour passer à l\\\'historique';

  @override
  String get pre_version => 'Version';

  @override
  String get manual_update => 'Téléchargement de la notice';

  @override
  String get retry_too_many_times =>
      'Trop de tentatives pour se reconnecter. Veuillez vérifier l\\\'état du serveur';

  @override
  String get key_to_search => 'Mot-clé de recherche';

  @override
  String get search_connection => 'Rechercher une connexion';

  @override
  String get begin_update => 'Mise à jour';

  @override
  String get ignore_this_version => 'Ignorer cette version';

  @override
  String get check_update => 'Vérifier la mise à jour';

  @override
  String get update_checking => 'Vérification des mises à jour, patientez...';

  @override
  String get update_available => 'Nouvelle version trouvée';

  @override
  String get update_not_available => 'Votre application est à jour';

  @override
  String get update_error => 'Mise à jour échouée';

  @override
  String get update_downloading => 'Téléchargement...';

  @override
  String get update_download_progress => 'Téléchargement en cours';

  @override
  String get update_downloaded =>
      '\'Téléchargement de la mise à jour terminé, redémarrez l\\\'application s\\\'il vous plaît.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Les Mac ne supportent pas les mises à jour automatique, vous pouvez <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">télécharger</a> et réinstaller manuellement,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Famille de polices';

  @override
  String get font_faq_title => 'Instructions de configuration de polices';

  @override
  String get font_faq => '\'1. Plusieurs polices peuvent être paramétrées<br>';

  @override
  String get private_key_faq =>
      '\'La clé privée au format RSA est prise en charge, commançant par <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Mode sombre';

  @override
  String get load_more_keys => 'charger plus';

  @override
  String get key_name => 'Nom de la clé';

  @override
  String get project_home => 'Accueil du projet';

  @override
  String get cluster_faq =>
      'Sélectionnez n\\\'importe quel nœud du cluster à remplir, et les autres nœuds seront identifiés automatiquement.';

  @override
  String get redis_status => 'Statut Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Supprimer toutes les clés dans la base de données $db ?';
  }

  @override
  String get flushdb => 'Sauvegarde de la base de données';

  @override
  String flushdb_prompt(Object txt) {
    return 'Entrer \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Exception d\\\'exécution de la commande Info (peut avoir été désactivée), l\\\'info redis ne peut pas être affichée';

  @override
  String get page_zoom => 'Agrandir la page';

  @override
  String get scan_disabled =>
      'Exception d\\\'exécution de la commande Scan (peut avoir été désactivée), la liste des clés ne peut pas être affichée';

  @override
  String get key_type_not_support =>
      'L\\\'affichage visuel n\\\'est pas pris en charge pour ce type. Veuillez utiliser la console';

  @override
  String get delete_folder => 'Analyser et supprimer tout le dossier';

  @override
  String get multiple_select => 'Sélection multiple';

  @override
  String get copy => 'Copie';

  @override
  String get copy_success => 'Copier avec succès';

  @override
  String get keys_to_be_deleted => 'Clés à supprimer';

  @override
  String get delete_all => 'Supprimer tout';

  @override
  String get clear_cache => 'Vider le cache';

  @override
  String get mark_color => 'Couleur de la marque';

  @override
  String get key_no_permission =>
      'L\\\'autorisation de lecture de fichier a expiré, veuillez resélectionner le fichier de clé manuellement';

  @override
  String get toggle_check_all => 'Tout sélectionner | Tout désélectionner';

  @override
  String get select_lang => 'Choisir la langue';

  @override
  String get clear_cache_tip =>
      'Lorsqu\\\'un problème survient avec le client, cette action supprime toutes les connexions et configurations pour récupérer le client';

  @override
  String get detail => 'Détail';

  @override
  String get separator_tip =>
      'Le séparateur de l\\\'arborescence, défini sur vide pour désactiver l\\\'arborescence et afficher les clés sous forme de liste';

  @override
  String get confirm_modify_unvisible_content =>
      'Le contenu contient des caractères invisibles, vous pouvez éditer en toute sécurité dans le \"Hex View\". Si continuer à modifier dans le \"Text View\" peut provoquer des erreurs de codage, assurez-vous de continuer?';

  @override
  String get keys_per_loading => 'Nombre de clés';

  @override
  String get keys_per_loading_tip =>
      'Le nombre de clés chargées à chaque fois. Un paramètre trop grand peut affecter les performances';

  @override
  String get host => 'Adresse';

  @override
  String get port => 'Port';

  @override
  String get username => 'Nom d\\\'utilisateur';

  @override
  String get password => 'Le mot de passe';

  @override
  String get connection_name => 'Nom d\\\'usage';

  @override
  String get separator => 'Délimiteur';

  @override
  String get timeout => 'Temps libre';

  @override
  String get private_key => 'Clé privée';

  @override
  String get public_key => 'Clé publique';

  @override
  String get authority => 'Autorité';

  @override
  String get redis_node_password => 'Mot de passe du nœud Redis';

  @override
  String get master_group_name => 'Nom du groupe Master';

  @override
  String get command_log => 'Enregistrer';

  @override
  String get sentinel_faq =>
      'Vous pouvez choisir l\\\'une des plusieurs sentinelles. Veuillez remplir la configuration de la sentinelle pour l\\\'adresse, le port et le mot de passe. Le mot de passe du nœud Redis est le mot de passe du nœud maître surveillé par la sentinelle.';

  @override
  String get hotkey => 'Touche de raccourci';

  @override
  String get persist => 'Supprimer l\\\'heure d\\\'expiration';

  @override
  String get custom_formatter => 'Formateur personnalisé';

  @override
  String get edit => 'Éditer';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Personnaliser';

  @override
  String get hide_window => 'Masquer la fenêtre';

  @override
  String get minimize_window => 'Réduire la fenêtre';

  @override
  String get maximize_window => 'Agrandir la fenêtre';

  @override
  String get load_all_keys => 'charger tout';

  @override
  String get show_load_all_keys =>
      'Activer le bouton pour charger toutes les clés';

  @override
  String get load_all_keys_tip =>
      'Chargez toutes les clés en même temps. Si le nombre de clés est trop important, le client peut rester bloqué. Veuillez l\\\'utiliser correctement';

  @override
  String tree_node_overflow(Object num) {
    return 'Il y a trop de touches ou de dossiers, ne laissant que $num à afficher. Si votre clé n\\\'est pas ici, une recherche floue est recommandée, ou définissez un séparateur pour disperser la clé dans le dossier';
  }

  @override
  String get connection_readonly =>
      'Mode lecture seule. L\\\'ajout, la modification et la suppression sont interdits';

  @override
  String get memory_analysis => 'Analyse de la mémoire';

  @override
  String get begin => 'Commencer';

  @override
  String get pause => 'Pause';

  @override
  String get restart => 'Redémarrage';

  @override
  String max_display(Object num) {
    return 'Nombre maximal d\\\'affichages : $num';
  }

  @override
  String max_scan(Object num) {
    return 'Nombre maximal d\\\'analyses : $num';
  }

  @override
  String get close_left => 'Fermer les onglets de gauche';

  @override
  String get close_right => 'Fermer les onglets de droite';

  @override
  String get close_other => 'Fermer les autres onglets';

  @override
  String get slow_log => 'Requête lente';

  @override
  String get load_current_folder => 'Charger uniquement le dossier actuel';

  @override
  String get custom_name => 'Nom d\\\'usage';

  @override
  String get theme_select => 'Thème de couleur';

  @override
  String get theme_system => 'Système';

  @override
  String get theme_light => 'Lumière';

  @override
  String get theme_dark => 'Sombre';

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
