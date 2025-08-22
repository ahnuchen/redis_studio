import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/custom_formatter.dart';

class CustomFormatterService {
  static const String _formattersDir = 'custom_formatters';

  /// 获取所有自定义格式化器
  Future<List<CustomFormatter>> getFormatters() async {
    final directory = await _getFormattersDirectory();
    final files = directory.listSync().where((f) => f.path.endsWith('.json'));
    
    final formatters = <CustomFormatter>[];
    for (final file in files) {
      try {
        final content = await File(file.path).readAsString();
        final json = jsonDecode(content);
        formatters.add(CustomFormatter.fromJson(json));
      } catch (e) {
        // 忽略格式错误的文件
      }
    }
    
    return formatters;
  }

  /// 保存自定义格式化器
  Future<void> saveFormatter(CustomFormatter formatter) async {
    final directory = await _getFormattersDirectory();
    final file = File('${directory.path}/${formatter.id}.json');
    await file.writeAsString(jsonEncode(formatter.toJson()));
  }

  /// 删除自定义格式化器
  Future<void> deleteFormatter(String id) async {
    final directory = await _getFormattersDirectory();
    final file = File('${directory.path}/$id.json');
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// 应用自定义格式化器到数据
  Future<String> applyFormatter(CustomFormatter formatter, String input) async {
    switch (formatter.type) {
      case FormatterType.script:
        return _applyScriptFormatter(formatter, input);
      case FormatterType.external:
        return _applyExternalFormatter(formatter, input);
      case FormatterType.template:
        return _applyTemplateFormatter(formatter, input);
      default:
        return input;
    }
  }

  /// 应用脚本格式化器
  Future<String> _applyScriptFormatter(CustomFormatter formatter, String input) async {
    // 模拟脚本执行
    try {
      // 这里可以实现JavaScript/Python等脚本引擎
      return _simulateScriptExecution(formatter.script!, input, formatter.parameters);
    } catch (e) {
      return '格式化错误: $e';
    }
  }

  /// 应用外部程序格式化器
  Future<String> _applyExternalFormatter(CustomFormatter formatter, String input) async {
    try {
      final process = await Process.start(
        formatter.externalCommand!,
        formatter.parameters,
        workingDirectory: (await getApplicationDocumentsDirectory()).path,
      );

      process.stdin.write(input);
      await process.stdin.close();

      final output = await process.stdout.transform(utf8.decoder).join();
      final error = await process.stderr.transform(utf8.decoder).join();
      
      if (error.isNotEmpty) {
        throw Exception('外部程序错误: $error');
      }

      return output;
    } catch (e) {
      return '外部程序执行错误: $e';
    }
  }

  /// 应用模板格式化器
  String _applyTemplateFormatter(CustomFormatter formatter, String input) {
    try {
      String result = formatter.template!;
      
      // 替换模板变量
      result = result.replaceAll('{input}', input);
      result = result.replaceAll('{length}', input.length.toString());
      
      // 尝试JSON格式化
      if (formatter.parameters.contains('json')) {
        final jsonObj = jsonDecode(input);
        result = const JsonEncoder.withIndent('  ').convert(jsonObj);
      }
      
      // 尝试XML格式化
      if (formatter.parameters.contains('xml')) {
        result = _formatXml(input);
      }
      
      // 尝试Base64解码
      if (formatter.parameters.contains('base64')) {
        result = utf8.decode(base64.decode(input));
      }
      
      return result;
    } catch (e) {
      return '模板格式化错误: $e';
    }
  }

  /// 模拟脚本执行
  String _simulateScriptExecution(String script, String input, List<String> parameters) {
    // 简单的脚本模拟
    if (script.contains('reverse')) {
      return input.split('').reversed.join();
    }
    
    if (script.contains('upper')) {
      return input.toUpperCase();
    }
    
    if (script.contains('lower')) {
      return input.toLowerCase();
    }
    
    if (script.contains('json')) {
      try {
        final jsonObj = jsonDecode(input);
        return const JsonEncoder.withIndent('  ').convert(jsonObj);
      } catch (e) {
        return input;
      }
    }
    
    return input;
  }

  /// 简单的XML格式化
  String _formatXml(String xml) {
    // 简单的XML格式化
    return xml.replaceAll('><', '>\n<').replaceAll('><', '>\n<');
  }

  /// 获取格式化器目录
  Future<Directory> _getFormattersDirectory() async {
    final directory = await getApplicationDocumentsDirectory();
    final formattersDir = Directory('${directory.path}/$_formattersDir');
    
    if (!await formattersDir.exists()) {
      await formattersDir.create(recursive: true);
    }
    
    return formattersDir;
  }

  /// 获取内置格式化器
  List<CustomFormatter> getBuiltInFormatters() {
    return [
      CustomFormatter(
        id: 'json_pretty',
        name: 'JSON美化',
        type: FormatterType.template,
        description: '将JSON数据格式化显示',
        template: '{input}',
        parameters: ['json'],
        isBuiltIn: true,
      ),
      CustomFormatter(
        id: 'base64_decode',
        name: 'Base64解码',
        type: FormatterType.template,
        description: '解码Base64编码的数据',
        template: '{input}',
        parameters: ['base64'],
        isBuiltIn: true,
      ),
      CustomFormatter(
        id: 'reverse_text',
        name: '文本反转',
        type: FormatterType.script,
        description: '将文本内容反转',
        script: 'reverse',
        isBuiltIn: true,
      ),
      CustomFormatter(
        id: 'uppercase',
        name: '大写转换',
        type: FormatterType.script,
        description: '将文本转换为大写',
        script: 'upper',
        isBuiltIn: true,
      ),
      CustomFormatter(
        id: 'lowercase',
        name: '小写转换',
        type: FormatterType.script,
        description: '将文本转换为小写',
        script: 'lower',
        isBuiltIn: true,
      ),
    ];
  }
}