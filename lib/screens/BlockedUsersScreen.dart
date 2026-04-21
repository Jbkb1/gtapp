import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  _BlockedUsersScreenState createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  List<String> blockedUsers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBlockedUsers();
  }

  Future<void> _loadBlockedUsers() async {
    final profile = await FirebaseService().getUserProfile();
    setState(() {
      blockedUsers = List<String>.from(profile?['blockedUsers'] ?? []);
      isLoading = false;
    });
  }

  Future<void> _unblockUser(String userId) async {
    await FirebaseService().unblockUser(userId);
    setState(() {
      blockedUsers.remove(userId);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$userId has been unblocked')),
    );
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
          'Blocked Users',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator(color: Colors.lightBlue))
          : blockedUsers.isEmpty
              ? Center(
                  child: Text(
                    'No blocked users',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: 18.0,
                      color: colorScheme.onSurface.withOpacity(0.6),
                    ),
                  ),
                )
              : ListView.builder(
                  itemCount: blockedUsers.length,
                  itemBuilder: (context, index) {
                    final userId = blockedUsers[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: colorScheme.surfaceContainerHighest ?? Colors.grey[300],
                        child: Icon(Icons.person, color: Colors.blue),
                      ),
                      title: Text(
                        userId,
                        style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => _unblockUser(userId),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: Text('Unblock'),
                      ),
                    );
                  },
                ),
    );
  }
}
