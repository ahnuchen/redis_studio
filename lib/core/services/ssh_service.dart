import 'dart:async';
import 'dart:io';
import 'package:dartssh2/dartssh2.dart';
import '../../models/connection_config.dart';

class SshService {
  SSHClient? _client;
  int _localPort = 0;

  Future<int> establishTunnel(ConnectionConfig config) async {
    if (!config.useSshTunnel) {
      throw Exception('SSH tunnel not enabled');
    }

    try {
      final socket = await SSHSocket.connect(config.sshHost!, config.sshPort ?? 22);
      
      _client = SSHClient(
        socket,
        username: config.sshUsername!,
        onPasswordRequest: () => config.sshPassword ?? '',
        identities: config.sshPrivateKey != null 
            ? SSHKeyPair.fromPem(config.sshPrivateKey!, config.sshPassphrase ?? '')
            : null,
      );

      await _client!.authenticated;

      // Find an available local port
      _localPort = await _findAvailablePort();
      
      // Create SSH tunnel
      final forwarder = await _client!.forwardLocal(config.host, config.port, localPort: _localPort);
      
      return _localPort;
    } catch (e) {
      throw Exception('Failed to establish SSH tunnel: $e');
    }
  }

  Future<int> _findAvailablePort() async {
    try {
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final port = server.port;
      await server.close();
      return port;
    } catch (e) {
      return 6379; // Fallback port
    }
  }

  Future<void> closeTunnel() async {
    if (_client != null) {
      _client!.close();
      _client = null;
      _localPort = 0;
    }
  }

  bool get isConnected => _client != null;
  int get localPort => _localPort;

  Future<bool> testConnection(ConnectionConfig config) async {
    try {
      await establishTunnel(config);
      await closeTunnel();
      return true;
    } catch (e) {
      return false;
    }
  }
}