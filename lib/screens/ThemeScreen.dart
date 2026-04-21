import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ThemeSettingsScreen extends StatelessWidget {
  const ThemeSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Theme Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose Your Preferred Theme',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 20),

            // Light Theme Option
            ListTile(
              leading: Icon(Icons.wb_sunny, color: Colors.amber),
              title: Text('Light Mode', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
              onTap: () {
                Provider.of<ThemeProvider>(context, listen: false).setTheme(ThemeMode.light);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Light Mode Activated')),
                );
              },
            ),
            Divider(),

            // Dark Theme Option
            ListTile(
              leading: Icon(Icons.nightlight_round, color: Colors.deepPurple),
              title: Text('Dark Mode', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
              onTap: () {
                Provider.of<ThemeProvider>(context, listen: false).setTheme(ThemeMode.dark);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Dark Mode Activated')),
                );
              },
            ),
            Divider(),

            // System Default Theme Option
            ListTile(
              leading: Icon(Icons.brightness_auto, color: Colors.blue),
              title: Text('Use System Default', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
              onTap: () {
                Provider.of<ThemeProvider>(context, listen: false).setTheme(ThemeMode.system);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('System Default Theme Activated')),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// ThemeProvider for Managing Theme Selection
class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  void setTheme(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
  }
}
