import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('帮助与支持'),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildQuickStartSection(),
          const SizedBox(height: 24),
          _buildFeaturesSection(),
          const SizedBox(height: 24),
          _buildTroubleshootingSection(),
          const SizedBox(height: 24),
          _buildAboutSection(),
        ],
      ),
    );
  }

  Widget _buildQuickStartSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '快速开始',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildHelpItem(
              icon: Icons.add_circle_outline,
              title: '添加连接',
              description: '点击左侧面板的"+"按钮，填写Redis服务器信息',
            ),
            _buildHelpItem(
              icon: Icons.link,
              title: '连接服务器',
              description: '选择已添加的连接，点击连接按钮建立连接',
            ),
            _buildHelpItem(
              icon: Icons.storage,
              title: '浏览数据',
              description: '连接成功后，在左侧面板浏览Redis键值',
            ),
            _buildHelpItem(
              icon: Icons.edit,
              title: '编辑数据',
              description: '双击键值或右键菜单进行编辑',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '功能介绍',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildFeatureItem(
              icon: Icons.security,
              title: 'SSH隧道',
              description: '支持通过SSH隧道安全连接Redis服务器',
            ),
            _buildFeatureItem(
              icon: Icons.shield,
              title: 'SSL加密',
              description: '支持SSL/TLS加密连接',
            ),
            _buildFeatureItem(
              icon: Icons.dns,
              title: '集群模式',
              description: '支持Redis集群连接和管理',
            ),
            _buildFeatureItem(
              icon: Icons.network_check,
              title: '哨兵模式',
              description: '支持Redis Sentinel高可用连接',
            ),
            _buildFeatureItem(
              icon: Icons.terminal,
              title: '命令行',
              description: '内置Redis命令行界面，支持所有Redis命令',
            ),
            _buildFeatureItem(
              icon: Icons.memory,
              title: '内存分析',
              description: '实时查看内存使用情况，分析大键值',
            ),
            _buildFeatureItem(
              icon: Icons.import_export,
              title: '数据导入导出',
              description: '支持JSON、CSV、Redis协议等多种格式',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTroubleshootingSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '常见问题',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTroubleshootingItem(
              title: '连接失败',
              solutions: [
                '检查Redis服务器是否运行',
                '确认主机地址和端口正确',
                '检查防火墙设置',
                '验证用户名和密码',
              ],
            ),
            _buildTroubleshootingItem(
              title: 'SSH连接问题',
              solutions: [
                '检查SSH服务是否运行',
                '确认SSH密钥权限',
                '验证SSH用户权限',
                '检查SSH端口设置',
              ],
            ),
            _buildTroubleshootingItem(
              title: 'SSL连接问题',
              solutions: [
                '检查SSL证书有效性',
                '确认SSL配置正确',
                '验证证书链完整性',
                '检查证书密码',
              ],
            ),
            _buildTroubleshootingItem(
              title: '性能问题',
              solutions: [
                '减少键值加载数量',
                '使用SCAN命令代替KEYS',
                '避免大键值操作',
                '启用连接池',
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '关于',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            const ListTile(
              leading: Icon(Icons.info_outline),
              title: Text('Redis Studio'),
              subtitle: Text('现代化的Redis桌面管理工具'),
            ),
            const ListTile(
              leading: Icon(Icons.code),
              title: Text('版本'),
              subtitle: Text('1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.bug_report),
              title: const Text('报告问题'),
              subtitle: const Text('在GitHub上提交问题'),
              onTap: () => _launchURL('https://github.com/redis-studio/redis-studio/issues'),
            ),
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('给我们评分'),
              subtitle: const Text('在GitHub上给我们一个star'),
              onTap: () => _launchURL('https://github.com/redis-studio/redis-studio'),
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('查看文档'),
              subtitle: const Text('完整的用户手册'),
              onTap: () => _launchURL('https://redis-studio.github.io/docs'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHelpItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureItem({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTroubleshootingItem({
    required String title,
    required List<String> solutions,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...solutions.map((solution) => Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.fiber_manual_record, size: 8, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    solution,
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw '无法打开链接: $url';
    }
  }
}

// 添加依赖包支持
class UrlLauncher {} // 占位类，实际使用需要导入 url_launcher 包