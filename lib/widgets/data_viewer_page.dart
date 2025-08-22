import 'dart:convert';
import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/services/data_viewer_service.dart';

class DataViewerPage extends ConsumerStatefulWidget {
  final String data;
  final String? keyName;

  const DataViewerPage({
    super.key,
    required this.data,
    this.keyName,
  });

  @override
  ConsumerState<DataViewerPage> createState() => _DataViewerPageState();
}

class _DataViewerPageState extends ConsumerState<DataViewerPage> {
  String _selectedTab = 'binary';
  Map<String, dynamic>? _analysisResult;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _analyzeData();
  }

  Future<void> _analyzeData() async {
    setState(() {
      _isLoading = true;
    });

    final dataViewerService = ref.read(dataViewerServiceProvider);
    
    try {
      final result = {
        'binary': dataViewerService.analyzeBinaryData(widget.data),
        'compression': dataViewerService.decompressData(widget.data),
        'serialization': dataViewerService.detectDataType(widget.data),
        'protobuf': dataViewerService.analyzeProtobuf(widget.data, ''),
        'msgpack': dataViewerService.analyzeMessagePack(widget.data),
      };
      
      setState(() {
        _analysisResult = result;
      });
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildBinaryView() {
    if (_analysisResult == null || _analysisResult!['binary'] == null) {
      return const Center(child: Text('无数据'));
    }

    final binaryData = _analysisResult!['binary'];
    if (binaryData['error'] != null) {
      return Center(child: Text('错误: ${binaryData['error']}'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('原始数据长度: ${binaryData['length']} 字节'),
          const SizedBox(height: 16),
          Text('十六进制视图:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              binaryData['hex'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
          const SizedBox(height: 16),
          Text('二进制视图:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              binaryData['binary'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
          const SizedBox(height: 16),
          Text('ASCII视图:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              binaryData['asciiPrintable'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompressionView() {
    if (_analysisResult == null || _analysisResult!['compression'] == null) {
      return const Center(child: Text('无数据'));
    }

    final compressionData = _analysisResult!['compression'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (compressionData['error'] != null)
            InfoBar(
              title: const Text('错误'),
              content: Text(compressionData['error']),
              severity: InfoBarSeverity.error,
            )
          else ...[
            _buildCompressionType('Gzip', compressionData),
            const SizedBox(height: 16),
            _buildCompressionType('Brotli', compressionData),
            const SizedBox(height: 16),
            _buildCompressionType('Deflate', compressionData),
          ],
        ],
      ),
    );
  }

  Widget _buildCompressionType(String type, Map<String, dynamic> data) {
    final successKey = '${type.toLowerCase()}_success';
    final errorKey = '${type.toLowerCase()}_error';
    final dataKey = type.toLowerCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$type 解压:', style: FluentTheme.of(context).typography.bodyStrong),
            const SizedBox(height: 8),
            if (data[successKey] == true)
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.lighter,
                  border: Border.all(color: Colors.green.normal),
                ),
                child: SelectableText(
                  data[dataKey],
                  style: const TextStyle(fontFamily: 'Courier New'),
                ),
              )
            else
              Text('解压失败: ${data[errorKey] ?? "未知错误"}'),
          ],
        ),
      ),
    );
  }

  Widget _buildSerializationView() {
    final dataViewerService = ref.read(dataViewerServiceProvider);
    final detectedType = dataViewerService.detectDataType(widget.data);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('检测到的数据类型: $detectedType', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 16),
          if (detectedType == 'JSON')
            _buildJsonView()
          else if (detectedType == 'Base64')
            _buildBase64View()
          else if (detectedType == 'Hex')
            _buildHexView()
          else
            const Text('文本数据'),
        ],
      ),
    );
  }

  Widget _buildJsonView() {
    try {
      final jsonData = _analysisResult?['serialization'];
      final prettyJson = const JsonEncoder.withIndent('  ').convert(jsonData);

      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.grey[30],
          border: Border.all(color: Colors.grey[50]!),
        ),
        child: SelectableText(
          prettyJson,
          style: const TextStyle(fontFamily: 'Courier New'),
        ),
      );
    } catch (e) {
      return Text('JSON解析错误: $e');
    }
  }

  Widget _buildBase64View() {
    try {
      final decoded = utf8.decode(base64.decode(widget.data));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Base64解码结果:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              decoded,
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
        ],
      );
    } catch (e) {
      return Text('Base64解码错误: $e');
    }
  }

  Widget _buildHexView() {
    try {
      final dataViewerService = ref.read(dataViewerServiceProvider);
      final bytes = dataViewerService.hexToBytes(widget.data);
      final ascii = dataViewerService.bytesToAscii(bytes);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('十六进制解码结果:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Text('ASCII: $ascii'),
          const SizedBox(height: 8),
          Text('字节长度: ${bytes.length}'),
        ],
      );
    } catch (e) {
      return Text('十六进制解码错误: $e');
    }
  }

  Widget _buildProtobufView() {
    if (_analysisResult == null || _analysisResult!['protobuf'] == null) {
      return const Center(child: Text('无数据'));
    }

    final protobufData = _analysisResult!['protobuf'];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Protocol Buffers 分析:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 16),
          Text('数据长度: ${protobufData['length']} 字节'),
          const SizedBox(height: 8),
          Text('十六进制表示:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              protobufData['hex'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
          const SizedBox(height: 16),
          InfoBar(
            title: const Text('注意'),
            content: Text(protobufData['warning']),
            severity: InfoBarSeverity.warning,
          ),
        ],
      ),
    );
  }

  Widget _buildMessagePackView() {
    if (_analysisResult == null || _analysisResult!['msgpack'] == null) {
      return const Center(child: Text('无数据'));
    }

    final msgpackData = _analysisResult!['msgpack'];

    if (msgpackData['error'] != null) {
      return Center(child: Text('错误: ${msgpackData['error']}'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('MessagePack 分析:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 16),
          Text('解包数据类型: ${msgpackData['type']}'),
          const SizedBox(height: 8),
          Text('JSON表示:', style: FluentTheme.of(context).typography.bodyStrong),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[30],
              border: Border.all(color: Colors.grey[50]!),
            ),
            child: SelectableText(
              msgpackData['json'],
              style: const TextStyle(fontFamily: 'Courier New'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldPage(
      header: PageHeader(
        title: Text('数据查看器${widget.keyName != null ? ' - ${widget.keyName}' : ''}'),
      ),
      content: _isLoading
          ? const Center(child: ProgressRing())
          : Column(
              children: [
                TabView(
          currentIndex: _selectedTab == 'binary' ? 0 : 
                       _selectedTab == 'compression' ? 1 : 
                       _selectedTab == 'serialization' ? 2 : 
                       _selectedTab == 'protobuf' ? 3 : 4,
          onChanged: (index) {
            setState(() {
              _selectedTab = index == 0 ? 'binary' : 
                           index == 1 ? 'compression' : 
                           index == 2 ? 'serialization' : 
                           index == 3 ? 'protobuf' : 'msgpack';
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
              text: const Text('Protocol Buffers'),
              body: _buildProtobufView(),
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
}