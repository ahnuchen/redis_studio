import 'dart:convert';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DataViewerSimple extends ConsumerStatefulWidget {
  final String data;
  final String? keyName;

  const DataViewerSimple({
    super.key,
    required this.data,
    this.keyName,
  });

  @override
  ConsumerState<DataViewerSimple> createState() => _DataViewerSimpleState();
}

class _DataViewerSimpleState extends ConsumerState<DataViewerSimple> {
  String _selectedTab = 'binary';

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: Text('数据查看器${widget.keyName != null ? ' - ${widget.keyName}' : ''}'),
      ),
      content: Column(
        children: [
          TabView(
            currentIndex: _selectedTab == 'binary' ? 0 : 
                         _selectedTab == 'compression' ? 1 : 
                         _selectedTab == 'serialization' ? 2 : 3,
            onChanged: (index) {
              setState(() {
                _selectedTab = index == 0 ? 'binary' : 
                             index == 1 ? 'compression' : 
                             index == 2 ? 'serialization' : 'msgpack';
              });
            },
            tabs: [
              Tab(
                text: const Text('二进制/十六进制'),
                body: _buildBinaryView(),
              ),
              Tab(
                text: const Text('压缩数据'),
                body: _buildCompressionView(),
              ),
              Tab(
                text: const Text('序列化'),
                body: _buildSerializationView(),
              ),
              Tab(
                text: const Text('MessagePack'),
                body: _buildMessagePackView(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBinaryView() {
    try {
      final bytes = utf8.encode(widget.data);
      final hexString = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join(' ');
      final binaryString = bytes.map((b) => b.toRadixString(2).padLeft(8, '0')).join(' ');
      final ascii = bytes.map((b) => b >= 32 && b <= 126 ? String.fromCharCode(b) : '.').join();

      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('原始数据长度: ${bytes.length} 字节'),
            const SizedBox(height: 16),
            Text('十六进制视图:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[10],
                border: Border.all(color: Colors.grey[30]),
              ),
              child: SelectableText(hexString, style: const TextStyle(fontFamily: 'Courier New')),
            ),
            const SizedBox(height: 16),
            Text('二进制视图:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[10],
                border: Border.all(color: Colors.grey[30]),
              ),
              child: SelectableText(binaryString, style: const TextStyle(fontFamily: 'Courier New')),
            ),
            const SizedBox(height: 16),
            Text('ASCII视图:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[10],
                border: Border.all(color: Colors.grey[30]),
              ),
              child: SelectableText(ascii, style: const TextStyle(fontFamily: 'Courier New')),
            ),
          ],
        ),
      );
    } catch (e) {
      return Center(child: Text('二进制分析失败: $e'));
    }
  }

  Widget _buildCompressionView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('压缩格式检测:'),
          const SizedBox(height: 16),
          _buildCompressionCheck('Gzip', widget.data),
          const SizedBox(height: 16),
          _buildCompressionCheck('Brotli', widget.data),
          const SizedBox(height: 16),
          _buildCompressionCheck('Deflate', widget.data),
        ],
      ),
    );
  }

  Widget _buildCompressionCheck(String name, String data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$name 检测:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            const Text('压缩检测功能需要在实际环境中实现'),
          ],
        ),
      ),
    );
  }

  Widget _buildSerializationView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSerializationCheck('JSON', widget.data),
          const SizedBox(height: 16),
          _buildSerializationCheck('Base64', widget.data),
          const SizedBox(height: 16),
          _buildSerializationCheck('Hex', widget.data),
        ],
      ),
    );
  }

  Widget _buildSerializationCheck(String name, String data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$name 格式:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            if (name == 'JSON')
              _tryFormatJson(data)
            else if (name == 'Base64')
              _tryFormatBase64(data)
            else
              const Text('检测功能待实现'),
          ],
        ),
      ),
    );
  }

  Widget _tryFormatJson(String data) {
    try {
      final jsonObj = jsonDecode(data);
      final prettyJson = const JsonEncoder.withIndent('  ').convert(jsonObj);
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[10],
          border: Border.all(color: Colors.grey[30]),
        ),
        child: SelectableText(prettyJson, style: const TextStyle(fontFamily: 'Courier New')),
      );
    } catch (e) {
      return Text('无效的JSON格式: $e');
    }
  }

  Widget _tryFormatBase64(String data) {
    try {
      final decoded = utf8.decode(base64.decode(data));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('解码结果:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[10],
              border: Border.all(color: Colors.grey[30]),
            ),
            child: SelectableText(decoded, style: const TextStyle(fontFamily: 'Courier New')),
          ),
        ],
      );
    } catch (e) {
      return Text('Base64解码失败: $e');
    }
  }

  Widget _buildMessagePackView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('MessagePack 格式检测:'),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MessagePack 检测:', style: FluentTheme.of(context).typography.bodyStrong),
                  const SizedBox(height: 8),
                  const Text('MessagePack检测功能需要在实际环境中实现'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}