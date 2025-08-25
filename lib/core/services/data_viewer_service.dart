import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:archive/archive_io.dart';
// import 'package:protobuf/protobuf.dart'; // 注释掉，因为需要动态schema
import 'package:message_pack_dart/message_pack_dart.dart';

class DataViewerService {
  /// 二进制/十六进制查看器
  Map<String, dynamic> analyzeBinaryData(String data) {
    try {
      final bytes = utf8.encode(data);
      final hexString = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
      final binaryString = bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join(' ');
      
      return {
        'original': data,
        'bytes': bytes,
        'hex': hexString,
        'binary': binaryString,
        'length': bytes.length,
        'asciiPrintable': bytes.map((b) => b >= 32 && b <= 126 ? String.fromCharCode(b) : '.').join(),
      };
    } catch (e) {
      return {'error': '二进制分析失败: $e'};
    }
  }

  /// 压缩数据查看器
  Map<String, dynamic> decompressData(String data) {
    try {
      final bytes = base64.decode(data);
      
      Map<String, dynamic> results = {};
      
      // 尝试Gzip解压
      try {
        final gzipBytes = GZipDecoder().decodeBytes(bytes);
        results['gzip'] = utf8.decode(gzipBytes);
        results['gzip_success'] = true;
      } catch (e) {
        results['gzip_success'] = false;
        results['gzip_error'] = e.toString();
      }
      
      // 尝试Brotli解压
      try {
        final brotliBytes = BZip2Decoder().decodeBytes(bytes);
        results['brotli'] = utf8.decode(brotliBytes);
        results['brotli_success'] = true;
      } catch (e) {
        results['brotli_success'] = false;
        results['brotli_error'] = e.toString();
      }
      
      // 尝试Deflate解压
      try {
        final deflateBytes = Inflate(bytes).getBytes();
        results['deflate'] = utf8.decode(deflateBytes);
        results['deflate_success'] = true;
      } catch (e) {
        results['deflate_success'] = false;
        results['deflate_error'] = e.toString();
      }
      
      return results;
    } catch (e) {
      return {'error': '压缩数据解码失败: $e'};
    }
  }

  /// 序列化数据查看器
  Map<String, dynamic> deserializeData(String data, String format) {
    try {
      switch (format.toLowerCase()) {
        case 'json':
          return _analyzeJson(data);
        case 'java':
          return _analyzeJavaSerialized(data);
        case 'php':
          return _analyzePhpSerialized(data);
        case 'python':
          return _analyzePythonPickle(data);
        default:
          return {'error': '不支持的序列化格式: $format'};
      }
    } catch (e) {
      return {'error': '序列化数据解析失败: $e'};
    }
  }

