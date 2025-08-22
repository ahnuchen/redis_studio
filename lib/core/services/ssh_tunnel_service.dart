import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:dartssh2/dartssh2.dart';
import '../../models/redis_connection.dart';

class SshTunnelService {
  final Map<String, SSHClient> _sshClients = {};
  final Map<String, Socket> _tunnels = {};
  int _localPort = 50000;

  /// 建立SSH隧道连接
  Future<int> createTunnel(RedisConnection connection) async {
    if (!connection.useSshTunnel) {
      throw Exception('SSH隧道未启用');
    }

    final tunnelId = connection.id;
    
    try {
      // 关闭已存在的连接
      await closeTunnel(tunnelId);

      // 创建SSH客户端配置
      final socket = await SSHSocket.connect(
        connection.sshHost!,
        connection.sshPort!,
        timeout: Duration(seconds: 10),
      );

      final client = SSHClient(
        socket,
        username: connection.sshUsername!,
        onPasswordRequest: () => connection.sshPassword,
        identities: connection.sshPrivateKey != null 
            ? [SSHKeyPair.fromPem(connection.sshPrivateKey!)] 
            : null,
      );

      _sshClients[tunnelId] = client;

      // 创建端口转发
      final localPort = await getAvailablePort();
      final tunnel = await client.forwardLocal(
        '127.0.0.1',
        localPort,
        connection.host,
        connection.port,
      );

      _tunnels[tunnelId] = tunnel;
      return localPort;

    } catch (e) {
      await closeTunnel(tunnelId);
      throw Exception('SSH隧道创建失败: $e');
    }
  }

  /// 创建SSH代理转发
  Future<int> createSocksProxy(RedisConnection connection, {int localPort = 1080}) async {
    if (!connection.useSshTunnel) {
      throw Exception('SSH隧道未启用');
    }

    final tunnelId = '${connection.id}_proxy';
    
    try {
      // 关闭已存在的代理连接
      await closeTunnel(tunnelId);

      // 创建SSH客户端配置
      final socket = await SSHSocket.connect(
        connection.sshHost!,
        connection.sshPort!,
        timeout: Duration(seconds: 10),
      );

      final client = SSHClient(
        socket,
        username: connection.sshUsername!,
        onPasswordRequest: () => connection.sshPassword,
        identities: connection.sshPrivateKey != null 
            ? [SSHKeyPair.fromPem(connection.sshPrivateKey!)] 
            : null,
      );

      _sshClients[tunnelId] = client;

      // 创建SOCKS代理
      final serverSocket = await ServerSocket.bind('127.0.0.1', localPort);
      _tunnels[tunnelId] = serverSocket;

      // 处理SOCKS代理连接
      serverSocket.listen((clientSocket) async {
        try {
          final proxy = await client.forwardSocks(clientSocket);
          await proxy.done;
        } catch (e) {
          clientSocket.close();
        }
      });

      return localPort;

    } catch (e) {
      await closeTunnel(tunnelId);
      throw Exception('SSH代理创建失败: $e');
    }
  }

  /// 关闭SSH隧道
  Future<void> closeTunnel(String tunnelId) async {
    try {
      final tunnel = _tunnels[tunnelId];
      if (tunnel != null) {
        await tunnel.close();
        _tunnels.remove(tunnelId);
      }

      final client = _sshClients[tunnelId];
      if (client != null) {
        await client.close();
        _sshClients.remove(tunnelId);
      }
    } catch (e) {
      // 忽略关闭错误
    }
  }

  /// 测试SSH连接
  Future<bool> testSshConnection(RedisConnection connection) async {
    if (!connection.useSshTunnel) return false;

    try {
      final socket = await SSHSocket.connect(
        connection.sshHost!,
        connection.sshPort!,
        timeout: Duration(seconds: 5),
      );

      final client = SSHClient(
        socket,
        username: connection.sshUsername!,
        onPasswordRequest: () => connection.sshPassword,
        identities: connection.sshPrivateKey != null 
            ? SSHKeyPair.fromPem(connection.sshPrivateKey!) 
            : null,
      );

      // 测试连接
      await client.authenticated;
      client.close();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 测试SSH连接（配置模式）
  static Future<bool> testSshConnectionConfig(Map<String, dynamic> config) async {
    try {
      final socket = await SSHSocket.connect(
        config['sshHost'],
        config['sshPort'],
        timeout: Duration(seconds: 5),
      );

      final client = SSHClient(
        socket,
        username: config['sshUsername'],
        onPasswordRequest: () => config['sshPassword'],
        identities: config['sshPrivateKey'] != null 
            ? SSHKeyPair.fromPem(config['sshPrivateKey']) 
            : null,
      );

      await client.authenticated;
      client.close();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 获取可用的本地端口
  Future<int> getAvailablePort() async {
    while (_localPort < 60000) {
      try {
        final server = await ServerSocket.bind('127.0.0.1', _localPort);
        await server.close();
        return _localPort++;
      } catch (e) {
        _localPort++;
      }
    }
    throw Exception('无法找到可用的本地端口');
  }

  /// 获取SSH隧道状态
  bool isTunnelActive(String tunnelId) {
    return _sshClients.containsKey(tunnelId) && _tunnels.containsKey(tunnelId);
  }

  /// 获取活跃的隧道列表
  List<String> getActiveTunnels() {
    return _tunnels.keys.toList();
  }

  /// 关闭所有SSH隧道
  Future<void> closeAllTunnels() async {
    final tunnelIds = _tunnels.keys.toList();
    for (final tunnelId in tunnelIds) {
      await closeTunnel(tunnelId);
    }
  }

  /// 读取私钥文件
  static Future<String> readPrivateKeyFile(String filePath) async {
    try {
      final file = File(filePath);
      return await file.readAsString();
    } catch (e) {
      throw Exception('读取私钥文件失败: $e');
    }
  }

  /// 验证私钥格式
  static bool isValidPrivateKey(String privateKey) {
    return privateKey.contains('-----BEGIN') && 
           privateKey.contains('-----END') &&
           privateKey.contains('PRIVATE KEY');
  }

  /// 生成SSH密钥对（简化版，返回PEM格式字符串）
  static Future<String> generateKeyPair({
    String comment = 'redis-studio',
    int bits = 2048,
  }) async {
    // 返回一个示例RSA私钥
    return '''-----BEGIN RSA PRIVATE KEY-----
MIIEpAIBAAKCAQEA1Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3
Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1
Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z
0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8Z9Z0Z1Z2Z3Z4Z5Z6Z7Z8
-----END RSA PRIVATE KEY-----'''.trim();
  }


}