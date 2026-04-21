import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  _ChangePasswordScreenState createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  void _updatePassword() async {
    final newPassword = _newPasswordController.text.trim();
    final confirmPassword = _confirmPasswordController.text.trim();

    if (newPassword.isEmpty || confirmPassword.isEmpty) {
      _showSnackBar('All fields are required.', isError: true);
      return;
    }
    if (newPassword != confirmPassword) {
      _showSnackBar("Passwords don't match.", isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      await FirebaseService().changePassword(newPassword);
      _showSnackBar('Password updated successfully.');
      _clearFields();
    } catch (e) {
      _showSnackBar('Failed to update password. Try again.', isError: true);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
      ),
    );
  }

  void _clearFields() {
    _currentPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
  }

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.lightBlue),
        title: Text(
          'Change Password',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update your account password',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 20),

            TextField(
              controller: _currentPasswordController,
              obscureText: true,
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
              decoration: _inputDecoration('Current Password', Icons.lock, theme, colorScheme),
            ),
            SizedBox(height: 20),

            TextField(
              controller: _newPasswordController,
              obscureText: true,
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
              decoration: _inputDecoration('New Password', Icons.lock_outline, theme, colorScheme),
            ),
            SizedBox(height: 20),

            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
              decoration: _inputDecoration('Confirm New Password', Icons.lock_reset, theme, colorScheme),
            ),
            SizedBox(height: 30),

            Center(
              child: _isLoading
                  ? CircularProgressIndicator(color: Colors.lightBlue)
                  : ElevatedButton(
                      onPressed: _updatePassword,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.lightBlue,
                        padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text('Update Password', style: TextStyle(color: Colors.white)),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon, ThemeData theme, ColorScheme colorScheme) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.lightBlue),
      prefixIcon: Icon(icon, color: Colors.lightBlue),
      filled: true,
      fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.lightBlue),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.lightBlue, width: 2),
      ),
    );
  }
}
