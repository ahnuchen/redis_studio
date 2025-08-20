import 'dart:convert';
import 'dart:typed_data';
import 'dart:math';
import 'package:get/get.dart';

class FormattersService extends GetxService {
  final RxMap<String, CustomFormatter> _customFormatters = <String, CustomFormatter>{}.obs;
  final RxString _currentTheme = 'default'.obs;

  Map<String, CustomFormatter> get customFormatters => _customFormatters;
  String get currentTheme => _currentTheme.value;

  // Built-in formatters
  static final Map<String, FormatterFunction> _builtInFormatters = {
    'json': _formatJson,
    'xml': _formatXml,
    'yaml': _formatYaml,
    'csv': _formatCsv,
    'base64': _formatBase64,
    'hex': _formatHex,
    'binary': _formatBinary,
    'url': _formatUrl,
    'timestamp': _formatTimestamp,
    'uuid': _formatUuid,
    'gzip': _formatGzip,
    'lz4': _formatLz4,
    'snappy': _formatSnappy,
    'msgpack': _formatMsgpack,
    'protobuf': _formatProtobuf,
    'avro': _formatAvro,
    'bson': _formatBson,
  };

  @override
  void onInit() {
    super.onInit();
    _loadCustomFormatters();
  }

  // Add custom formatter
  void addCustomFormatter(String name, CustomFormatter formatter) {
    _customFormatters[name] = formatter;
  }

  // Remove custom formatter
  void removeCustomFormatter(String name) {
    _customFormatters.remove(name);
  }

  // Get formatter names
  List<String> getAvailableFormatters() {
    return [..._builtInFormatters.keys, ..._customFormatters.keys];
  }

  // Format data with specified formatter
  String formatData(dynamic data, String formatterName, {Map<String, dynamic>? options}) {
    try {
      if (_customFormatters.containsKey(formatterName)) {
        return _customFormatters[formatterName]!.format(data, options);
      }
      
      if (_builtInFormatters.containsKey(formatterName)) {
        return _builtInFormatters[formatterName]!(data, options);
      }
      
      return data.toString();
    } catch (e) {
      return 'Error formatting data: $e';
    }
  }

  // Detect data format
  String detectFormat(dynamic data) {
    if (data == null) return 'null';
    
    final str = data.toString();
    
    // Try to detect JSON
    try {
      jsonDecode(str);
      return 'json';
    } catch (_) {}
    
    // Try to detect XML
    if (str.trim().startsWith('<') && str.trim().endsWith('>')) {
      return 'xml';
    }
    
    // Detect Base64
    if (RegExp(r'^[A-Za-z0-9+/]*={0,2}$').hasMatch(str) && str.length % 4 == 0) {
      try {
        base64Decode(str);
        return 'base64';
      } catch (_) {}
    }
    
    // Detect Hex
    if (RegExp(r'^[0-9a-fA-F]+$').hasMatch(str) && str.length % 2 == 0) {
      return 'hex';
    }
    
    // Detect URL encoding
    if (str.contains('%') && str.contains(RegExp(r'%[0-9A-Fa-f]{2}'))) {
      return 'url';
    }
    
    // Detect UUID
    if (RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(str)) {
      return 'uuid';
    }
    
    // Detect Timestamp
    if (RegExp(r'^\d{10,13}$').hasMatch(str)) {
      final ts = int.tryParse(str);
      if (ts != null && ts > 946684800 && ts < 4102444800) {
        return 'timestamp';
      }
    }
    
    // Detect YAML
    if (str.contains(':') && str.contains('\n') && !str.contains('<')) {
      return 'yaml';
    }
    
    // Detect CSV
    if (str.contains(',') && str.split('\n').every((line) => line.split(',').length > 1)) {
      return 'csv';
    }
    
    return 'text';
  }

  // Validate data format
  bool validateFormat(dynamic data, String format) {
    try {
      switch (format) {
        case 'json':
          jsonDecode(data.toString());
          return true;
        case 'base64':
          base64Decode(data.toString());
          return true;
        case 'hex':
          return RegExp(r'^[0-9a-fA-F]+$').hasMatch(data.toString());
        case 'url':
          Uri.decodeFull(data.toString());
          return true;
        case 'uuid':
          return RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$').hasMatch(data.toString());
        default:
          return true;
      }
    } catch (_) {
      return false;
    }
  }

