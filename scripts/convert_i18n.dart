import 'dart:io';
import 'dart:convert';

void main() async {
  print('开始转换多语言文件...');

  // 定义语言映射
  final languageMap = {
    'en': 'en',
    'cn': 'zh-CN',
    'tw': 'zh-TW',
    'tr': 'tr',
    'ru': 'ru',
    'pt': 'pt',
    'de': 'de',
    'fr': 'fr',
    'ua': 'uk',
    'it': 'it',
    'es': 'es',
    'ko': 'ko',
    'vi': 'vi',
  };

  // 读取源文件目录
  final sourceDir = Directory('AnotherRedisDesktopManager/src/i18n/langs');
  final targetDir = Directory('redis_studio/lib/l10n');

  // 创建目标目录
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  // 转换每个语言文件
  for (final entry in languageMap.entries) {
    final sourceFile = File('${sourceDir.path}/${entry.key}.js');
    final targetFile = File('${targetDir.path}/app_${entry.value}.arb');

    if (await sourceFile.exists()) {
      print('转换 ${entry.key} -> ${entry.value}');
      await convertLanguageFile(sourceFile, targetFile, entry.value);
    } else {
      print('警告: 源文件不存在 ${sourceFile.path}');
    }
  }

  // 创建主ARB文件
  await createMainArbFile(targetDir);

  print('转换完成！');
}

Future<void> convertLanguageFile(
  File sourceFile,
  File targetFile,
  String locale,
) async {
  final content = await sourceFile.readAsString();

  // 解析JS对象
  final messages = parseJsObject(content);

  // 转换为ARB格式
  final arbContent = convertToArb(messages, locale);

  // 写入文件
  await targetFile.writeAsString(arbContent);
}

Map<String, dynamic> parseJsObject(String content) {
  // 简单的JS对象解析
  final lines = content.split('\n');
  final messages = <String, dynamic>{};

  for (final line in lines) {
    final trimmedLine = line.trim();
    if (trimmedLine.startsWith("'") || trimmedLine.startsWith('"')) {
      final colonIndex = trimmedLine.indexOf(':');
      if (colonIndex > 0) {
        final key = trimmedLine.substring(1, colonIndex - 1);
        final valueStart = trimmedLine.indexOf("'", colonIndex + 1);
        final valueEnd = trimmedLine.lastIndexOf("'");
        if (valueStart > 0 && valueEnd > valueStart) {
          final value = trimmedLine.substring(valueStart + 1, valueEnd);
          messages[key] = value;
        }
      }
    }
  }

  return messages;
}

String convertToArb(Map<String, dynamic> messages, String locale) {
  final buffer = StringBuffer();

  // 添加头部注释
  buffer.writeln('{');
  buffer.writeln('  "@@locale": "$locale",');
  buffer.writeln('  "@@last_modified": "${DateTime.now().toIso8601String()}",');
  buffer.writeln('');

  // 转换消息
  final entries = messages.entries.toList();
  for (int i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final key = entry.key;
    final value = entry.value.toString();

    // 处理占位符
    final processedValue = processPlaceholders(value);

    buffer.writeln('  "$key": "$processedValue"');

    if (i < entries.length - 1) {
      buffer.writeln(',');
    }
  }

  buffer.writeln('}');
  return buffer.toString();
}

String processPlaceholders(String value) {
  // 处理 {key} 格式的占位符
  return value.replaceAllMapped(
    RegExp(r'\{(\w+)\}'),
    (match) => '{${match.group(1)}}',
  );
}

Future<void> createMainArbFile(Directory targetDir) async {
  final mainArbFile = File('${targetDir.path}/app_en.arb');

  final mainContent =
      '''{
  "@@locale": "en",
  "@@last_modified": "${DateTime.now().toIso8601String()}",
  
  "appTitle": "Redis Studio",
  "newConnection": "New Connection",
  "editConnection": "Edit Connection",
  "deleteConnection": "Delete Connection",
  "closeConnection": "Close Connection",
  "refreshConnection": "Refresh",
  "disconnect": "Disconnect",
  "connect": "Connect",
  "testConnection": "Test Connection",
  "connectionName": "Connection Name",
  "host": "Host",
  "port": "Port",
  "password": "Password (Optional)",
  "database": "Database",
  "connectionSuccess": "Connection Successful",
  "connectionFailed": "Connection Failed",
  "connectionError": "Connection Error",
  "redisNotConnected": "Redis not connected",
  "redisDisconnected": "Redis connection disconnected",
  "pleaseConnectFirst": "Please connect to Redis server first",
  "keys": "Keys",
  "refresh": "Refresh",
  "loading": "Loading...",
  "noKeys": "No keys found",
  "deleteKey": "Delete Key",
  "confirmDelete": "Confirm Delete",
  "confirmDeleteKey": "Are you sure you want to delete key "{key}"?",
  "deleteSuccess": "Delete successful",
  "deleteFailed": "Delete failed",
  "commandLine": "Command Line",
  "monitor": "Monitor",
  "settings": "Settings",
  "help": "Help",
  "cancel": "Cancel",
  "save": "Save",
  "close": "Close",
  "light": "Light",
  "dark": "Dark",
  "system": "System",
  "theme": "Theme",
  "scale": "Scale",
  "language": "Language",
  "about": "About",
  "version": "Version",
  "connected": "Connected",
  "disconnected": "Disconnected",
  "connecting": "Connecting...",
  "testing": "Testing...",
  "testSuccess": "Test successful",
  "testFailed": "Test failed",
  "invalidPort": "Invalid port number (1-65535)",
  "invalidDatabase": "Invalid database number (>= 0)",
  "connectionNameRequired": "Connection name is required",
  "hostRequired": "Host is required",
  "portRequired": "Port is required",
  "databaseRequired": "Database number is required"
}''';

  await mainArbFile.writeAsString(mainContent);
}
