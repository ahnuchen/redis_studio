import 'package:fluent_ui/fluent_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/providers.dart';

class FeatureGuide extends ConsumerWidget {
  const FeatureGuide({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ScaffoldPage(
      header: PageHeader(
        title: const Text('功能导航指南'),
      ),
      content: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(context, '基础功能', [
              _buildFeatureCard(
                context,
                FluentIcons.folder_list,
                '键值浏览',
                '浏览和管理Redis键值',
                [
                  '• 树形视图：按层级结构显示键值',
                  '• 列表视图：快速查找和排序',
                  '• 搜索过滤：支持通配符搜索',
                  '• 类型标识：不同颜色区分数据类型',
                  '• 右键菜单：快速操作键值',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.code,
                '控制台',
                '执行Redis命令和脚本',
                [
                  '• 命令执行：支持所有Redis命令',
                  '• 历史记录：保存和重用命令',
                  '• 语法高亮：提高可读性',
                  '• 结果格式化：JSON、表格等格式',
                  '• 批量执行：一次执行多条命令',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.edit,
                '键值编辑',
                '查看和编辑Redis数据',
                [
                  '• 多格式支持：String、Hash、List、Set、ZSet',
                  '• 实时编辑：直接修改值',
                  '• 格式验证：确保数据正确性',
                  '• 撤销重做：操作历史管理',
                  '• 批量编辑：同时编辑多个字段',
                ],
              ),
            ]),
            const SizedBox(height: 32),
            _buildSection(context, '高级功能', [
              _buildFeatureCard(
                context,
                FluentIcons.chart,
                '性能监控',
                '实时监控Redis服务器状态',
                [
                  '• 服务器信息：版本、运行时间等',
                  '• 内存使用：详细的内存分析',
                  '• 连接统计：客户端连接信息',
                  '• 命令统计：命令执行频率',
                  '• 实时图表：可视化监控数据',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.timer,
                '慢查询日志',
                '分析和优化慢查询',
                [
                  '• 慢查询列表：显示所有慢查询',
                  '• 执行时间：精确到微秒',
                  '• 命令分析：慢查询原因分析',
                  '• 优化建议：性能改进建议',
                  '• 日志配置：动态调整慢查询阈值',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.info,
                '内存分析',
                '深入分析内存使用情况',
                [
                  '• 内存分布：各数据类型内存占用',
                  '• 大键分析：识别内存占用大的键',
                  '• 内存碎片：分析内存碎片情况',
                  '• 优化建议：内存优化策略',
                  '• 趋势分析：内存使用趋势',
                ],
              ),
            ]),
            const SizedBox(height: 32),
            _buildSection(context, '管理工具', [
              _buildFeatureCard(
                context,
                FluentIcons.timer,
                'TTL管理',
                '管理键的过期时间',
                [
                  '• TTL查看：显示所有键的过期时间',
                  '• 批量设置：同时设置多个键的TTL',
                  '• 过期提醒：即将过期的键提醒',
                  '• 模式匹配：按模式批量操作',
                  '• 统计信息：TTL分布统计',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.import,
                '导入导出',
                '批量导入导出数据',
                [
                  '• 数据导出：导出为JSON、CSV等格式',
                  '• 数据导入：从文件导入数据',
                  '• 格式转换：支持多种数据格式',
                  '• 增量同步：只同步变化的数据',
                  '• 备份恢复：完整的数据备份',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.edit,
                '批量操作',
                '批量处理Redis键值',
                [
                  '• 批量删除：按模式删除键',
                  '• 批量重命名：批量修改键名',
                  '• 批量移动：在数据库间移动键',
                  '• 批量复制：复制键到其他数据库',
                  '• 操作日志：记录所有批量操作',
                ],
              ),
            ]),
            const SizedBox(height: 32),
            _buildSection(context, '专业功能', [
              _buildFeatureCard(
                context,
                FluentIcons.command_prompt,
                'CLI控制台',
                '高级命令行界面',
                [
                  '• 完整CLI：支持所有redis-cli功能',
                  '• 管道操作：支持管道命令',
                  '• 脚本执行：Lua脚本支持',
                  '• 事务处理：MULTI/EXEC支持',
                  '• 调试模式：详细的调试信息',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.streaming,
                'Stream管理',
                'Redis Stream数据处理',
                [
                  '• Stream浏览：查看Stream内容',
                  '• 消费者组：管理消费者组',
                  '• 消息处理：添加和消费消息',
                  '• 偏移管理：管理消费偏移',
                  '• 实时监控：Stream实时状态',
                ],
              ),
              _buildFeatureCard(
                context,
                FluentIcons.code,
                'JSON编辑器',
                'RedisJSON数据处理',
                [
                  '• JSON浏览：树形显示JSON结构',
                  '• 路径编辑：支持JSONPath操作',
                  '• 语法验证：JSON格式验证',
                  '• 格式化：自动格式化JSON',
                  '• 搜索替换：JSON内容搜索',
                ],
              ),
            ]),
            const SizedBox(height: 32),
            _buildQuickStartGuide(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: FluentTheme.of(context).typography.titleLarge),
        const SizedBox(height: 16),
        Wrap(spacing: 16, runSpacing: 16, children: children),
      ],
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    IconData icon,
    String title,
    String description,
    List<String> features,
  ) {
    return Container(
      width: 350,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[10],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[30]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 24, color: Colors.blue),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      description,
                      style: TextStyle(color: Colors.grey[80], fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                feature,
                style: TextStyle(fontSize: 12, color: Colors.grey[100]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStartGuide(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blue.lightest,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.light),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(FluentIcons.lightbulb, color: Colors.blue),
              const SizedBox(width: 12),
              Text(
                '快速开始指南',
                style: FluentTheme.of(context).typography.title?.copyWith(color: Colors.blue.darkest),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildQuickStartStep(
            context,
            '1',
            '添加Redis连接',
            '在连接页面添加您的Redis服务器连接信息',
          ),
          _buildQuickStartStep(
            context,
            '2',
            '连接到Redis',
            '点击连接按钮，建立与Redis服务器的连接',
          ),
          _buildQuickStartStep(context, '3', '浏览键值', '在左侧面板中浏览和搜索Redis键值'),
          _buildQuickStartStep(context, '4', '使用控制台', '在控制台标签页中执行Redis命令'),
          _buildQuickStartStep(context, '5', '探索功能', '尝试使用监控、内存分析等高级功能'),
        ],
      ),
    );
  }

  Widget _buildQuickStartStep(
    BuildContext context,
    String step,
    String title,
    String description,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                step,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  description,
                  style: TextStyle(fontSize: 14, color: Colors.grey[100]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
