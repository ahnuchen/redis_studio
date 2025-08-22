// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get new_connection => '新建连接';

  @override
  String get refresh_connection => '刷新';

  @override
  String get edit_connection => '编辑连接';

  @override
  String get duplicate_connection => '复制连接';

  @override
  String get del_connection => '删除连接';

  @override
  String get close_connection => '关闭连接';

  @override
  String get add_new_line => '添加新行';

  @override
  String get dump_to_clipboard => '复制为命令';

  @override
  String get redis_version => 'Redis版本';

  @override
  String get process_id => '进程ID';

  @override
  String get used_memory => '已用内存';

  @override
  String get used_memory_peak => '内存占用峰值';

  @override
  String get used_memory_lua => 'Lua占用内存';

  @override
  String get connected_clients => '客户端连接数';

  @override
  String get total_connections_received => '历史连接数';

  @override
  String get total_commands_processed => '历史命令数';

  @override
  String get key_statistics => '键值统计';

  @override
  String get all_redis_info => 'Redis信息全集';

  @override
  String get server => '服务器';

  @override
  String get memory => '内存';

  @override
  String get stats => '状态';

  @override
  String get settings => '基础设置';

  @override
  String get ui_settings => '外观';

  @override
  String get feature_settings => '功能';

  @override
  String get common_settings => '通用';

  @override
  String get confirm_to_delete_row_data => '确认删除该行数据？';

  @override
  String get delete_success => '删除成功';

  @override
  String get delete_failed => '删除失败';

  @override
  String get modify_success => '修改成功';

  @override
  String get modify_failed => '修改失败';

  @override
  String get add_success => '添加成功';

  @override
  String get add_failed => '添加失败';

  @override
  String get value_exists => '值已存在';

  @override
  String get value_not_exists => '该值不存在';

  @override
  String get refresh_success => '刷新成功';

  @override
  String get click_enter_to_rename => '点击或者按Enter键来重命名';

  @override
  String get click_enter_to_ttl => '点击或者按Enter键来修改过期时间';

  @override
  String confirm_to_delete_key(Object key) {
    return '确认删除 $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return '确认重命名 $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => '修改行';

  @override
  String get auto_refresh => '自动刷新';

  @override
  String auto_refresh_tip(Object interval) {
    return '自动刷新开关，每$interval秒刷新一次';
  }

  @override
  String get key_not_exists => '键不存在';

  @override
  String get collapse_all => '全部折叠';

  @override
  String get expand_all => '全部展开';

  @override
  String get json_format_failed => 'Json 格式化失败';

  @override
  String get msgpack_format_failed => 'Msgpack 格式化失败';

  @override
  String get php_unserialize_format_failed => 'PHP Unserialize 格式化失败';

  @override
  String get clean_up => '清空';

  @override
  String get redis_console => 'Redis 控制台';

  @override
  String get confirm_to_delete_connection => '确认删除连接？';

  @override
  String get connection_exists => '连接配置已存在';

  @override
  String get close_to_edit_connection => '编辑前必须关闭连接，要继续么';

  @override
  String get close_to_connection => '确认关闭连接？';

  @override
  String get ttl_delete => '设置TTL<=0将删除该key，是否确认？';

  @override
  String get max_page_reached => '已到达最大页码';

  @override
  String get add_new_key => '新增Key';

  @override
  String get enter_new_key => '请先输入新的key名称';

  @override
  String get key_type => '类型';

  @override
  String get save => '保存';

  @override
  String get enter_to_search => 'Enter 键进行搜索';

  @override
  String get export_success => '导出成功';

  @override
  String get select_import_file => '选择配置文件';

  @override
  String get import_success => '导入成功';

  @override
  String get put_file_here => '将文件拖到此处，或点击选择';

  @override
  String get config_connections => '连接配置';

  @override
  String get import => '导入';

  @override
  String get export => '导出';

  @override
  String get open => '打开';

  @override
  String get close => '关闭';

  @override
  String get open_new_tab => '新窗口打开';

  @override
  String get exact_search => '精确搜索';

  @override
  String get enter_to_exec => '输入Redis命令后，按Enter键执行，上下键切换历史';

  @override
  String get pre_version => '当前版本';

  @override
  String get manual_update => '手动下载';

  @override
  String get retry_too_many_times => '尝试重连次数过多，请检查Server状态';

  @override
  String get key_to_search => '输入关键字搜索';

  @override
  String get search_connection => '搜索链接';

  @override
  String get begin_update => '更新';

  @override
  String get ignore_this_version => '忽略该版本';

  @override
  String get check_update => '检查更新';

  @override
  String get update_checking => '检查更新中, 请稍后...';

  @override
  String get update_available => '发现新版本';

  @override
  String get update_not_available => '当前为最新版本';

  @override
  String get update_error => '更新失败';

  @override
  String get update_downloading => '下载中...';

  @override
  String get update_download_progress => '下载进度';

  @override
  String get update_downloaded => '更新下载完成，重启客户端生效.';

  @override
  String get tips => '如果您使用的是Windows，关闭软件后，请等待桌面图标刷新到正常状态(约10秒)，然后再重新打开即可';

  @override
  String get mac_not_support_auto_update => 'Mac暂时不支持自动更新，请手动下载后重新安装';

  @override
  String get br_hr_br_love => '❤️如果您觉得好用，可以通过AppStore赞助，并由AppStore帮您自动更新';

  @override
  String get font_family => '字体选择';

  @override
  String get font_faq_title => '字体设置说明';

  @override
  String get font_faq => '1. 可以设置多个字体<br>2. 字体选择是有序的，建议首先选择英文字体，然后再选择中文字体<br>';

  @override
  String get private_key_faq =>
      '目前支持RSA格式私钥，即以<pre>-----BEGIN RSA PRIVATE KEY-----</pre>开头';

  @override
  String get dark_mode => '深色模式';

  @override
  String get load_more_keys => '加载更多';

  @override
  String get key_name => '键名';

  @override
  String get project_home => '项目主页';

  @override
  String get cluster_faq => '选择集群中任一节点配置填入即可，会自动识别其它节点';

  @override
  String get redis_status => 'Redis信息';

  @override
  String confirm_flush_db(Object db) {
    return '确认删除db$db中的所有键值么？';
  }

  @override
  String get flushdb => '删除所有键';

  @override
  String flushdb_prompt(Object txt) {
    return '请输入 $txt';
  }

  @override
  String get info_disabled => 'Info命令执行异常（可能已被禁用），无法显示Redis信息';

  @override
  String get page_zoom => '页面缩放';

  @override
  String get scan_disabled => 'Scan命令执行异常（可能已被禁用），无法显示Key列表';

  @override
  String get key_type_not_support => '该类型暂不支持可视化展示，请使用命令行进行操作';

  @override
  String get delete_folder => '扫描并删除整个文件夹';

  @override
  String get multiple_select => '多项选择';

  @override
  String get copy => '复制';

  @override
  String get copy_success => '复制成功';

  @override
  String get keys_to_be_deleted => '即将删除的键值';

  @override
  String get delete_all => '全部删除';

  @override
  String get clear_cache => '清除缓存';

  @override
  String get mark_color => '标记颜色';

  @override
  String get key_no_permission => '文件读取权限已过期，请手动重新选择密钥文件';

  @override
  String get toggle_check_all => '全选 | 取消全选';

  @override
  String get select_lang => '选择语言';

  @override
  String get clear_cache_tip => '当客户端出现问题时，该操作会删除所有连接和配置，用于恢复客户端';

  @override
  String get detail => '详情';

  @override
  String get separator_tip => '树状显示的分隔符，设置为空可以禁用树状图，直接以列表展示';

  @override
  String get confirm_modify_unvisible_content =>
      '内容中包含不可见字符，你可以在Hex视图中进行安全编辑。如果继续在Text视图中编辑可能会导致编码错误，确定继续么？';

  @override
  String get keys_per_loading => '加载数量';

  @override
  String get keys_per_loading_tip => '每次加载的key数量, 设置过大可能会影响性能';

  @override
  String get host => '地址';

  @override
  String get port => '端口';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get connection_name => '连接名称';

  @override
  String get separator => '分隔符';

  @override
  String get timeout => '超时';

  @override
  String get private_key => '私钥';

  @override
  String get public_key => '公钥';

  @override
  String get authority => '授权';

  @override
  String get redis_node_password => 'Redis节点密码';

  @override
  String get master_group_name => 'Master组名称';

  @override
  String get command_log => '日志';

  @override
  String get sentinel_faq =>
      '多个哨兵任选其一即可，地址、端口、密码请填写哨兵配置，Redis节点密码为哨兵监听的Master节点密码';

  @override
  String get hotkey => '快捷键';

  @override
  String get persist => '持久化';

  @override
  String get custom_formatter => '自定义格式化';

  @override
  String get edit => '编辑';

  @override
  String get new_item => '新增';

  @override
  String get custom => '自定义';

  @override
  String get hide_window => '隐藏窗口';

  @override
  String get minimize_window => '最小化窗口';

  @override
  String get maximize_window => '最大化窗口';

  @override
  String get load_all_keys => '加载所有';

  @override
  String get show_load_all_keys => '启用按钮以加载所有键';

  @override
  String get load_all_keys_tip => '一次性加载所有key，当key的数量过多时，有可能会导致客户端卡顿，请酌情使用';

  @override
  String tree_node_overflow(Object num) {
    return 'key或者文件夹数量过多，仅保留$num个进行展示。如未找到所需key，建议使用模糊搜索，或者设置分隔符来将key分散到文件夹中';
  }

  @override
  String get connection_readonly => '只读模式，禁止新增、编辑和删除';

  @override
  String get memory_analysis => '内存分析';

  @override
  String get begin => '开始';

  @override
  String get pause => '暂停';

  @override
  String get restart => '重新开始';

  @override
  String max_display(Object num) {
    return '最大显示数量: $num';
  }

  @override
  String max_scan(Object num) {
    return '最大扫描数量: $num';
  }

  @override
  String get close_left => '关闭左侧标签';

  @override
  String get close_right => '关闭右侧标签';

  @override
  String get close_other => '关闭其他标签';

  @override
  String get slow_log => '慢查询';

  @override
  String get load_current_folder => '只加载该文件夹';

  @override
  String get custom_name => '自定义名称';

  @override
  String get theme_select => '主题模式';

  @override
  String get theme_system => '跟随系统';

  @override
  String get theme_light => '亮色模式';

  @override
  String get theme_dark => '暗色模式';

  @override
  String get never_expires => '永不过期';

  @override
  String get expired => '已过期';

  @override
  String get days => '天';

  @override
  String get hours => '小时';

  @override
  String get minutes => '分钟';

  @override
  String get seconds => '秒';

  @override
  String get string_value => '字符串值';

  @override
  String get hash_fields => '哈希字段';

  @override
  String get list_items => '列表项';

  @override
  String get set_members => '集合成员';

  @override
  String get sorted_set_members => '有序集合成员';

  @override
  String get member => '成员';

  @override
  String get score => '分数';

  @override
  String get add_field => '添加字段';

  @override
  String get add_item => '添加项';

  @override
  String get add_member => '添加成员';

  @override
  String get loading => '加载中...';

  @override
  String get no_keys_found => '未找到键';

  @override
  String get not_connected => '未连接';

  @override
  String get connect_to_redis => '连接到Redis';

  @override
  String get no_memory_analysis => '无内存分析';

  @override
  String get start_analysis => '开始分析';

  @override
  String get keyspace => '键空间';

  @override
  String get uptime => '运行时间';

  @override
  String get role => '角色';

  @override
  String get mode => '模式';

  @override
  String get mem_fragmentation_ratio => '内存碎片率';

  @override
  String get keyspace_hits => '键空间命中';

  @override
  String get keyspace_misses => '键空间未命中';

  @override
  String get blocked_clients => '阻塞的客户端';

  @override
  String get database => '数据库';

  @override
  String get string => '字符串';

  @override
  String get hash => '哈希';

  @override
  String get list => '列表';

  @override
  String get set => '集合';

  @override
  String get zset => '有序集合';

  @override
  String get allTypes => '所有类型';

  @override
  String get selectKeyToViewValue => '选择键查看值';

  @override
  String get noSlowQueries => '无慢查询';

  @override
  String get redisManager => 'Redis管理器';

  @override
  String get execute => '执行';

  @override
  String get clear => '清除';

  @override
  String get command => '命令';

  @override
  String get result => '结果';

  @override
  String get error => '错误';

  @override
  String get apply => '应用';

  @override
  String get showExpired => '显示已过期';

  @override
  String get useSshTunnel => '使用SSH隧道';

  @override
  String get sshHost => 'SSH主机';

  @override
  String get sshPort => 'SSH端口';

  @override
  String get sshUsername => 'SSH用户名';

  @override
  String get sshPassword => 'SSH密码';

  @override
  String get sshPrivateKey => 'SSH私钥';

  @override
  String get sshPassphrase => 'SSH密码短语';

  @override
  String get useSsl => '使用SSL';

  @override
  String get sslCaCert => 'SSL CA证书';

  @override
  String get sslClientCert => 'SSL客户端证书';

  @override
  String get sslClientKey => 'SSL客户端密钥';

  @override
  String get sslServerName => 'SSL服务器名称';

  @override
  String get sslVerifyServer => '验证服务器证书';

  @override
  String get ttl => 'TTL';

  @override
  String get treeViewSettings => '树状视图设置';

  @override
  String get keySeparator => '键分隔符';

  @override
  String get sentinelNodes => '哨兵节点';

  @override
  String get addSentinelNode => '添加哨兵节点';

  @override
  String get enterName => '输入名称';

  @override
  String get optional => '可选';
}

