import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/firebaseService.dart';
import 'UpdateContactInfoScreen.dart';
import '2fa.dart';
import 'BlockedUsersScreen.dart';
import 'ThemeScreen.dart';
import 'ChangePasswordScreen.dart';
import 'permissions.dart';
import 'langRegion.dart';

class ManageAccountScreen extends StatelessWidget {
  final FirebaseService _firebaseService = FirebaseService();

  ManageAccountScreen({super.key});

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.warning_amber_rounded, size: 50, color: Colors.red),
              SizedBox(height: 10),
              Text(
                'Are you sure you want to delete your account?\nThis action cannot be undone.',
                style: TextStyle(color: Colors.white, fontSize: 16),
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _firebaseService.deleteAccount();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Account deleted successfully!')),
                );
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Manage Account',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 15.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue, // keep blue accent
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          children: [
            _buildSectionHeader('Profile Management', theme, colorScheme),
            _buildAccountOption(
              context,
              title: 'Update Contact Info',
              subtitle: 'Change your email or phone number',
              icon: Icons.contact_mail,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => UpdateContactInfoScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildSectionHeader('Security', theme, colorScheme),
            _buildAccountOption(
              context,
              title: 'Change Password',
              subtitle: 'Update your account password',
              icon: FontAwesomeIcons.lock,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ChangePasswordScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildAccountOption(
              context,
              title: 'Enable Two-Factor Authentication',
              subtitle: 'Secure your account with 2FA',
              icon: Icons.security,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TwoFactorAuthScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildSectionHeader('Privacy Settings', theme, colorScheme),
            _buildAccountOption(
              context,
              title: 'Blocked Users',
              subtitle: 'Manage users you have blocked',
              icon: Icons.block,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BlockedUsersScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildAccountOption(
              context,
              title: 'Permissions Management',
              subtitle: 'Control app permissions',
              icon: Icons.settings,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PermissionManagementScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildSectionHeader('Account Preferences', theme, colorScheme),
            _buildAccountOption(
              context,
              title: 'Language & Region',
              subtitle: 'Set your preferred language and region',
              icon: Icons.language,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => LanguageRegionScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildAccountOption(
              context,
              title: 'Theme',
              subtitle: 'Choose between light or dark mode',
              icon: Icons.brightness_6,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThemeSettingsScreen())),
              theme: theme,
              colorScheme: colorScheme,
            ),
            SizedBox(height: 10),
            GestureDetector(
              onTap: () => _showDeleteAccountDialog(context),
              child: Center(
                child: Text(
                  'Delete Account',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 15.0,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Text(
        title,
        style: theme.textTheme.titleLarge?.copyWith(
          fontSize: 15.0,
          fontWeight: FontWeight.bold,
          color: Colors.lightBlue, // keep blue accent
        ),
      ),
    );
  }

  Widget _buildAccountOption(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4),
      color: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: Icon(icon, color: Colors.lightBlue, size: 22),
        title: Text(title, style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface, fontSize: 15, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.7), fontSize: 12)),
        trailing: Icon(Icons.arrow_forward_ios, color: Colors.lightBlue, size: 16),
        onTap: onTap,
      ),
    );
  }
}
