import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';

class TwoFactorAuthScreen extends StatefulWidget {
  const TwoFactorAuthScreen({super.key});

  @override
  _TwoFactorAuthScreenState createState() => _TwoFactorAuthScreenState();
}

class _TwoFactorAuthScreenState extends State<TwoFactorAuthScreen> {
  bool _is2FAEnabled = false;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load2FAStatus();
  }

  Future<void> _load2FAStatus() async {
    final profile = await FirebaseService().getUserProfile();
    if (profile != null && profile.containsKey('twoFactorEnabled')) {
      setState(() {
        _is2FAEnabled = profile['twoFactorEnabled'];
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _toggle2FA(bool value) async {
    setState(() => _isLoading = true);
    try {
      await FirebaseService().updateTwoFactorStatus(enabled: value);
      setState(() {
        _is2FAEnabled = value;
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('2FA ${value ? "enabled" : "disabled"}')),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update 2FA')),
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
        iconTheme: IconThemeData(color: Colors.lightBlue),
        title: Text(
          'Two-Factor Authentication',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.lightBlue))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Enhance your account security by enabling two-factor authentication.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 16.0,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 20),
                  SwitchListTile(
                    title: Text(
                      'Enable Two-Factor Authentication',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    subtitle: Text(
                      'Require a verification code when signing in.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                    value: _is2FAEnabled,
                    onChanged: _toggle2FA,
                    activeColor: Colors.lightBlue,
                  ),
                  Divider(color: colorScheme.outlineVariant ?? Colors.grey[800]),
                  Text(
                    'Verification Methods',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  SizedBox(height: 10),
                  ListTile(
                    leading: Icon(Icons.sms, color: Colors.blue),
                    title: Text('SMS Verification', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                    subtitle: Text('Receive a verification code via SMS', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
                  ),
                  ListTile(
                    leading: Icon(Icons.email, color: Colors.blue),
                    title: Text('Email Verification', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                    subtitle: Text('Receive a verification code via email', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
                  ),
                  ListTile(
                    leading: Icon(Icons.security, color: Colors.blue),
                    title: Text('Authenticator App', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                    subtitle: Text('Use an authenticator app (e.g., Google Authenticator)', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
                  ),
                ],
              ),
            ),
    );
  }
}