/// The translations for Chinese, as used in China (`zh_CN`).
class AppLocalizationsZhCn extends AppLocalizationsZh {
  AppLocalizationsZhCn() : super('zh_CN');

  @override
  String get new_connection => '新建连接';

  @override
  String get refresh_connection => '刷新';

  @override
  String get edit_connection => '编辑连接';

  @override
  String get duplicate_connection => '复制连接';

  @override
  String get del_connection => '删除连接';

  @override
  String get close_connection => '关闭连接';

  @override
  String get add_new_line => '添加新行';

  @override
  String get dump_to_clipboard => '复制为命令';

  @override
  String get redis_version => 'Redis版本';

  @override
  String get process_id => '进程ID';

  @override
  String get used_memory => '已用内存';

  @override
  String get used_memory_peak => '内存占用峰值';

  @override
  String get used_memory_lua => 'Lua占用内存';

  @override
  String get connected_clients => '客户端连接数';

  @override
  String get total_connections_received => '历史连接数';

  @override
  String get total_commands_processed => '历史命令数';

  @override
  String get key_statistics => '键值统计';

  @override
  String get all_redis_info => 'Redis信息全集';

  @override
  String get server => '服务器';

  @override
  String get memory => '内存';

  @override
  String get stats => '状态';

  @override
  String get settings => '基础设置';

