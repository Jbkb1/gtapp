import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

class PermissionManagementScreen extends StatefulWidget {
  const PermissionManagementScreen({super.key});

  @override
  _PermissionManagementScreenState createState() => _PermissionManagementScreenState();
}

class _PermissionManagementScreenState extends State<PermissionManagementScreen> {
  Map<String, PermissionStatus> _permissions = {};

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    final statuses = {
      "Location": await Permission.location.status,
      "Camera": await Permission.camera.status,
      "Microphone": await Permission.microphone.status,
      "Notifications": await Permission.notification.status,
    };

    setState(() => _permissions = statuses);
  }

  Future<void> _requestPermission(Permission permission, String name) async {
    final status = await permission.request();
    await _checkPermissions(); // refresh after request

    if (status.isPermanentlyDenied) {
      _showSettingsDialog(name);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name permission: ${status.toString().split(".").last}')),
      );
    }
  }

  void _showSettingsDialog(String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$name Permission Required'),
        content: Text('Please enable $name access in your device settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(ctx);
            },
            child: Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  IconData _getPermissionIcon(String name) {
    switch (name) {
      case "Location": return Icons.location_on;
      case "Camera": return Icons.camera_alt;
      case "Microphone": return Icons.mic;
      case "Notifications": return Icons.notifications;
      default: return Icons.security;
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
          'Permissions Management',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      body: ListView(
        padding: EdgeInsets.only(top: 12),
        children: [
          _buildPermissionTile("Location", Permission.location, theme, colorScheme),
          _buildPermissionTile("Camera", Permission.camera, theme, colorScheme),
          _buildPermissionTile("Microphone", Permission.microphone, theme, colorScheme),
          _buildPermissionTile("Notifications", Permission.notification, theme, colorScheme),
        ],
      ),
    );
  }

  Widget _buildPermissionTile(String name, Permission permission, ThemeData theme, ColorScheme colorScheme) {
    final status = _permissions[name];

    final isGranted = status == PermissionStatus.granted;
    final isDenied = status == PermissionStatus.denied;
    final isPermanentlyDenied = status == PermissionStatus.permanentlyDenied;

    Color statusColor = isGranted
        ? Colors.green
        : isPermanentlyDenied
            ? Colors.red
            : colorScheme.onSurface.withOpacity(0.7);

    return Card(
      color: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: ListTile(
        leading: Icon(
          _getPermissionIcon(name),
          color: statusColor,
        ),
        title: Text(
          name,
          style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
        ),
        subtitle: Text(
          isGranted
              ? "Allowed"
              : isPermanentlyDenied
                  ? "Permanently Denied"
                  : "Not Allowed",
          style: theme.textTheme.bodySmall?.copyWith(color: statusColor),
        ),
        trailing: ElevatedButton(
          onPressed: () => _requestPermission(permission, name),
          style: ElevatedButton.styleFrom(
            backgroundColor: isGranted ? Colors.grey : Colors.lightBlue,
            foregroundColor: Colors.white,
          ),
          child: Text(isGranted ? "Recheck" : "Allow"),
        ),
      ),
    );
  }
}
