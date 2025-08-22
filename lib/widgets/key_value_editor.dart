import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';
import '../core/localization/app_localizations.dart';
import '../models/redis_key.dart';
import '../services/redis_service.dart';
import 'stream_view.dart';
import 'stream_groups_view.dart';
import 'json_editor.dart';
import '../widgets/formatter_selector.dart';
import '../widgets/data_viewer_simple.dart';

class KeyValueEditor extends ConsumerStatefulWidget {
  final RedisKey redisKey;
  
  const KeyValueEditor({super.key, required this.redisKey});

  @override
  ConsumerState<KeyValueEditor> createState() => _KeyValueEditorState();
}

class _KeyValueEditorState extends ConsumerState<KeyValueEditor> {
  bool _isLoading = false;
  dynamic _value;
  final TextEditingController _stringController = TextEditingController();
  final Map<String, TextEditingController> _hashControllers = {};
  final List<TextEditingController> _listControllers = [];
  final List<TextEditingController> _setControllers = [];
  final List<Map<String, dynamic>> _zsetItems = [];
  int _ttl = -1;
  String _streamViewMode = 'messages';

  @override
  void initState() {
    super.initState();
    _loadKeyValue();
  }

  @override
  void dispose() {
    _stringController.dispose();
    for (var controller in _hashControllers.values) {
      controller.dispose();
    }
    for (var controller in _listControllers) {
      controller.dispose();
    }
    for (var controller in _setControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _loadKeyValue() async {
    setState(() {
      _isLoading = true;
    });

    final redisService = ref.read(redisServiceProvider);
    
    try {
      _ttl = await redisService.getKeyTTL(widget.redisKey.key) ?? -1;
      
      switch (widget.redisKey.type.toLowerCase()) {
        case 'string':
          _value = await redisService.getStringValue(widget.redisKey.key);
          _stringController.text = _value ?? '';
          break;
        case 'hash':
          _value = await redisService.getHashValue(widget.redisKey.key);
          _hashControllers.clear();
          if (_value != null) {
            (_value as Map).forEach((k, v) {
              _hashControllers[k] = TextEditingController(text: v.toString());
            });
          }
          break;
        case 'list':
          _value = await redisService.getListValue(widget.redisKey.key);
          _listControllers.clear();
          if (_value != null) {
            for (var item in _value as List) {
              _listControllers.add(TextEditingController(text: item.toString()));
            }
          }
          break;
        case 'set':
          _value = await redisService.getSetValue(widget.redisKey.key);
          _setControllers.clear();
          if (_value != null) {
            for (var item in _value as List) {
              _setControllers.add(TextEditingController(text: item.toString()));
            }
          }
          break;
        case 'zset':
          _value = await redisService.getZSetValue(widget.redisKey.key);
          _zsetItems.clear();
          if (_value != null) {
            _zsetItems.addAll(_value as List<Map<String, dynamic>>);
          }
          break;
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveChanges() async {
    final redisService = ref.read(redisServiceProvider);
    
    try {
      switch (widget.redisKey.type.toLowerCase()) {
        case 'string':
          await redisService.setStringValue(widget.redisKey.key, _stringController.text);
          break;
        case 'hash':
          final hashMap = <String, dynamic>{};
          _hashControllers.forEach((k, v) {
            hashMap[k] = v.text;
          });
          await redisService.setHashValue(widget.redisKey.key, hashMap);
          break;
        case 'list':
          final list = _listControllers.map((c) => c.text).toList();
          await redisService.setListValue(widget.redisKey.key, list);
          break;
        case 'set':
          final set = _setControllers.map((c) => c.text).toList();
          await redisService.setSetValue(widget.redisKey.key, set);
          break;
        case 'zset':
          // Implement zset save
          break;
      }
      
      if (_ttl >= 0) {
        await redisService.setKeyTTL(widget.redisKey.key, _ttl);
      }
      
      _loadKeyValue();
    } catch (e) {
      // Handle error
    }
  }

  Widget _buildStringEditor() {
    String formattedValue = _stringController.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('String Value:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: FormatterSelector(
                value: _stringController.text,
                onFormatted: (formatted) {
                  setState(() {
                    _stringController.text = formatted;
                  });
                },
              ),
            ),
            const SizedBox(width: 8),
            Button(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => ContentDialog(
                    title: const Text('数据查看器'),
                    content: SizedBox(
                      width: 800,
                      height: 600,
                      child: DataViewerSimple(
                        data: _stringController.text,
                        keyName: widget.redisKey.key,
                      ),
                    ),
                    actions: [
                      Button(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('关闭'),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('数据查看器'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextBox(
          controller: _stringController,
          maxLines: 10,
          style: const TextStyle(fontFamily: 'Courier New'),
        ),
      ],
    );
  }

  Widget _buildHashEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Hash Fields:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._hashControllers.entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 3,
                child: TextBox(controller: entry.value),
              ),
            ],
          ),
        )),
        FilledButton(
          onPressed: () {
            setState(() {
              _hashControllers['new_key'] = TextEditingController();
            });
          },
          child: Text(AppLocalizations.of(context)!.addField),
        ),
      ],
    );
  }

  Widget _buildListEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('List Items:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._listControllers.asMap().entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text('${entry.key}: ', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Expanded(
                child: TextBox(controller: entry.value),
              ),
            ],
          ),
        )),
        FilledButton(
          onPressed: () {
            setState(() {
              _listControllers.add(TextEditingController());
            });
          },
          child: Text(AppLocalizations.of(context)!.addItem),
        ),
      ],
    );
  }

  Widget _buildSetEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Set Members:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._setControllers.asMap().entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextBox(controller: entry.value),
        )),
        FilledButton(
          onPressed: () {
            setState(() {
              _setControllers.add(TextEditingController());
            });
          },
          child: Text(AppLocalizations.of(context)!.addMember),
        ),
      ],
    );
  }

  Widget _buildZSetEditor() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Sorted Set Members:', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ..._zsetItems.asMap().entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Expanded(
                child: TextBox(
                  controller: TextEditingController(text: entry.value['member'].toString()),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 100,
                child: TextBox(
                  controller: TextEditingController(text: entry.value['score'].toString()),
                ),
              ),
            ],
          ),
        )),
        FilledButton(
          onPressed: () {
            setState(() {
              _zsetItems.add({'member': '', 'score': 0});
            });
          },
          child: Text(AppLocalizations.of(context)!.addMember),
        ),
      ],
    );
  }

  Widget _buildStreamEditor() {
    return Column(
      children: [
        const SizedBox(height: 8),
        Row(
          children: [
            Button(
              onPressed: () {
                setState(() {
                  _streamViewMode = 'messages';
                });
              },
              child: const Text('消息'),
            ),
            const SizedBox(width: 8),
            Button(
              onPressed: () {
                setState(() {
                  _streamViewMode = 'groups';
                });
              },
              child: const Text('消费者组'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _streamViewMode == 'messages'
              ? StreamView(
                  keyName: widget.redisKey.key,
                  redisService: ref.read(redisServiceProvider),
                )
              : StreamGroupsView(
                  keyName: widget.redisKey.key,
                  redisService: ref.read(redisServiceProvider),
                ),
        ),
      ],
    );
  }

  Widget _buildJsonEditor() {
    return JsonEditor(
      keyName: widget.redisKey.key,
      redisService: ref.read(redisServiceProvider),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: ProgressRing());
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[20],
            border: Border(bottom: BorderSide(color: Colors.grey[30]!)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.redisKey.key,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Text('${AppLocalizations.of(context)!.type}: ${widget.redisKey.type.toUpperCase()}'),
                  ],
                ),
              ),
              Row(
                children: [
                  Text(AppLocalizations.of(context)!.ttl + ':'),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 100,
                    child: TextBox(
                      controller: TextEditingController(text: _ttl.toString()),
                      onChanged: (value) {
                        _ttl = int.tryParse(value) ?? -1;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              FilledButton(
                onPressed: _saveChanges,
                child: Text(AppLocalizations.of(context)!.save),
              ),
              IconButton(
                icon: const Icon(FluentIcons.refresh),
                onPressed: _loadKeyValue,
              ),
            ],
          ),
        ),
        
        // Content
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Builder(
              builder: (context) {
                switch (widget.redisKey.type.toLowerCase()) {
                  case 'string':
                    return _buildStringEditor();
                  case 'hash':
                    return _buildHashEditor();
                  case 'list':
                    return _buildListEditor();
                  case 'set':
                    return _buildSetEditor();
                  case 'zset':
                    return _buildZSetEditor();
                  case 'stream':
                    return _buildStreamEditor();
                  case 'rejson':
                    return _buildJsonEditor();
                  case 'json':
                    return _buildJsonEditor();
                  default:
                    return Text(AppLocalizations.of(context)!.keyTypeNotSupport);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}