  @override
  String get ui_settings => '外观';

  @override
  String get feature_settings => '功能';

  @override
  String get common_settings => '通用';

  @override
  String get confirm_to_delete_row_data => '确认删除该行数据？';

  @override
  String get delete_success => '删除成功';

  @override
  String get delete_failed => '删除失败';

  @override
  String get modify_success => '修改成功';

  @override
  String get modify_failed => '修改失败';

  @override
  String get add_success => '添加成功';

  @override
  String get add_failed => '添加失败';

  @override
  String get value_exists => '值已存在';

  @override
  String get value_not_exists => '该值不存在';

  @override
  String get refresh_success => '刷新成功';

  @override
  String get click_enter_to_rename => '点击或者按Enter键来重命名';

  @override
  String get click_enter_to_ttl => '点击或者按Enter键来修改过期时间';

  @override
  String confirm_to_delete_key(Object key) {
    return '确认删除 $key ?';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return '确认重命名 $oldKey -> $newKey ?';
  }

  @override
  String get edit_line => '修改行';

  @override
  String get auto_refresh => '自动刷新';

  @override
  String auto_refresh_tip(Object interval) {
    return '自动刷新开关，每$interval秒刷新一次';
  }

  @override
  String get key_not_exists => '键不存在';

  @override
  String get collapse_all => '全部折叠';