  /// Protocol Buffers查看器
  Map<String, dynamic> analyzeProtobuf(String data, String protoSchema) {
    try {
      final bytes = base64.decode(data);
      
      // 这里需要ProtoBuf schema来解析
      // 由于Schema是动态的，这里提供基础分析
      return {
        'original': data,
        'bytes': bytes,
        'length': bytes.length,
        'hex': bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' '),
        'warning': '需要ProtoBuf schema文件来完整解析',
      };
    } catch (e) {
      return {'error': 'Protocol Buffers解析失败: $e'};
    }
  }

  /// MessagePack查看器
  Map<String, dynamic> analyzeMessagePack(String data) {
    try {
      final bytes = base64.decode(data);
      final unpacked = deserialize(bytes);
      
      return {
        'original': data,
        'unpacked': unpacked,
        'type': unpacked.runtimeType.toString(),
        'json': jsonEncode(unpacked),
      };
    } catch (e) {
      return {'error': 'MessagePack解析失败: $e'};
    }
  }

  /// 十六进制字符串转字节
  List<int> hexToBytes(String hexString) {
    final hex = hexString.replaceAll(' ', '');
    final bytes = <int>[];
    for (int i = 0; i < hex.length; i += 2) {
      final byte = hex.substring(i, i + 2);
      bytes.add(int.parse(byte, radix: 16));
    }
    return bytes;
  }

  /// 字节转十六进制字符串
  String bytesToHex(List<int> bytes) {
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
  }

  /// 字节转ASCII字符串
  String bytesToAscii(List<int> bytes) {
    return bytes.map((b) => b >= 32 && b <= 126 ? String.fromCharCode(b) : '.').join();
  }

  /// JSON分析
  Map<String, dynamic> _analyzeJson(String data) {
    try {
      final decoded = jsonDecode(data);
      return {
        'decoded': decoded,
        'pretty': const JsonEncoder.withIndent('  ').convert(decoded),
        'type': decoded.runtimeType.toString(),
        'length': data.length,
      };
    } catch (e) {
      return {'error': '无效的JSON格式: $e'};
    }
  }

  /// Java序列化数据解析
  Map<String, dynamic> _analyzeJavaSerialized(String data) {
    try {
      final bytes = base64.decode(data);
      
      // 检查Java序列化魔术数
      if (bytes.length >= 4 && bytes[0] == 0xAC && bytes[1] == 0xED) {
        return {
          'format': 'Java序列化',
          'magic': '0xACED',
          'version': bytes[2] << 8 | bytes[3],
          'length': bytes.length,
          'note': '需要Java反序列化器完整解析',
        };
      } else {
        return {'error': '不是有效的Java序列化数据'};
      }
    } catch (e) {
      return {'error': 'Java序列化数据解析失败: $e'};
    }
  }

  /// PHP序列化数据解析
  Map<String, dynamic> _analyzePhpSerialized(String data) {
    try {
      if (data.startsWith('a:') || data.startsWith('s:') || data.startsWith('O:')) {
        return {
          'format': 'PHP序列化',
          'type': data[0],
          'length': data.length,
          'note': '需要PHP反序列化器完整解析',
        };
      } else {
        return {'error': '不是有效的PHP序列化数据'};
      }
    } catch (e) {
      return {'error': 'PHP序列化数据解析失败: $e'};
    }
  }

  /// Python pickle数据解析
  Map<String, dynamic> _analyzePythonPickle(String data) {
    try {
      final bytes = base64.decode(data);
      
      // 检查Python pickle魔术数
      if (bytes.isNotEmpty) {
        final opCode = bytes[0];
        String protocol = '未知';
        
        switch (opCode) {
          case 0x80:
            protocol = 'Protocol 2+';
            break;
          case 0x28:
            protocol = 'Protocol 0/1';
            break;
          default:
            protocol = '自定义协议';
        }
        
        return {
          'format': 'Python Pickle',
          'protocol': protocol,
          'length': bytes.length,
          'note': '需要Python pickle反序列化器完整解析',
        };
      } else {
        return {'error': '不是有效的Python pickle数据'};
      }
    } catch (e) {
      return {'error': 'Python pickle数据解析失败: $e'};
    }
  }

  /// 压缩数据
  Map<String, dynamic> compressData(String data, String format) {
    try {
      final bytes = utf8.encode(data);
      
      switch (format.toLowerCase()) {
        case 'gzip':
          final compressed = GZipEncoder().encode(bytes);
          return {
            'original': data,
            'compressed': base64.encode(compressed!),
            'original_size': bytes.length,
            'compressed_size': compressed.length,
            'compression_ratio': (bytes.length / compressed.length).toStringAsFixed(2),
          };
        case 'brotli':
          final compressed = BZip2Encoder().encode(bytes);
          return {
            'original': data,
            'compressed': base64.encode(compressed!),
            'original_size': bytes.length,
            'compressed_size': compressed.length,
            'compression_ratio': (bytes.length / compressed.length).toStringAsFixed(2),
          };
        default:
          return {'error': '不支持的压缩格式: $format'};
      }
    } catch (e) {
      return {'error': '压缩失败: $e'};
    }
  }

  /// 检测数据类型
  String detectDataType(String data) {
    try {
      // 检查JSON
      jsonDecode(data);
      return 'JSON';
    } catch (_) {}
    
    try {
      // 检查Base64
      base64.decode(data);
      return 'Base64';
    } catch (_) {}
    
    try {
      // 检查十六进制
      int.parse(data.replaceAll(' ', ''), radix: 16);
      return 'Hex';
    } catch (_) {}
    
    // 检查压缩格式
    try {
      final bytes = base64.decode(data);
      if (bytes.length >= 2 && bytes[0] == 0x1F && bytes[1] == 0x8B) {
        return 'Gzip';
      }
    } catch (_) {}
    
    return 'Text';
  }
}