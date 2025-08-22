// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get new_connection => 'Nova Conexão';

  @override
  String get refresh_connection => 'Atualizar';

  @override
  String get edit_connection => 'Editar Conexão';

  @override
  String get duplicate_connection => 'Copiar Conexão';

  @override
  String get del_connection => 'Deletar Conexão';

  @override
  String get close_connection => 'Encerrar Conexão';

  @override
  String get add_new_line => 'Adicionar nova linha';

  @override
  String get dump_to_clipboard => 'Copiar como comando';

  @override
  String get redis_version => 'Versão do Redis';

  @override
  String get process_id => 'ID do processo';

  @override
  String get used_memory => 'Memória utilizada';

  @override
  String get used_memory_peak => 'Pico de Memória Utilizada';

  @override
  String get used_memory_lua => 'Memória Utilizada Lua';

  @override
  String get connected_clients => 'Clientes conectados';

  @override
  String get total_connections_received => 'Total de Conexões';

  @override
  String get total_commands_processed => 'Total de Comandos';

  @override
  String get key_statistics => 'Principais estatísticas';

  @override
  String get all_redis_info => 'Todas as informações do Redis';

  @override
  String get server => 'Servidor';

  @override
  String get memory => 'Memória';

  @override
  String get stats => 'Estatísticas';

  @override
  String get settings => 'Configurações';

  @override
  String get ui_settings => 'Aparência';

  @override
  String get feature_settings => 'Função';

  @override
  String get common_settings => 'Geral';

  @override
  String get confirm_to_delete_row_data =>
      'Você deseja excluir os dados da linha?';

  @override
  String get delete_success => 'Deleção executada com sucesso';

  @override
  String get delete_failed => 'Houve uma falha na deleção';

  @override
  String get modify_success => 'Modificação executada com sucesso';

  @override
  String get modify_failed => 'Houve uma falha na modifição';

  @override
  String get add_success => 'Sucesso ao adicionar';

  @override
  String get add_failed => 'Falha ao adicionar';

  @override
  String get value_exists => 'Valor existente';

  @override
  String get value_not_exists => 'O valor não existe';

  @override
  String get refresh_success => 'Sucesso ao atualizar';

  @override
  String get click_enter_to_rename => 'Clique ou pressione Enter para renomear';

  @override
  String get click_enter_to_ttl =>
      'Clique ou pressione Enter para modificar TTL';

  @override
  String confirm_to_delete_key(Object key) {
    return 'Você deseja deletar $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return 'Confirmar o renome $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => 'Editar linha';

  @override
  String get auto_refresh => 'Atualização Automática';

  @override
  String auto_refresh_tip(Object interval) {
    return 'Interruptor de atualização automática, atualiza a cada $interval segundos';
  }

  @override
  String get key_not_exists => 'Chave não existe';

  @override
  String get collapse_all => 'Recolher todos';

  @override
  String get expand_all => 'Expandir todos';

  @override
  String get json_format_failed => 'Falha na análise do JSON';

  @override
  String get msgpack_format_failed => 'Falha na análise do Msgpack';

  @override
  String get php_unserialize_format_failed => 'Falha na desserialização do PHP';

  @override
  String get clean_up => 'Limpar';

  @override
  String get redis_console => 'Console do Redis';

  @override
  String get confirm_to_delete_connection => 'Você deseja deletar a conexão?';

  @override
  String get connection_exists => 'A configuração de conexão já existe';

  @override
  String get close_to_edit_connection =>
      'Você deve encerrar a conexão antes de editar';

  @override
  String get close_to_connection => 'Você deseja encerrar a conexão?';

  @override
  String get ttl_delete => 'Definir TTL <= 0 excluirá a chave diretamente';

  @override
  String get max_page_reached => 'Máxima página alcançada';

  @override
  String get add_new_key => 'Nova Chave';

  @override
  String get enter_new_key => 'Digite um novo nome de chave primeiro';

  @override
  String get key_type => 'Tipo da Chave';

  @override
  String get save => 'Salvar';

  @override
  String get enter_to_search => 'Tecle ENTER para procurar';

  @override
  String get export_success => 'Sucesso na Exportação';

  @override
  String get select_import_file => 'Selecione o arquivo';

  @override
  String get import_success => 'Sucesso na importação';

  @override
  String get put_file_here =>
      'Arraste o arquivo aqui ou clique para selecionar';

  @override
  String get config_connections => 'Conexões';

  @override
  String get import => 'Importar';

  @override
  String get export => 'Exportar';

  @override
  String get open => 'Abrir';

  @override
  String get close => 'Encerrar';

  @override
  String get open_new_tab => 'Abrir em uma nova aba';

  @override
  String get exact_search => 'Procura exata';

  @override
  String get enter_to_exec =>
      'Pressione Enter para comandos de execução, para cima e para baixo para alternar o histórico';

  @override
  String get pre_version => 'Versão';

  @override
  String get manual_update => 'Download manual';

  @override
  String get retry_too_many_times =>
      'Muitas tentativas de reconexões. Verifique o status do servidor';

  @override
  String get key_to_search => 'Pesquisa por palavra-chave';

  @override
  String get search_connection => 'Conexão de pesquisa';

  @override
  String get begin_update => 'Atualizar';

  @override
  String get ignore_this_version => 'Ignore esta versão';

  @override
  String get check_update => 'Checar atualização';

  @override
  String get update_checking =>
      'Procurando por atualizações existentes, aguarde um momento...';

  @override
  String get update_available => 'Nova versão encontrada';

  @override
  String get update_not_available =>
      'A sua aplicação está na versão mais recente';

  @override
  String get update_error => 'Falha na atualização';

  @override
  String get update_downloading => 'Downloading...';

  @override
  String get update_download_progress => 'Download em progresso';

  @override
  String get update_downloaded =>
      '\'Download da atualização concluído, reinicie seu aplicativo por favor.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac não suporta atualização automática, faça o <a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">download</a> e reinstale manualmente, ';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => 'Font Family';

  @override
  String get font_faq_title => 'Instruções de configuração de fonte';

  @override
  String get font_faq => '\'1. Múltiplas fontes podem ser definidas <br>';

  @override
  String get private_key_faq =>
      '\'A chave privada de formato RSA é compatível e começa com <pre>-----BEGIN RSA PRIVATE KEY-----</pre>';

  @override
  String get dark_mode => 'Modo noturno';

  @override
  String get load_more_keys => 'carregar mais';

  @override
  String get key_name => 'Nome da Chave';

  @override
  String get project_home => 'Home do Projeto';

  @override
  String get cluster_faq =>
      'Selecione qualquer nó no cluster para preencher e outros nós serão identificados automaticamente.';

  @override
  String get redis_status => 'Informações do Redis';

  @override
  String confirm_flush_db(Object db) {
    return 'Confirme a exclusão de todas as chaves em db $db?';
  }

  @override
  String get flushdb => 'Flush DB';

  @override
  String flushdb_prompt(Object txt) {
    return 'Entrada \"$txt\"';
  }

  @override
  String get info_disabled =>
      'Exceção de execução do comando de informação (pode ter sido desativado), as informações do redis não podem ser exibidas';

  @override
  String get page_zoom => 'Zoom da página';

  @override
  String get scan_disabled =>
      'Exceção de execução do comando de scan (pode ter sido desativada), a lista de chaves não pode ser exibida';

  @override
  String get key_type_not_support =>
      'Visual display não é suportado para este tipo. Por favor, use console';

  @override
  String get delete_folder => 'Verificar e excluir a pasta inteira';

  @override
  String get multiple_select => 'Múltiplas Seleções';

  @override
  String get copy => 'Copiar';

  @override
  String get copy_success => 'Copiado com sucesso';

  @override
  String get keys_to_be_deleted => 'Chaves a serem apagadas';

  @override
  String get delete_all => 'Apagar Tudo';

  @override
  String get clear_cache => 'Limpar cache';

  @override
  String get mark_color => 'Cor da marca';

  @override
  String get key_no_permission =>
      'A permissão de leitura do arquivo expirou, selecione novamente o arquivo de chave manualmente';

  @override
  String get toggle_check_all => 'Selecionar tudo | Desmarcar tudo';

  @override
  String get select_lang => 'Selecione o idioma';

  @override
  String get clear_cache_tip =>
      'Quando há um problema com o cliente, esta operação irá deletar todas as conexões e configurações para restaurar o cliente';

  @override
  String get detail => 'Detalhe';

  @override
  String get separator_tip =>
      'O separador da visualização em árvore, definido como vazio para desativar a árvore e exibir as chaves como lista';

  @override
  String get confirm_modify_unvisible_content =>
      'O conteúdo contém caracteres invisíveis, você pode editar com segurança no \"Hex View\". Se continuar a editar em \"Text View\" pode causar erros de codificação, deseja continuar?';

  @override
  String get keys_per_loading => 'Número de chaves';

  @override
  String get keys_per_loading_tip =>
      'O número de chaves carregadas a cada vez. A configuração muito grande pode afetar o desempenho';

  @override
  String get host => 'Morada';

  @override
  String get port => 'Porta';

  @override
  String get username => 'Nome do usuário';

  @override
  String get password => 'Senha';

  @override
  String get connection_name => 'Nome personalizado';

  @override
  String get separator => 'Separador';

  @override
  String get timeout => 'Tempo esgotado';

  @override
  String get private_key => 'Chave privada';

  @override
  String get public_key => 'Chave pública';

  @override
  String get authority => 'Autorização';

  @override
  String get redis_node_password => 'Senha do nó Redis';

  @override
  String get master_group_name => 'Nome do Grupo Master';

  @override
  String get command_log => 'Registro';

  @override
  String get sentinel_faq =>
      'Você pode escolher uma das várias sentinelas. Preencha a configuração da sentinela para o endereço, porta e senha. A senha do nó Redis é a senha do nó mestre monitorado pela sentinela.';

  @override
  String get hotkey => 'Tecla de Atalho';

  @override
  String get persist => 'Remover o tempo de expiração';

  @override
  String get custom_formatter => 'Formatador Personalizado';

  @override
  String get edit => 'Edit';

  @override
  String get new_item => 'New';

  @override
  String get custom => 'Customizar';

  @override
  String get hide_window => 'Ocultar janela';

  @override
  String get minimize_window => 'Minimize a janela';

  @override
  String get maximize_window => 'Maximize a janela';

  @override
  String get load_all_keys => 'carregar tudo';

  @override
  String get show_load_all_keys =>
      'Habilite o botão para carregar todas as chaves';

  @override
  String get load_all_keys_tip =>
      'Carregue todas as chaves de uma vez. Se o número de chaves for muito grande, o cliente pode ficar preso. Por favor, use-o corretamente';

  @override
  String tree_node_overflow(Object num) {
    return 'Muitas teclas ou pastas, manter apenas $num para exibição. Se a sua chave não está aqui, é recomendada a pesquisa difusa, ou configurar o separador para espalhar as chaves em pastas';
  }

  @override
  String get connection_readonly =>
      'Modo somente leitura. Adição, edição e exclusão são proibidas';

  @override
  String get memory_analysis => 'Análise de memória';

  @override
  String get begin => 'Começar';

  @override
  String get pause => 'Pausa';

  @override
  String get restart => 'Reiniciar';

  @override
  String max_display(Object num) {
    return 'Número máximo de exibições: $num';
  }

  @override
  String max_scan(Object num) {
    return 'Número máximo de verificações: $num';
  }

  @override
  String get close_left => 'Fechar abas esquerdas';

  @override
  String get close_right => 'Fechar abas direitas';

  @override
  String get close_other => 'Fechar outras guias';

  @override
  String get slow_log => 'Consulta lenta';

  @override
  String get load_current_folder => 'Carregar apenas a pasta atual';

  @override
  String get custom_name => 'Nome personalizado';

  @override
  String get theme_select => 'Tema de Cores';

  @override
  String get theme_system => 'Sistema';

  @override
  String get theme_light => 'Luz';

  @override
  String get theme_dark => 'Escuro';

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