  @override
  String get expand_all => '全部展开';

  @override
  String get json_format_failed => 'Json 格式化失败';

  @override
  String get msgpack_format_failed => 'Msgpack 格式化失败';

  @override
  String get php_unserialize_format_failed => 'PHP Unserialize 格式化失败';

  @override
  String get clean_up => '清空';

  @override
  String get redis_console => 'Redis 控制台';

  @override
  String get confirm_to_delete_connection => '确认删除连接？';

  @override
  String get connection_exists => '连接配置已存在';

  @override
  String get close_to_edit_connection => '编辑前必须关闭连接，要继续么';

  @override
  String get close_to_connection => '确认关闭连接？';

  @override
  String get ttl_delete => '设置TTL<=0将删除该key，是否确认？';

  @override
  String get max_page_reached => '已到达最大页码';

  @override
  String get add_new_key => '新增Key';

  @override
  String get enter_new_key => '请先输入新的key名称';

  @override
  String get key_type => '类型';

  @override
  String get save => '保存';

  @override
  String get enter_to_search => 'Enter 键进行搜索';

  @override
  String get export_success => '导出成功';

  @override
  String get select_import_file => '选择配置文件';

  @override
  String get import_success => '导入成功';

  @override
  String get put_file_here => '将文件拖到此处，或点击选择';

  @override
  String get config_connections => '连接配置';

  @override
  String get import => '导入';

  @override
  String get export => '导出';

  @override
  String get open => '打开';

  @override
  String get close => '关闭';

  @override
  String get open_new_tab => '新窗口打开';

  @override
  String get exact_search => '精确搜索';

  @override
  String get enter_to_exec => '输入Redis命令后，按Enter键执行，上下键切换历史';

  @override
  String get pre_version => '当前版本';

  @override
  String get manual_update => '手动下载';

  @override
  String get retry_too_many_times => '尝试重连次数过多，请检查Server状态';

  @override
  String get key_to_search => '输入关键字搜索';

  @override
  String get search_connection => '搜索链接';

  @override
  String get begin_update => '更新';

  @override
  String get ignore_this_version => '忽略该版本';

  @override
  String get check_update => '检查更新';

  @override
  String get update_checking => '检查更新中, 请稍后...';

  @override
  String get update_available => '发现新版本';

  @override
  String get update_not_available => '当前为最新版本';

  @override
  String get update_error => '更新失败';

  @override
  String get update_downloading => '下载中...';

  @override
  String get update_download_progress => '下载进度';

  @override
  String get update_downloaded => '更新下载完成，重启客户端生效.';

  @override
  String get tips => '如果您使用的是Windows，关闭软件后，请等待桌面图标刷新到正常状态(约10秒)，然后再重新打开即可';

  @override
  String get mac_not_support_auto_update => 'Mac暂时不支持自动更新，请手动下载后重新安装';

  @override
  String get br_hr_br_love => '❤️如果您觉得好用，可以通过AppStore赞助，并由AppStore帮您自动更新';

  @override
  String get font_family => '字体选择';

  @override
  String get font_faq_title => '字体设置说明';

