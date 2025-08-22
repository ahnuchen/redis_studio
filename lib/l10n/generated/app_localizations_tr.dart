// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get new_connection => 'Yeni Bağlantı';

  @override
  String get refresh_connection => 'Yenile';

  @override
  String get edit_connection => 'Bağlantıyı Düzenle';

  @override
  String get duplicate_connection => 'Bağlantıyı Kopyala';

  @override
  String get del_connection => 'Bağlantıyı Sil';

  @override
  String get close_connection => 'Bağlantıyı Kapat';

  @override
  String get add_new_line => 'Yeni Satır Ekle';

  @override
  String get dump_to_clipboard => 'Komut olarak kopyala';

  @override
  String get redis_version => 'Redis Sürümü';

  @override
  String get process_id => 'Süreç Kimliği';

  @override
  String get used_memory => 'Kullanılan Bellek';

  @override
  String get used_memory_peak => 'Kullanılan Maksimum Bellek';

  @override
  String get used_memory_lua => 'Lua Tarafından Kullanılan Bellek';

  @override
  String get connected_clients => 'Bağlı İstemciler';

  @override
  String get total_connections_received => 'Toplam Bağlantı';

  @override
  String get total_commands_processed => 'Toplam Komut';

  @override
  String get key_statistics => 'Anahtar İstatistikleri';

  @override
  String get all_redis_info => 'Tüm Redis Bilgisi';

  @override
  String get server => 'Sunucu';

  @override
  String get memory => 'Bellek';

  @override
  String get stats => 'İstatistik';

  @override
  String get settings => 'Ayarlar';

  @override
  String get ui_settings => 'Dış görünüş';

  @override
  String get feature_settings => 'Fonksiyon';

  @override
  String get common_settings => 'Genel';

  @override
  String get confirm_to_delete_row_data =>
      'Satır Verilerini Silmek İstiyor Musunuz?';

  @override
  String get delete_success => 'Silme Başarılı';

  @override
  String get delete_failed => 'Silme Başarısız';

  @override
  String get modify_success => 'Güncelleme Başarılı';

  @override
  String get modify_failed => 'Güncelleme Başarısız';

  @override
  String get add_success => 'Ekleme Başarılı';

  @override
  String get add_failed => 'Ekleme Başarısız';

  @override
  String get value_exists => 'Değer Mevcut';

  @override
  String get value_not_exists => 'Değer mevcut değil';

  @override
  String get refresh_success => 'Yenileme Başarılı';

  @override
  String get click_enter_to_rename =>
      'Yeniden Adlandırmak için Tıklayın veya Enter Tuşuna Basın';

  @override
  String get click_enter_to_ttl =>
      'TTLyi Değiştirmek için Tıklayın veya Enter Tuşuna Basın';

  @override
  String confirm_to_delete_key(Object key) {
    return '$key Anahtarı Silinsin mi?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Yeniden Adlandır $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Satırı Düzenle';

  @override
  String get auto_refresh => 'Otomatik Yenile';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Otomatik Yenileme, Her $interval Saniyede Otomatik Yenile';
  }

  @override
  String get key_not_exists => 'Anahtar Mevcut Değil';

  @override
  String get collapse_all => 'Hepsini Daralt';

  @override
  String get expand_all => 'Hepsini Genişlet';

  @override
  String get json_format_failed => 'Json Ayrıştırma Başarısız Oldu';

  @override
  String get msgpack_format_failed => 'Msgpack Ayrıştırma Başarısız Oldu';

  @override
  String get php_unserialize_format_failed =>
      'PHP Serileştirmesi Başarısız Oldu';

  @override
  String get clean_up => 'Temizle';

  @override
  String get redis_console => 'Redis Konsolu';

  @override
  String get confirm_to_delete_connection => 'Bağlantıyı Silmeyi Onayla ?';

  @override
  String get connection_exists => 'Bağlantı Yapılandırması Zaten Var';

  @override
  String get close_to_edit_connection =>
      'Düzenlemeden Önce Bağlantıyı Kapatmalısınız';

  @override
  String get close_to_connection => 'Bağlantıyı Kapatmayı Onayla ?';

  @override
  String get ttl_delete => 'TTL Ayarı <= 0 Olan Anahtarlar Doğrudan Silinecek';

  @override
  String get max_page_reached => 'Maks. Sayfaya Ulaşıldı';

  @override
  String get add_new_key => 'Yeni Anahtar';

  @override
  String get enter_new_key => 'Önce Yeni Anahtarın Adını Girin';

  @override
  String get key_type => 'Anahtar Tipi';

  @override
  String get save => 'Kaydet';

  @override
  String get enter_to_search => 'Arama Yapmak İçin';

  @override
  String get export_success => 'Dışa Aktarma Başarılı';

  @override
  String get select_import_file => 'Dosyayı Seçin';

  @override
  String get import_success => 'İçe Aktarma Başarılı';

  @override
  String get put_file_here => 'Dosyayı Buraya Sürükle veya Seç';

  @override
  String get config_connections => 'Bağlantılar';

  @override
  String get import => 'İçe Aktar';

  @override
  String get export => 'Dışa Aktar';

  @override
  String get open => 'Aç';

  @override
  String get close => 'Kapat';

  @override
  String get open_new_tab => 'Yeni Sekmede Aç';

  @override
  String get exact_search => 'Detaylı Arama';

  @override
  String get enter_to_exec =>
      'Komutları Yürütmek için Enter, Geçmişi Değiştirmek için Yukarı ve Aşağı Tuşlarına Basın';

  @override
  String get pre_version => 'Sürüm';

  @override
  String get manual_update => 'Manuel İndirme';

  @override
  String get retry_too_many_times =>
      'Yeniden Bağlanmak İçin Çok Fazla Deneme Yapıldı. Lütfen Sunucu Durumunu Kontrol Edin';

  @override
  String get key_to_search => 'Anahtar Kelime Araması';

  @override
  String get search_connection => 'Bağlantıyı Ara';

  @override
  String get begin_update => 'Güncelle';

  @override
  String get ignore_this_version => 'Bu sürümü yok sayın';

  @override
  String get check_update => 'Güncellemeleri Denetle';

  @override
  String get update_checking =>
      'Güncellemeler Kontrol Ediliyor, Birkaç Dakika Bekleyin ...';

  @override
  String get update_available => 'Yeni Sürüm Bulundu';

  @override
  String get update_not_available => 'Uygulamanız Güncel';

  @override
  String get update_error => 'Güncelleştirme Başarısız';

  @override
  String get update_downloading => 'İndiriliyor...';

  @override
  String get update_download_progress => 'İndirme Durumu';

  @override
  String get update_downloaded =>
      '\'Güncelleme İndirme Tamamlandı, Lütfen Uygulamanızı Yeniden Başlatın.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac Otomatik Güncellemeyi Desteklemez, Lütfen Manuel Olarak <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">İndirin</a> ve Yükleyin,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Yazı Tipi Ailesi';

  @override
  String get font_faq_title => 'Yazı Tipi Ayar Talimatları';

  @override
  String get font_faq => '\'1. Birden fazla yazı tipi ayarlanabilir<br>';

  @override
  String get private_key_faq =>
      '\'<pre>-----BEGIN RSA PRIVATE KEY-----</pre> ile başlayan RSA formatlı özel anahtar desteklenir';

  @override
  String get dark_mode => 'Siyah Tema';

  @override
  String get load_more_keys => 'devamını yükle';

  @override
  String get key_name => 'Anahtar Adı';

  @override
  String get project_home => 'Proje Ana Sayfası';

  @override
  String get cluster_faq =>
      'Doldurmak için, kümedeki herhangi bir düğümü seçin, diğer düğümler otomatik olarak tanımlanacaktır.';

  @override
  String get redis_status => 'Redis Bilgisi';

  @override
  String confirm_flush_db(Object db) {
    return 'Db $db içindeki tüm anahtarları silmek istiyor musunuz?';
  }

  @override
  String get flushdb => 'Veritabanını Temizle';

  @override
  String flushdb_prompt(Object txt) {
    return 'Giriş \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Bilgi komutu yürütme istisnası (devre dışı bırakılmış olabilir), yeniden bilgi gösterilemiyor';

  @override
  String get page_zoom => 'Sayfa Yakınlaştırma';

  @override
  String get scan_disabled =>
      'Tarama komutu yürütme istisnası (devre dışı bırakılmış olabilir), anahtar listesi görüntülenemiyor';

  @override
  String get key_type_not_support =>
      'Görsel görüntüler bu tür için desteklenmiyor. Lütfen konsolu kullanın';

  @override
  String get delete_folder => 'Tüm Klasörü Tara ve Sil';

  @override
  String get multiple_select => 'Çoklu Seçim';

  @override
  String get copy => 'Kopyala';

  @override
  String get copy_success => 'Başarıyla kopyalandı';

  @override
  String get keys_to_be_deleted => 'Silinecek Anahtarlar';

  @override
  String get delete_all => 'Hepsini sil';

  @override
  String get clear_cache => 'Önbelleği Temizle';

  @override
  String get mark_color => 'Mark rengi';

  @override
  String get key_no_permission =>
      'Dosya okuma izninin süresi doldu, lütfen anahtar dosyasını manuel olarak yeniden seçin';

  @override
  String get toggle_check_all => 'Tümünü seç | Seçimini kaldır';

  @override
  String get select_lang => 'Dil Seçin';

  @override
  String get clear_cache_tip =>
      'İstemcide bir sorun olduğunda, bu işlem istemciyi geri yüklemek için tüm bağlantıları ve yapılandırmaları silecektir';

  @override
  String get detail => 'Detay';

  @override
  String get separator_tip =>
      'Ağaç görünümünün ayırıcısı, ağacı devre dışı bırakmak için boş olarak ayarlanır ve anahtarları liste olarak görüntüler';

  @override
  String get confirm_modify_unvisible_content =>
      'İçerik görünmez karakterler içeriyor, \"Hex View\" içinde güvenle düzenleyebilirsiniz. \"Text View\" de düzenlemeye devam etmek kodlama hatalarına neden oluyorsa, devam edeceğinizden emin misiniz?';

  @override
  String get keys_per_loading => 'Anahtar Sayısı';

  @override
  String get keys_per_loading_tip =>
      'Her seferinde yüklenen anahtar sayısı. Çok büyük ayarlamak performansı etkileyebilir';

  @override
  String get host => 'Adres';

  @override
  String get port => 'Port';

  @override
  String get username => 'Kullanıcı adı';

  @override
  String get password => 'Parola';

  @override
  String get connection_name => 'Bağlantı adı';

  @override
  String get separator => 'Ayırıcı';

  @override
  String get timeout => 'Zaman aşımı';

  @override
  String get private_key => 'Özel anahtar';

  @override
  String get public_key => 'Genel anahtar';

  @override
  String get authority => 'Yetki';

  @override
  String get redis_node_password => 'Redis düğüm şifresi';

  @override
  String get master_group_name => 'Master Grubunun Adı';

  @override
  String get command_log => 'Günlük';

  @override
  String get sentinel_faq =>
      'Birden fazla nöbetçiden birini seçebilirsiniz. Lütfen adres, bağlantı noktası ve parola için sentinel yapılandırmasını doldurun. Redis düğüm parolası, nöbetçi tarafından izlenen Ana düğümün parolasıdır.';

  @override
  String get hotkey => 'Kısayol Tuşu';

  @override
  String get persist => 'Bitiş Süresini Kaldır';

  @override
  String get custom_formatter => 'Özel Biçimlendirici';

  @override
  String get edit => 'Düzenle';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Özelleştir';

  @override
  String get hide_window => 'Pencereyi gizle';

  @override
  String get minimize_window => 'Pencereleri küçültür';

  @override
  String get maximize_window => 'Pencereyi büyüt';

  @override
  String get load_all_keys => 'hepsini yükle';

  @override
  String get show_load_all_keys =>
      'Tüm anahtarları yüklemek için etkinleştir düğmesi';

  @override
  String get load_all_keys_tip =>
      'Tüm anahtarları bir kerede yükleyin. Anahtar sayısı çok fazlaysa, istemci takılabilir. Lütfen doğru kullanın';

  @override
  String tree_node_overflow(Object num) {
    return 'Çok fazla anahtar veya klasör var, yalnızca $num görüntüleme için ayrıldı. Anahtarınız burada değilse bulanık arama önerilir, veya anahtarı klasöre yaymak için bir ayırıcı ayarlayın';
  }

  @override
  String get connection_readonly =>
      'Salt okunur mod. Eklemek, düzenlemek ve silmek yasaktır';

  @override
  String get memory_analysis => 'Bellek Analizi';

  @override
  String get begin => 'Başlat';

  @override
  String get pause => 'Duraklat';

  @override
  String get restart => 'Tekrar başlat';

  @override
  String max_display(Object num) {
    return 'Maksimum ekran sayısı: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Maksimum tarama sayısı: $num';
  }

  @override
  String get close_left => 'Sol Sekmeleri Kapat';

  @override
  String get close_right => 'Sağ Sekmeleri Kapat';

  @override
  String get close_other => 'Diğer Sekmeleri Kapat';

  @override
  String get slow_log => 'Yavaş Sorgu';

  @override
  String get load_current_folder => 'Yalnızca Geçerli Klasörü Yükle';

  @override
  String get custom_name => 'Özel Ad';

  @override
  String get theme_select => 'Renk Teması';

  @override
  String get theme_system => 'Sistem';

  @override
  String get theme_light => 'Işık';

  @override
  String get theme_dark => 'Karanlık';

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
