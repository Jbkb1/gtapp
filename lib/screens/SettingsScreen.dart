import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/screens/Tiers.dart';
import 'package:social_app/screens/LoginScreen.dart'; // Add this import
import 'ManageScreen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: Text("Sign Out", style: TextStyle(color: Colors.white)),
        content: Text("Are you sure you want to sign out?", style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => LoginScreen()),
                (route) => false,
              );
            },
            child: Text("Sign Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.lightBlue), // keep blue accent
        title: Text(
          'Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue, // keep blue accent
          ),
        ),
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      body: Stack(
        children: [
          ListView(
            children: [
              ListTile(
                leading: FaIcon(FontAwesomeIcons.circleUser, color: Colors.blue), // keep blue accent
                title: Text(
                  'Account Management',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    fontSize: 16.0,
                  ),
                ),
                subtitle: Text(
                  'Manage your account settings',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                    fontSize: 14.0,
                  ),
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => ManageAccountScreen()));
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.privacy_tip, color: Colors.blue), // keep blue accent
                title: Text(
                  'Privacy Settings',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                    fontSize: 16.0,
                  ),
                ),
                subtitle: Text(
                  'Review and control privacy preferences',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                    fontSize: 14.0,
                  ),
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => PrivacySettingsScreen()));
                },
              ),
              Divider(),
              ListTile(
                leading: Icon(Icons.leaderboard, color: Colors.lightBlue), // keep blue accent
                title: Text(
                  'Achievement Tiers',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                ),
                subtitle: Text(
                  'View and customize progress level goals',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.6),
                  ),
                ),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => TiersScreen()));
                },
              ),
            ],
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: GestureDetector(
              onTap: () => _showSignOutDialog(context),
              child: Text(
                'Sign Out',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Your Privacy Settings Screen remains unchanged ---
class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  _PrivacySettingsScreenState createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isPublic = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadUserSettings();
  }

  Future<void> _loadUserSettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      setState(() {
        _isPublic = userDoc.data()?['isPublic'] ?? true;
        _loading = false;
      });
    }
  }

  Future<void> _updatePrivacySetting(bool value) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'isPublic': value,
      });
      setState(() => _isPublic = value);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Privacy setting updated.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
        title: Text(
          'Privacy Settings',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: Colors.lightBlue))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Public Account',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: _isPublic,
                        onChanged: (val) => _updatePrivacySetting(val ?? true),
                        activeColor: Colors.lightBlue,
                      ),
                      Expanded(
                        child: Text(
                          'Default check-ins and posts are public\n(uncheck to make private by default)',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
    );
  }
}
