// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get new_connection => 'Nueva Conexión';

  @override
  String get refresh_connection => 'Refrescar';

  @override
  String get edit_connection => 'Editar Conexión';

  @override
  String get duplicate_connection => 'Copiar Conexión';

  @override
  String get del_connection => 'Eliminar Conexión';

  @override
  String get close_connection => 'Cerrar Conexión';

  @override
  String get add_new_line => 'Añadir Nueva Linea';

  @override
  String get dump_to_clipboard => 'Copiar como comando';

  @override
  String get redis_version => 'Versión Redis';

  @override
  String get process_id => 'ID Proceso';

  @override
  String get used_memory => 'Memoria Usada';

  @override
  String get used_memory_peak => 'Pico Memoria Usada';

  @override
  String get used_memory_lua => 'Lua Memoria Usada';

  @override
  String get connected_clients => 'Clientes Conectados';

  @override
  String get total_connections_received => 'Conexiones Totales';

  @override
  String get total_commands_processed => 'Comandos Totales';

  @override
  String get key_statistics => 'Estadisticas Clave';

  @override
  String get all_redis_info => 'Toda Información Redis';

  @override
  String get server => 'Servidor';

  @override
  String get memory => 'Memoria';

  @override
  String get stats => 'Estadísticas';

  @override
  String get settings => 'Ajustes';

  @override
  String get ui_settings => 'Apariencia';

  @override
  String get feature_settings => 'Función';

  @override
  String get common_settings => 'General';

  @override
  String get confirm_to_delete_row_data =>
      '¿Seguro quiere eliminar los datos de la fila?';

  @override
  String get delete_success => 'Eliminado Correcto';

  @override
  String get delete_failed => 'Eliminado Fallido';

  @override
  String get modify_success => 'Modificación Correcta';

  @override
  String get modify_failed => 'Modificación Fallida';

  @override
  String get add_success => 'Añadido Correctamente';

  @override
  String get add_failed => 'Añadido Fallido';

  @override
  String get value_exists => 'Valor ya existente';

  @override
  String get value_not_exists => 'El valor no existe';

  @override
  String get refresh_success => 'Refresco Correcto';

  @override
  String get click_enter_to_rename => 'Click o Presiona Enter para Renombrar';

  @override
  String get click_enter_to_ttl =>
      'lick o Presiona Enter para Modificar el TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return '¿Confirma eliminar $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Confirma renombrar $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Editar Linea';

  @override
  String get auto_refresh => 'Auto Refresco';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Auto Refresco Switch, Refrescar cara $interval segundos';
  }

  @override
  String get key_not_exists => 'Clave no existe';

  @override
  String get collapse_all => 'Contraer Todo';

  @override
  String get expand_all => 'Expandir All';

  @override
  String get json_format_failed => 'Error al parsear el Json';

  @override
  String get msgpack_format_failed => 'Error al parsear Msgpack';

  @override
  String get php_unserialize_format_failed => 'Error al deserializar PHP';

  @override
  String get clean_up => 'Limpiar';

  @override
  String get redis_console => 'Consola Redis';

  @override
  String get confirm_to_delete_connection => '¿Confirma eliminar la conexión?';

  @override
  String get connection_exists => 'Configuración de conexión ya existe';

  @override
  String get close_to_edit_connection =>
      'Debe cerrar la conexión antes de editar';

  @override
  String get close_to_connection => '¿Confirma cerrar la conexión?';

  @override
  String get ttl_delete => 'Ajustar TTL<=0 eliminará la clave directamente';

  @override
  String get max_page_reached => 'Página máxima alcanzada';

  @override
  String get add_new_key => 'Nueva Clave';

  @override
  String get enter_new_key => 'Ingrese su nuevo nombre de clave primero';

  @override
  String get key_type => 'Tipo de Clave';

  @override
  String get save => 'Guardar';

  @override
  String get enter_to_search => 'Enter para buscar';

  @override
  String get export_success => 'Exportación Correcta';

  @override
  String get select_import_file => 'Selecciona el Fichero';

  @override
  String get import_success => 'Importación Correcta';

  @override
  String get put_file_here => 'Suelta un fichero aquí o Pincha en Seleccionar';

  @override
  String get config_connections => 'Conexiones';

  @override
  String get import => 'Importar';

  @override
  String get export => 'Exportar';

  @override
  String get open => 'Abrir';

  @override
  String get close => 'Cerrar';

  @override
  String get open_new_tab => 'Abrir en nueva Pestaña';

  @override
  String get exact_search => 'Búsqueda exacta';

  @override
  String get enter_to_exec =>
      'Presione Enter para ejecutar comandos, arriba y abajo para cambiar el historial';

  @override
  String get pre_version => 'Versión';

  @override
  String get manual_update => 'Descarga Manual';

  @override
  String get retry_too_many_times =>
      'Demasiados intentos de reconexión. Verifique el estado del servidor';

  @override
  String get key_to_search => 'Búsqueda por palabra clave';

  @override
  String get search_connection => 'Conexión de búsqueda';

  @override
  String get begin_update => 'Actualizar';

  @override
  String get ignore_this_version => 'Ignorar esta versión';

  @override
  String get check_update => 'Comprobar actualizaciones';

  @override
  String get update_checking =>
      'Comprobando actualizaciones, espere un momento...';

  @override
  String get update_available => 'Nueva Versión Encontrada';

  @override
  String get update_not_available => 'Tu versión está actualizada';

  @override
  String get update_error => 'Actualización Fallida';

  @override
  String get update_downloading => 'Descargando...';

  @override
  String get update_download_progress => 'Progreso de la descarga';

  @override
  String get update_downloaded =>
      '\'Descarga de actualización completada, por favor, reinicia la aplicaicón.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac no soporte actualizaciones automáticas. Manualmente puede <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">Descargarla</a> y reinstalarla,';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Familia de la Fuente';

  @override
  String get font_faq_title => 'Instrucciones Ajuste Fuente';

  @override
  String get font_faq => '\'1. Se pueden configurar varias fuentes<br>';

  @override
  String get private_key_faq =>
      '\'Se admite la clave privada en formato RSA, que comienza con <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Modo Oscuro';

  @override
  String get load_more_keys => 'cargar más';

  @override
  String get key_name => 'Nombre Clave';

  @override
  String get project_home => 'Home Proyecto';

  @override
  String get cluster_faq =>
      'Seleccione cualquier nodo en el clúster para completar, y otros nodos se identificarán automáticamente.';

  @override
  String get redis_status => 'Redis Info';

  @override
  String confirm_flush_db(Object db) {
    return '¿Confirmar para eliminar todas las claves en db$db ?';
  }

  @override
  String get flushdb => 'Vaciar DB';

  @override
  String flushdb_prompt(Object txt) {
    return 'Input \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Excepción de ejecución de comando de información (puede haberse deshabilitado), no se puede mostrar la información de redis';

  @override
  String get page_zoom => 'Zoom Página';

  @override
  String get scan_disabled =>
      'Excepción de ejecución de comando de escaneo (puede haberse deshabilitado), no se puede mostrar la lista de claves';

  @override
  String get key_type_not_support =>
      'La visualización visual no es compatible con este tipo. Utilice la consola';

  @override
  String get delete_folder => 'Escanear y eliminar toda la carpeta';

  @override
  String get multiple_select => 'Selección múltiple';

  @override
  String get copy => 'Copiar';

  @override
  String get copy_success => 'Copiado correcto';

  @override
  String get keys_to_be_deleted => 'Claves a ser eliminadas';

  @override
  String get delete_all => 'Eliminar todas';

  @override
  String get clear_cache => 'Limpiar Cache';

  @override
  String get mark_color => 'Color de marca';

  @override
  String get key_no_permission =>
      'El permiso de lectura de archivos ha caducado, vuelva a seleccionar el archivo clave manualmente';

  @override
  String get toggle_check_all => 'Seleccionar todos | Deseleccionar todos';

  @override
  String get select_lang => 'Seleccione el idioma';

  @override
  String get clear_cache_tip =>
      'Cuando hay un problema con el cliente, esta operación eliminará todas las conexiones y configuraciones para recuperar el cliente';

  @override
  String get detail => 'Detalle';

  @override
  String get separator_tip =>
      'El separador de la vista de árbol, establecido en vacío para deshabilitar el árbol y mostrar las teclas como una lista';

  @override
  String get confirm_modify_unvisible_content =>
      'El contenido contiene caracteres invisibles, puede editar de forma segura en la \"Vista hexadecimal\". Si continuar editando en la \"Vista de texto\" puede causar errores de codificación, ¿desea continuar?';

  @override
  String get keys_per_loading => 'Numeros por Carga';

  @override
  String get keys_per_loading_tip =>
      'El número de claves cargadas cada vez. Un ajuste demasiado grande puede afectar el rendimiento';

  @override
  String get host => 'Host';

  @override
  String get port => 'Puerto';

  @override
  String get username => 'Usuario';

  @override
  String get password => 'Password';

  @override
  String get connection_name => 'Nombre de la Conexión';

  @override
  String get separator => 'Separador';

  @override
  String get timeout => 'Timeout';

  @override
  String get private_key => 'Clave Privada';

  @override
  String get public_key => 'Clave Pública';

  @override
  String get authority => 'Autoridad';

  @override
  String get redis_node_password => 'Redis Node Password';

  @override
  String get master_group_name => 'Nombre Grupo Maestro';

  @override
  String get command_log => 'Log';

  @override
  String get sentinel_faq =>
      'Puede elegir uno de varios centinelas. Complete la configuración de Sentinel para la dirección, el puerto y la contraseña. La contraseña del nodo Redis es la contraseña del nodo maestro monitoreado por el centinela.';

  @override
  String get hotkey => 'Hot Key';

  @override
  String get persist => 'Eliminar tiempo expiración';

  @override
  String get custom_formatter => 'Formato Personalizado';

  @override
  String get edit => 'Editar';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Personalizar';

  @override
  String get hide_window => 'Ocultar Ventana';

  @override
  String get minimize_window => 'Minimizar Ventana';

  @override
  String get maximize_window => 'Maximizar Ventana';

  @override
  String get load_all_keys => 'Cargar todo';

  @override
  String get show_load_all_keys =>
      'Habilitar botón para cargar todas las claves';

  @override
  String get load_all_keys_tip =>
      'Cargue todas las claves a la vez. Si el número de claves es demasiado grande, el cliente puede atascarse. Por favor úsalo correctamente';

  @override
  String tree_node_overflow(Object num) {
    return 'Demasiadas claves o carpetas, mantenga solo $num para mostrar. Si su clave no está aquí, se recomienda una búsqueda aproximada o configure el separador para distribuir las claves en carpetas';
  }

  @override
  String get connection_readonly =>
      'Modo de solo lectura. Prohibido agregar, editar y borrar';

  @override
  String get memory_analysis => 'Análisis de memoria';

  @override
  String get begin => 'Iniciar';

  @override
  String get pause => 'Pausar';

  @override
  String get restart => 'Reiniciar';

  @override
  String max_display(Object num) {
    return 'Número máximo de visualizaciones:  $num';
  }

  @override
  String max_scan(Object num) {
    return 'Número máximo de escaneos:  $num';
  }

  @override
  String get close_left => 'Cerrar pestañas izquierdas';

  @override
  String get close_right => 'Cerrar pestañas derechas';

  @override
  String get close_other => 'Cerrar otras pestañas';

  @override
  String get slow_log => 'Consulta lenta';

  @override
  String get load_current_folder => 'Cargar solo la carpeta actual';

  @override
  String get custom_name => 'Nombre personalizado';

  @override
  String get theme_select => 'Tema de color';

  @override
  String get theme_system => 'Sistema';

  @override
  String get theme_light => 'Luz';

  @override
  String get theme_dark => 'Oscuro';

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
