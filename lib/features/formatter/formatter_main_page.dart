import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/services/custom_formatter_service.dart';
import '../../core/providers/providers.dart';
import 'custom_formatter_page.dart';

class FormatterMainPage extends ConsumerWidget {
  const FormatterMainPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScaffoldPage(
      header: const PageHeader(
        title: Text('数据格式化'),
      ),
      content: const CustomFormatterPage(),
    );
  }
}