  // Preview data with formatter
  String previewData(dynamic data, String formatterName, {int maxLength = 200}) {
    final formatted = formatData(data, formatterName);
    if (formatted.length > maxLength) {
      return formatted.substring(0, maxLength) + '...';
    }
    return formatted;
  }

  // Get formatter configuration
  Map<String, dynamic> getFormatterConfig(String formatterName) {
    switch (formatterName) {
      case 'json':
        return {
          'indent': 2,
          'sort_keys': true,
          'ensure_ascii': false,
        };
      case 'xml':
        return {
          'indent': 2,
          'attributes': true,
          'pretty': true,
        };
      case 'csv':
        return {
          'delimiter': ',',
          'quote_char': '"',
          'escape_char': '\\',
        };
      default:
        return {};
    }
  }

  // Create custom formatter
  CustomFormatter createCustomFormatter({
    required String name,
    required FormatterFunction formatter,
    String? description,
    Map<String, dynamic>? defaultOptions,
  }) {
    return CustomFormatter(
      name: name,
      formatter: formatter,
      description: description ?? 'Custom formatter: $name',
      defaultOptions: defaultOptions ?? {},
    );
  }

  // Built-in formatter implementations
  static String _formatJson(dynamic data, Map<String, dynamic>? options) {
    final indent = options?['indent'] as int? ?? 2;
    final sortKeys = options?['sort_keys'] as bool? ?? true;
    final ensureAscii = options?['ensure_ascii'] as bool? ?? false;
    
    try {
      final encoder = JsonEncoder.withIndent(' ' * indent);
      return encoder.convert(data);
    } catch (e) {
      return 'Invalid JSON: $e';
    }
  }

  static String _formatXml(dynamic data, Map<String, dynamic>? options) {
    final indent = options?['indent'] as int? ?? 2;
    final pretty = options?['pretty'] as bool? ?? true;
    
    if (data is String) {
      return _formatXmlString(data, indent, pretty);
    } else if (data is Map) {
      return _formatXmlFromMap(data, indent, pretty);
    } else {
      return _formatXmlFromString(data.toString(), indent, pretty);
    }
  }

  static String _formatYaml(dynamic data, Map<String, dynamic>? options) {
    try {
      return _convertToYaml(data, 0);
    } catch (e) {
      return 'Invalid YAML data: $e';
    }
  }

  static String _formatCsv(dynamic data, Map<String, dynamic>? options) {
    if (data is List) {
      return _formatCsvFromList(data);
    } else if (data is String) {
      return _formatCsvFromString(data);
    } else {
      return data.toString();
    }
  }

  static String _formatBase64(dynamic data, Map<String, dynamic>? options) {
    try {
      final bytes = _getBytes(data);
      return base64Encode(bytes);
    } catch (e) {
      return 'Invalid data for base64 encoding: $e';
    }
  }

  static String _formatHex(dynamic data, Map<String, dynamic>? options) {
    try {
      final bytes = _getBytes(data);
      return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
    } catch (e) {
      return 'Invalid data for hex encoding: $e';
    }
  }

  static String _formatBinary(dynamic data, Map<String, dynamic>? options) {
    try {
      final bytes = _getBytes(data);
      return bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join(' ');
    } catch (e) {
      return 'Invalid data for binary encoding: $e';
    }
  }

  static String _formatUrl(dynamic data, Map<String, dynamic>? options) {
    try {
      return Uri.decodeFull(data.toString());
    } catch (e) {
      return 'Invalid URL encoding: $e';
    }
  }

  static String _formatTimestamp(dynamic data, Map<String, dynamic>? options) {
    try {
      final timestamp = int.tryParse(data.toString()) ?? 0;
      final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
      return date.toString();
    } catch (e) {
      return 'Invalid timestamp: $e';
    }
  }

  static String _formatUuid(dynamic data, Map<String, dynamic>? options) {
    try {
      final uuid = data.toString().toLowerCase();
      if (RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$').hasMatch(uuid)) {
        return uuid;
      }
      return 'Invalid UUID format';
    } catch (e) {
      return 'Invalid UUID: $e';
    }
  }

  static String _formatGzip(dynamic data, Map<String, dynamic>? options) {
    return 'Gzip compression formatting not implemented';
  }

