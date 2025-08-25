# Redis Studio

一个基于 Flutter 和 Fluent UI 的现代化 Redis 桌面管理工具，参考 AnotherRedisDesktopManager 功能设计。

## 🚀 功能特性

### ✅ 已完成功能

- 🔗 **连接管理**: 支持 Redis 连接配置和管理，包括 SSH 隧道和哨兵模式
- 🌳 **树形视图**: 基于分隔符的键值树形浏览，支持自定义分隔符
- 📊 **数据查看**: 支持所有 Redis 数据类型的查看和编辑
  - String, Hash, List, Set, ZSet
  - Redis Streams (XADD, XREAD, XGROUP, XACK 等)
  - RedisJSON (JSON.SET, JSON.GET, JSON.DEL 等)
- 🔍 **搜索过滤**: 强大的键值搜索和过滤功能
- 🎨 **现代化 UI**: 基于 Fluent UI 的美观界面
- 🌍 **多语言**: 支持中文和英文界面
- 💾 **内存分析**: 详细的内存使用分析和可视化
- ⏱️ **TTL 管理**: 批量键 TTL 操作和过期提醒
- 📤 **导入导出**: 批量键导入/导出功能
- 🔧 **批量操作**: 多选/批量删除、重命名操作
- 💻 **CLI 控制台**: 内置 Redis 命令行，支持命令历史和语法高亮
- 📝 **慢查询日志**: Redis 慢查询日志查看和导出

### 🚧 开发中功能

- 📊 **服务器状态监控**: 实时监控 Redis 服务器状态
- 🖱️ **右键菜单**: 上下文菜单功能
- ⌨️ **键盘快捷键**: 全局快捷键支持
- ⚡ **虚拟滚动**: 大数据量性能优化

### 📋 计划功能

- 🔄 **命令监控**: 实时命令监控功能
- 🔗 **连接池管理**: 多连接管理和故障转移
- 🔄 **自动更新**: 应用版本更新检查
- 🔍 **搜索历史**: 持久化搜索历史和自动补全
- 🔒 **SSL/TLS 支持**: 安全连接支持
- 💾 **数据备份**: 数据备份和恢复功能
- 📊 **操作审计**: 操作日志和权限管理

## 📊 开发进度

- **已完成**: 20/35 功能模块
- **进行中**: 0/35 功能模块
- **待开始**: 15/35 功能模块

详细进度请查看 [TODO.md](TODO.md)

## 🏗️ 项目结构

```
lib/
├── core/                    # 核心服务
│   ├── services/           # 业务服务
│   │   ├── redis_service.dart
│   │   ├── ssh_service.dart
│   │   ├── sentinel_service.dart
│   │   ├── memory_analysis_service.dart
│   │   └── ...
│   ├── providers/          # 状态管理
│   │   └── providers.dart
│   └── localization/       # 国际化
│       └── app_localizations.dart
├── models/                 # 数据模型
│   ├── redis_connection.dart
│   ├── redis_key.dart
│   ├── redis_stream.dart
│   └── ...
├── pages/                  # 页面组件
│   ├── connections_page.dart
│   ├── console_page.dart
│   └── ...
├── widgets/                # UI组件
│   ├── main_layout.dart
│   ├── key_tree_view.dart
│   ├── data_viewer_page.dart
│   └── ...
└── main.dart              # 应用入口
```

## 🚀 快速开始

### 环境要求

- Flutter 3.0+
- Dart 3.0+
- macOS 10.15+ (用于桌面应用)

### 安装和运行

```bash
# 克隆项目
git clone <repository-url>
cd redis_studio

# 安装依赖
flutter pub get

# 运行应用
flutter run -d macos
```

## 📚 文档

- [TODO.md](TODO.md) - 功能开发清单
- [FEATURE_COMPARISON.md](FEATURE_COMPARISON.md) - 与 AnotherRedisDesktopManager 功能对比
- [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) - 功能实现指南

## 🎯 开发目标

Redis Studio 的目标是成为功能完整、性能优秀的 Redis 桌面管理工具，在保持现代化 UI 的同时，提供与 AnotherRedisDesktopManager 相当的功能完整性。

### 核心优势

- 🎨 **现代化界面**: 基于 Fluent UI 的现代化设计
- ⚡ **高性能**: Flutter 原生性能，支持大数据量
- 🔧 **可扩展**: 模块化架构，易于扩展
- 🌍 **跨平台**: 支持 Windows、macOS、Linux
- 📱 **响应式**: 自适应不同屏幕尺寸

## 🤝 贡献指南

欢迎贡献代码！请查看以下文档：

1. 查看 [TODO.md](TODO.md) 了解待开发功能
2. 参考 [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) 了解实现指南
3. 遵循 Flutter 最佳实践和代码规范
4. 提交前请运行测试确保功能正常

## 📄 许可证

本项目采用 MIT 许可证。

---

_最后更新：2025-08-22_
