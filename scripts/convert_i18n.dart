import 'dart:io';

void main() async {
  // debugPrint('开始转换多语言文件...');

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
  final sourceDir = Directory('../AnotherRedisDesktopManager/src/i18n/langs');
  final targetDir = Directory('lib/l10n');

  // 创建目标目录
  if (!await targetDir.exists()) {
    await targetDir.create(recursive: true);
  }

  // 转换每个语言文件
  for (final entry in languageMap.entries) {
    final sourceFile = File('${sourceDir.path}/${entry.key}.js');
    final targetFile = File('${targetDir.path}/app_${entry.value}.arb');

    if (await sourceFile.exists()) {
      // debugPrint('转换 ${entry.key} -> ${entry.value}');
      await convertLanguageFile(sourceFile, targetFile, entry.value);
    } else {
      // debugPrint('警告: 源文件不存在 ${sourceFile.path}');
    }
  }

  

  // debugPrint('转换完成！');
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
  final messages = <String, dynamic>{};

  // 查找 message: { ... } 块
  final messageStart = content.indexOf('message: {');
  if (messageStart == -1) return messages;

  final lines = content.substring(messageStart).split('\n');
  bool inMessageBlock = false;
  int braceCount = 0;

  for (final line in lines) {
    final trimmedLine = line.trim();

    // 跳过注释和空行
    if (trimmedLine.startsWith('//') || trimmedLine.isEmpty) continue;

    // 开始 message 块
    if (trimmedLine.contains('message: {')) {
      inMessageBlock = true;
      braceCount = 1;
      continue;
    }

    if (!inMessageBlock) continue;

    // 计算大括号
    braceCount += trimmedLine.split('{').length - 1;
    braceCount -= trimmedLine.split('}').length - 1;

    // 结束 message 块
    if (braceCount <= 0) break;

    // 解析键值对
    if (trimmedLine.contains(':') && !trimmedLine.startsWith('}')) {
      final colonIndex = trimmedLine.indexOf(':');
      if (colonIndex > 0) {
        // 提取键名
        String key = trimmedLine.substring(0, colonIndex).trim();
        key = key.replaceAll(RegExp(r'''['"`]'''), '');

        // 提取值
        String value = trimmedLine.substring(colonIndex + 1).trim();
        if (value.endsWith(',')) {
          value = value.substring(0, value.length - 1);
        }

        // 移除引号
        if ((value.startsWith("'") && value.endsWith("'")) ||
            (value.startsWith('"') && value.endsWith('"'))) {
          value = value.substring(1, value.length - 1);
        }

        // 处理多行字符串
        if (value.endsWith('\\')) {
          // 处理多行字符串的情况
          value = value.substring(0, value.length - 1);
        }

        messages[key] = value;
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
  buffer.writeln();

  // 转换消息
  final entries = messages.entries.toList();
  for (int i = 0; i < entries.length; i++) {
    final entry = entries[i];
    final key = entry.key;
    final value = entry.value.toString();

    // 处理占位符和转义
    final processedValue = processPlaceholders(value);

    buffer.write('  "$key": "$processedValue"');

    if (i < entries.length - 1) {
      buffer.writeln(',');
    } else {
      buffer.writeln();
    }
  }

  buffer.writeln('}');
  return buffer.toString();
}

String processPlaceholders(String value) {
  // 处理转义字符
  String processed = value
      .replaceAll('\\', '\\\\') // 转义反斜杠
      .replaceAll('"', '\\"') // 转义双引号
      .replaceAll('\n', '\\n') // 转义换行符
      .replaceAll('\r', '\\r') // 转义回车符
      .replaceAll('\t', '\\t'); // 转义制表符

  // 处理 {key} 格式的占位符 - 保持原格式
  processed = processed.replaceAllMapped(
    RegExp(r'\{(\w+)\}'),
    (match) => '{${match.group(1)}}',
  );

  return processed;
}


