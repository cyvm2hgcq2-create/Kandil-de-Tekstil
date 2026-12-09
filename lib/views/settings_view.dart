import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/production_provider.dart';
import '../theme/app_theme.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ProductionProvider>(context);

    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 90,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Uygulama Ayarları',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: AppTheme.cardBg(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.separator(context)),
            ),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(CupertinoIcons.sun_max_fill),
                  title: const Text('Tema Modu'),
                  trailing: CupertinoSegmentedControl<ThemeMode>(
                    children: const {
                      ThemeMode.system: Text('Sistem', style: TextStyle(fontSize: 12)),
                      ThemeMode.light: Text('Açık', style: TextStyle(fontSize: 12)),
                      ThemeMode.dark: Text('Koyu', style: TextStyle(fontSize: 12)),
                    },
                    groupValue: provider.themeMode,
                    onValueChanged: (ThemeMode mode) {
                      provider.setThemeMode(mode);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