  @override
  String get font_faq => '1. 可以设置多个字体<br>2. 字体选择是有序的，建议首先选择英文字体，然后再选择中文字体<br>';

  @override
  String get private_key_faq =>
      '目前支持RSA格式私钥，即以<pre>-----BEGIN RSA PRIVATE KEY-----</pre>开头';

  @override
  String get dark_mode => '深色模式';

  @override
  String get load_more_keys => '加载更多';

  @override
  String get key_name => '键名';

  @override
  String get project_home => '项目主页';

  @override
  String get cluster_faq => '选择集群中任一节点配置填入即可，会自动识别其它节点';

  @override
  String get redis_status => 'Redis信息';

  @override
  String confirm_flush_db(Object db) {
    return '确认删除db$db中的所有键值么？';
  }

  @override
  String get flushdb => '删除所有键';

  @override
  String flushdb_prompt(Object txt) {
    return '请输入 $txt';
  }

  @override
  String get info_disabled => 'Info命令执行异常（可能已被禁用），无法显示Redis信息';

  @override
  String get page_zoom => '页面缩放';

  @override
  String get scan_disabled => 'Scan命令执行异常（可能已被禁用），无法显示Key列表';

  @override
  String get key_type_not_support => '该类型暂不支持可视化展示，请使用命令行进行操作';

  @override
  String get delete_folder => '扫描并删除整个文件夹';

  @override
  String get multiple_select => '多项选择';

  @override
  String get copy => '复制';

  @override
  String get copy_success => '复制成功';

  @override
  String get keys_to_be_deleted => '即将删除的键值';

  @override
  String get delete_all => '全部删除';

  @override
  String get clear_cache => '清除缓存';

  @override
  String get mark_color => '标记颜色';

  @override
  String get key_no_permission => '文件读取权限已过期，请手动重新选择密钥文件';

  @override
  String get toggle_check_all => '全选 | 取消全选';

  @override
  String get select_lang => '选择语言';

  @override
  String get clear_cache_tip => '当客户端出现问题时，该操作会删除所有连接和配置，用于恢复客户端';

  @override
  String get detail => '详情';

  @override
  String get separator_tip => '树状显示的分隔符，设置为空可以禁用树状图，直接以列表展示';

  @override
  String get confirm_modify_unvisible_content =>
      '内容中包含不可见字符，你可以在Hex视图中进行安全编辑。如果继续在Text视图中编辑可能会导致编码错误，确定继续么？';

  @override
  String get keys_per_loading => '加载数量';

  @override
  String get keys_per_loading_tip => '每次加载的key数量, 设置过大可能会影响性能';

  @override
  String get host => '地址';

  @override
  String get port => '端口';

  @override
  String get username => '用户名';

  @override
  String get password => '密码';

  @override
  String get connection_name => '连接名称';

  @override
  String get separator => '分隔符';

  @override
  String get timeout => '超时';

  @override
  String get private_key => '私钥';

  @override
  String get public_key => '公钥';

  @override
  String get authority => '授权';

  @override
  String get redis_node_password => 'Redis节点密码';

  @override
  String get master_group_name => 'Master组名称';

  @override
  String get command_log => '日志';

  @override
  String get sentinel_faq =>
      '多个哨兵任选其一即可，地址、端口、密码请填写哨兵配置，Redis节点密码为哨兵监听的Master节点密码';

  @override
  String get hotkey => '快捷键';

  @override
  String get persist => '持久化';

  @override
  String get custom_formatter => '自定义格式化';

  @override
  String get edit => '编辑';

  @override
  String get new_item => '新增';

  @override
  String get custom => '自定义';

  @override
  String get hide_window => '隐藏窗口';

  @override
  String get minimize_window => '最小化窗口';

  @override
  String get maximize_window => '最大化窗口';

  @override
  String get load_all_keys => '加载所有';

  @override
  String get show_load_all_keys => '启用按钮以加载所有键';

  @override
  String get load_all_keys_tip => '一次性加载所有key，当key的数量过多时，有可能会导致客户端卡顿，请酌情使用';

  @override
  String tree_node_overflow(Object num) {
    return 'key或者文件夹数量过多，仅保留$num个进行展示。如未找到所需key，建议使用模糊搜索，或者设置分隔符来将key分散到文件夹中';
  }

  @override
  String get connection_readonly => '只读模式，禁止新增、编辑和删除';

  @override
  String get memory_analysis => '内存分析';

  @override
  String get begin => '开始';

  @override
  String get pause => '暂停';

  @override
  String get restart => '重新开始';

  @override
  String max_display(Object num) {
    return '最大显示数量: $num';
  }

  @override
  String max_scan(Object num) {
    return '最大扫描数量: $num';
  }

  @override
  String get close_left => '关闭左侧标签';

  @override
  String get close_right => '关闭右侧标签';

  @override
  String get close_other => '关闭其他标签';

  @override
  String get slow_log => '慢查询';

  @override
  String get load_current_folder => '只加载该文件夹';

