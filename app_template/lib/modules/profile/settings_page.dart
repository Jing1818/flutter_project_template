import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/providers/theme_provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final backgroundColor = theme.scaffoldBackgroundColor;
    final textPrimary = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, size: 20, color: textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "设置",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: textPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Appearance Section
            _buildSection(
              title: "外观",
              children: [
                _buildSettingsItem(
                  context: context,
                  icon: Icons.color_lens,
                  title: "主题外观",
                  textPrimary: textPrimary,
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () => _showThemeSelector(context),
                ),
                Divider(height: 1, indent: 60),
                _buildSettingsItem(
                  context: context,
                  icon: Icons.font_download,
                  title: "字体风格",
                  textPrimary: textPrimary,
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                  onTap: () {
                    // Font selector logic
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("字体选择功能示例")));
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // About Section
            _buildSection(
              title: "关于",
              children: [
                _buildSettingsItem(
                  context: context,
                  icon: Icons.info,
                  title: "关于",
                  textPrimary: textPrimary,
                  onTap: () => showAboutDialog(
                    context: context,
                    applicationName: "Flutter Template",
                    applicationVersion: "1.0.0",
                    children: [
                      const Text("这是一个基础 Flutter 项目模板。"),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 12, bottom: 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color textPrimary,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: textPrimary),
      title: Text(title, style: TextStyle(color: textPrimary)),
      trailing: trailing ?? const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
      onTap: onTap,
    );
  }

  void _showThemeSelector(BuildContext context) {
     showModalBottomSheet(
      context: context,
      builder: (context) {
        return Consumer<ThemeProvider>(
          builder: (context, themeProvider, child) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("选择主题", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildThemeOption(context, "标准白", AppThemeMode.standard, const Color(0xFFFAFAFA), themeProvider),
                      _buildThemeOption(context, "暗夜黑", AppThemeMode.night, const Color(0xFF1A1B26), themeProvider),
                      _buildThemeOption(context, "温柔杏", AppThemeMode.beige, const Color(0xFF8D6E63), themeProvider),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildThemeOption(
    BuildContext context,
    String label,
    AppThemeMode mode,
    Color color,
    ThemeProvider provider,
  ) {
    final isSelected = provider.currentMode == mode;
    return GestureDetector(
      onTap: () => provider.setTheme(mode),
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected ? Border.all(color: Colors.blue, width: 2) : Border.all(color: Colors.grey),
            ),
            child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}