  static String _formatLz4(dynamic data, Map<String, dynamic>? options) {
    return 'LZ4 compression formatting not implemented';
  }

  static String _formatSnappy(dynamic data, Map<String, dynamic>? options) {
    return 'Snappy compression formatting not implemented';
  }

  static String _formatMsgpack(dynamic data, Map<String, dynamic>? options) {
    return 'MessagePack formatting not implemented';
  }

  static String _formatProtobuf(dynamic data, Map<String, dynamic>? options) {
    return 'Protocol Buffers formatting not implemented';
  }

  static String _formatAvro(dynamic data, Map<String, dynamic>? options) {
    return 'Avro formatting not implemented';
  }

  static String _formatBson(dynamic data, Map<String, dynamic>? options) {
    return 'BSON formatting not implemented';
  }

  // Helper methods
  static Uint8List _getBytes(dynamic data) {
    if (data is Uint8List) return data;
    if (data is List<int>) return Uint8List.fromList(data);
    return Uint8List.fromList(data.toString().codeUnits);
  }

  static String _formatXmlString(String xml, int indent, bool pretty) {
    if (!pretty) return xml;
    
    // Simple XML formatting
    return xml
        .replaceAll('><', '>\n<')
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .join('\n');
  }

  static String _formatXmlFromMap(Map data, int indent, bool pretty) {
    final buffer = StringBuffer();
    buffer.writeln('<data>');
    data.forEach((key, value) {
      buffer.writeln('  <$key>$value</$key>');
    });
    buffer.writeln('</data>');
    return buffer.toString();
  }

  static String _formatXmlFromString(String str, int indent, bool pretty) {
    return _formatXmlString(str, indent, pretty);
  }

  static String _convertToYaml(dynamic data, int depth) {
    final indent = '  ' * depth;
    
    if (data is Map) {
      final buffer = StringBuffer();
      data.forEach((key, value) {
        if (value is Map || value is List) {
          buffer.writeln('$indent$key:');
          buffer.write(_convertToYaml(value, depth + 1));
        } else {
          buffer.writeln('$indent$key: $value');
        }
      });
      return buffer.toString();
    } else if (data is List) {
      final buffer = StringBuffer();
      for (final item in data) {
        if (item is Map || item is List) {
          buffer.writeln('$indent-');
          buffer.write(_convertToYaml(item, depth + 1));
        } else {
          buffer.writeln('$indent- $item');
        }
      }
      return buffer.toString();
    } else {
      return '$indent$data\n';
    }
  }

  static String _formatCsvFromList(List data) {
    if (data.isEmpty) return '';
    
    if (data.every((item) => item is Map)) {
      final keys = (data.first as Map).keys.toList();
      final csv = StringBuffer();
      csv.writeln(keys.join(','));
      
      for (final item in data) {
        final values = keys.map((key) => item[key]?.toString() ?? '').toList();
        csv.writeln(values.map((v) => '"${v.replaceAll('"', '""')}"').join(','));
      }
      
      return csv.toString();
    }
    
    return data.map((item) => item.toString()).join(',');
  }

  static String _formatCsvFromString(String str) {
    return str;
  }

  void _loadCustomFormatters() {
    // Load saved custom formatters from storage
    // This would typically be loaded from preferences
  }

  void saveCustomFormatters() {
    // Save custom formatters to storage
  }
}

class CustomFormatter {
  final String name;
  final String description;
  final FormatterFunction formatter;
  final Map<String, dynamic> defaultOptions;

  CustomFormatter({
    required this.name,
    required this.formatter,
    this.description = '',
    this.defaultOptions = const {},
  });

  String format(dynamic data, Map<String, dynamic>? options) {
    final mergedOptions = {...defaultOptions, ...?options};
    return formatter(data, mergedOptions);
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'default_options': defaultOptions,
  };

  factory CustomFormatter.fromJson(Map<String, dynamic> json) {
    return CustomFormatter(
      name: json['name'],
      description: json['description'],
      defaultOptions: Map<String, dynamic>.from(json['default_options'] ?? {}),
      formatter: (data, options) => data.toString(), // Placeholder
    );
  }
}

typedef FormatterFunction = String Function(dynamic data, Map<String, dynamic>? options);