  @override
  String get custom_name => '自定义名称';

  @override
  String get theme_select => '主题模式';

  @override
  String get theme_system => '跟随系统';

  @override
  String get theme_light => '亮色模式';

  @override
  String get theme_dark => '暗色模式';

  @override
  String get never_expires => '永不过期';

  @override
  String get expired => '已过期';

  @override
  String get days => '天';

  @override
  String get hours => '小时';

  @override
  String get minutes => '分钟';

  @override
  String get seconds => '秒';

  @override
  String get string_value => '字符串值';

  @override
  String get hash_fields => '哈希字段';

  @override
  String get list_items => '列表项';

  @override
  String get set_members => '集合成员';

  @override
  String get sorted_set_members => '有序集合成员';

  @override
  String get member => '成员';

  @override
  String get score => '分数';

  @override
  String get add_field => '添加字段';

  @override
  String get add_item => '添加项';

  @override
  String get add_member => '添加成员';

  @override
  String get loading => '加载中...';

  @override
  String get no_keys_found => '未找到键';

  @override
  String get not_connected => '未连接';

  @override
  String get connect_to_redis => '连接到Redis';

  @override
  String get no_memory_analysis => '无内存分析';

  @override
  String get start_analysis => '开始分析';

  @override
  String get keyspace => '键空间';

  @override
  String get uptime => '运行时间';

  @override
  String get role => '角色';

  @override
  String get mode => '模式';

  @override
  String get mem_fragmentation_ratio => '内存碎片率';

  @override
  String get keyspace_hits => '键空间命中';

  @override
  String get keyspace_misses => '键空间未命中';

  @override
  String get blocked_clients => '阻塞的客户端';

  @override
  String get database => '数据库';

  @override
  String get string => '字符串';

  @override
  String get hash => '哈希';

  @override
  String get list => '列表';

  @override
  String get set => '集合';

  @override
  String get zset => '有序集合';

  @override
  String get allTypes => '所有类型';

  @override
  String get selectKeyToViewValue => '选择键查看值';

  @override
  String get noSlowQueries => '无慢查询';

  @override
  String get redisManager => 'Redis管理器';

  @override
  String get execute => '执行';

  @override
  String get clear => '清除';

  @override
  String get command => '命令';

  @override
  String get result => '结果';

  @override
  String get error => '错误';

  @override
  String get apply => '应用';

  @override
  String get showExpired => '显示已过期';

  @override
  String get useSshTunnel => '使用SSH隧道';

  @override
  String get sshHost => 'SSH主机';

  @override
  String get sshPort => 'SSH端口';

  @override
  String get sshUsername => 'SSH用户名';

  @override
  String get sshPassword => 'SSH密码';

  @override
  String get sshPrivateKey => 'SSH私钥';

  @override
  String get sshPassphrase => 'SSH密码短语';

  @override
  String get useSsl => '使用SSL';

  @override
  String get sslCaCert => 'SSL CA证书';

  @override
  String get sslClientCert => 'SSL客户端证书';

  @override
  String get sslClientKey => 'SSL客户端密钥';

  @override
  String get sslServerName => 'SSL服务器名称';

  @override
  String get sslVerifyServer => '验证服务器证书';

  @override
  String get ttl => 'TTL';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get new_connection => '新增連線';

  @override
  String get refresh_connection => '重新整理';

  @override
  String get edit_connection => '編輯連線';

  @override
  String get duplicate_connection => '複製連接';

  @override
  String get del_connection => '刪除連線';

  @override
  String get close_connection => '關閉連線';

  @override
  String get add_new_line => '新增行';

  @override
  String get dump_to_clipboard => '複製為命令';

  @override
  String get redis_version => 'Redis 版本';

  @override
  String get process_id => '處理程序 ID';

  @override
  String get used_memory => '已使用記憶體';

  @override
  String get used_memory_peak => '記憶體佔用峰值';

  @override
  String get used_memory_lua => 'Lua 佔用記憶體';

  @override
  String get connected_clients => '用戶端連線數';

  @override
  String get total_connections_received => '歷史連線數';

  @override
  String get total_commands_processed => '歷史命令數';

  @override
  String get key_statistics => '鍵值統計';

  @override
  String get all_redis_info => 'Redis 資訊總覽';

  @override
  String get server => '伺服器';

  @override
  String get memory => '記憶體';

  @override
  String get stats => '狀態';

  @override
  String get settings => '基本設定';

  @override
  String get ui_settings => '外觀';

  @override
  String get feature_settings => '功能';

  @override
  String get common_settings => '通用';

  @override
  String get confirm_to_delete_row_data => '確認刪除該行資料？';

  @override
  String get delete_success => '刪除成功';

  @override
  String get delete_failed => '刪除失敗';

  @override
  String get modify_success => '修改成功';

  @override
  String get modify_failed => '修改失敗';

  @override
  String get add_success => '新增成功';

  @override
  String get add_failed => '新增失敗';

  @override
  String get value_exists => '值已存在';

  @override
  String get value_not_exists => '該值不存在';

  @override
  String get refresh_success => '重新整理成功';

  @override
  String get click_enter_to_rename => '點擊或者按 Enter 鍵來重新命名';

  @override
  String get click_enter_to_ttl => '點擊或者按 Enter 鍵來修改過期時間';

  @override
  String confirm_to_delete_key(Object key) {
    return '確認刪除 $key ？';
  }

  @override
  String confirm_to_rename_key(Object newKey, Object oldKey) {
    return '確認重命名 $oldKey -> $newKey ？';
  }

  @override
  String get edit_line => '修改行';

  @override
  String get auto_refresh => '自動重新整理';

  @override
  String auto_refresh_tip(Object interval) {
    return '自動重新整理開關，每 $interval 秒重新整理一次';
  }

  @override
  String get key_not_exists => '鍵不存在';

  @override
  String get collapse_all => '全部摺疊';

  @override
  String get expand_all => '全部展開';

  @override
  String get json_format_failed => 'JSON 格式化失敗';

  @override
  String get msgpack_format_failed => 'Msgpack 格式化失敗';

  @override
  String get php_unserialize_format_failed => 'PHP Unserialize 格式化失敗';

  @override
  String get clean_up => '清空';

  @override
  String get redis_console => 'Redis 控制台';

  @override
  String get confirm_to_delete_connection => '確認刪除連線？';

  @override
  String get connection_exists => '連線設定已存在';

  @override
  String get close_to_edit_connection => '編輯前必須關閉連線，確定要繼續嗎';

  @override
  String get close_to_connection => '確認關閉連線？';

  @override
  String get ttl_delete => '設定 TTL<=0 將刪除該鍵，是否確認？';

  @override
  String get max_page_reached => '已到達最大頁碼';

  @override
  String get add_new_key => '新增鍵';

  @override
  String get enter_new_key => '請先輸入新的鍵名';

  @override
  String get key_type => '類型';

  @override
  String get save => '儲存';

  @override
  String get enter_to_search => 'Enter 鍵進行搜尋';

  @override
  String get export_success => '匯出成功';

  @override
  String get select_import_file => '選擇設定檔';

  @override
  String get import_success => '匯入成功';

  @override
  String get put_file_here => '將檔案拖到此處，或點擊選擇';

  @override
  String get config_connections => '連線設定';

  @override
  String get import => '匯入';

  @override
  String get export => '匯出';

  @override
  String get open => '打開';

  @override
  String get close => '關閉';

  @override
  String get open_new_tab => '以新視窗打開';

  @override
  String get exact_search => '精確搜尋';

  @override
  String get enter_to_exec => '輸入 Redis 指令後，按 Enter 鍵執行，上下鍵切換指令歷史紀錄';

  @override
  String get pre_version => '目前版本';

  @override
  String get manual_update => '手動下載';

  @override
  String get retry_too_many_times => '嘗試重連次數過多，請檢查伺服器狀態';

  @override
  String get key_to_search => '輸入關鍵字搜尋';

  @override
  String get search_connection => '搜尋連接';

  @override
  String get begin_update => '更新';

  @override
  String get ignore_this_version => '忽略此版本';

  @override
  String get check_update => '檢查更新';

  @override
  String get update_checking => '檢查更新中, 請稍後...';

  @override
  String get update_available => '發現新版本';

  @override
  String get update_not_available => '目前為最新版本';

  @override
  String get update_error => '更新失敗';

  @override
  String get update_downloading => '下載中...';

  @override
  String get update_download_progress => '下載進度';

  @override
  String get update_downloaded => '\'更新下載完成，重啟用戶端生效.';

  @override
  String get tips =>
      'If you are using Windows, after closing the app, waiting the desktop icon to refresh to a normal state(about 10 seconds), and then you can reopen it';

  @override
  String get mac_not_support_auto_update =>
      '\'Mac 暫時不支援自動更新，請手動<a href=\"https://github.com/qishibo/AnotherRedisDesktopManager/releases\">下載</a>後重新安裝，';

  @override
  String get br_hr_br_love =>
      '❤️if it\'s useful to you, you can sponsor through AppStore, and AppStore will automatically update it for you.';

  @override
  String get font_family => '字體選擇';

  @override
  String get font_faq_title => '字體設定說明';

  @override
  String get font_faq =>
      '\'1. 可以設定多個字體<br>2. 字體選擇是有分先後順序的，建議首先選擇英文字體，然後再選擇中文字體<br>';

  @override
  String get private_key_faq =>
      '\'目前支持RSA格式私鑰，即以<pre>-----BEGIN RSA PRIVATE KEY-----</pre>開頭，';

  @override
  String get dark_mode => '深色模式';

  @override
  String get load_more_keys => '載入更多';

  @override
  String get key_name => '鍵名';

  @override
  String get project_home => '專案主頁';

  @override
  String get cluster_faq => '選擇叢集中任一節點設定填入即可，會自動識別其它節點';

  @override
  String get redis_status => 'Redis訊息';

  @override
  String confirm_flush_db(Object db) {
    return '確認刪除db$db中的所有鍵值嗎？';
  }

  @override
  String get flushdb => '刪除所有鍵';

  @override
  String flushdb_prompt(Object txt) {
    return '輸入 \"$txt\"';
  }

  @override
  String get info_disabled => 'Info命令執行異常（可能已被禁用），無法顯示Redis訊息';

  @override
  String get page_zoom => '頁面縮放';

  @override
  String get scan_disabled => 'Scan命令執行異常（可能已被禁用），無法顯示key列表';

  @override
  String get key_type_not_support => '該類型暫不支持視覺化展示，請使用Console';

  @override
  String get delete_folder => '掃描並刪除整個資料夾';

  @override
  String get multiple_select => '多項選擇';

  @override
  String get copy => '複製';

  @override
  String get copy_success => '複製成功';

  @override
  String get keys_to_be_deleted => '即將刪除的鍵';

  @override
  String get delete_all => '全部删除';

  @override
  String get clear_cache => '清除緩存';

  @override
  String get mark_color => '標記顏色';

  @override
  String get key_no_permission => '文件讀取權限已過期，請手動重新選擇密鑰文件';

  @override
  String get toggle_check_all => '全選 | 取消全選';

  @override
  String get select_lang => '選擇語言';

  @override
  String get clear_cache_tip => '如果客戶端出現問題，此操作將刪除所有連接和配置以恢復客戶端';

  @override
  String get detail => '詳情';

  @override
  String get separator_tip => '樹視圖的分隔符，設置為空可禁用樹並將鍵顯示為列表';

  @override
  String get confirm_modify_unvisible_content =>
      '內容包含不可見的字符，您可以在Hex視圖中進行安全編輯。如果繼續在Text視圖中進行編輯可能會導致編碼錯誤，確定要繼續嗎？';

  @override
  String get keys_per_loading => '加載數量';

  @override
  String get keys_per_loading_tip => '每次加載的key數量, 設置太大的話可能會影響使用性能';

  @override
  String get host => '地址';

  @override
  String get port => '端口';

  @override
  String get username => '用戶名';

  @override
  String get password => '密碼';

  @override
  String get connection_name => '連接名稱';

  @override
  String get separator => '分隔符';

  @override
  String get timeout => '超時';

  @override
  String get private_key => '私鑰';

  @override
  String get public_key => '公鑰';

  @override
  String get authority => '授權';

  @override
  String get redis_node_password => 'Redis節點密碼';

  @override
  String get master_group_name => 'Master組名';

  @override
  String get command_log => '日誌';

  @override
  String get sentinel_faq =>
      '您可以選擇多個哨兵之一。 地址、端口、密碼請填寫哨兵配置。 Redis節點密碼是sentinel監控的Master節點的密碼。';

  @override
  String get hotkey => '熱鍵';

  @override
  String get persist => '刪除過期時間';

  @override
  String get custom_formatter => '自定義格式化';

  @override
  String get edit => '編輯';

  @override
  String get new_item => 'New';

  @override
  String get custom => '自定義';

  @override
  String get hide_window => '隱藏窗口';

  @override
  String get minimize_window => '最小化窗口';

  @override
  String get maximize_window => '最大化窗口';

  @override
  String get load_all_keys => '載入所有';

  @override
  String get show_load_all_keys => '啟用按鈕以加載所有鍵';

  @override
  String get load_all_keys_tip => '一次載入所有密鑰。如果密鑰數量過多，客戶端可能會卡住，請正確使用';

  @override
  String tree_node_overflow(Object num) {
    return '鍵或資料夾太多，僅保留$num個以顯示。 如果您的鍵不在此處，建議使用模糊搜索，或設置分隔符以將密鑰分散到文件夾中';
  }

  @override
  String get connection_readonly => '只讀模式，禁止添加、編輯和刪除';

  @override
  String get memory_analysis => '內存分析';

  @override
  String get begin => '開始';

  @override
  String get pause => '暫停';

  @override
  String get restart => '重新開始';

  @override
  String max_display(Object num) {
    return '最大顯示數量：$num';
  }

  @override
  String max_scan(Object num) {
    return '最大掃描數量：$num';
  }

  @override
  String get close_left => '關閉左側標籤';

  @override
  String get close_right => '關閉右側標籤';

  @override
  String get close_other => '關閉其他標籤';

  @override
  String get slow_log => '慢查詢';

  @override
  String get load_current_folder => '僅載入目前資料夾';

  @override
  String get custom_name => '自訂名稱';

  @override
  String get theme_select => '主題模式';

  @override
  String get theme_system => '跟隨系統';

  @override
  String get theme_light => '亮色模式';

  @override
  String get theme_dark => '暗色模式';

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
}
