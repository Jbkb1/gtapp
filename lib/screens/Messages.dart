import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/firebaseService.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MessagesScreen extends StatelessWidget {
  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.lightBlue), // keep blue accent
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: Row(
          children: [
            Text(
              'Messages',
              style: theme.textTheme.titleLarge?.copyWith(color: Colors.lightBlue, fontWeight: FontWeight.bold), // keep blue accent
            ),
            Spacer(),
            IconButton(
              icon: FaIcon(FontAwesomeIcons.paperPlane, color: Colors.lightBlue), // keep blue accent
              onPressed: () {
                // TODO: Navigate to new message screen
              },
            ),
          ],
        ),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: FirebaseService().getUserChats(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'No messages found',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            );
          }

          final chats = snapshot.data!;
          return ListView.builder(
            itemCount: chats.length,
            itemBuilder: (context, index) {
              final chat = chats[index];
              final user = chat['otherUser'];

              return ListTile(
                leading: CircleAvatar(
                  backgroundImage: user['profileImageUrl'] != null
                      ? NetworkImage(user['profileImageUrl'])
                      : AssetImage('assets/default_user.png') as ImageProvider,
                ),
                title: Text(
                  '${user['username'] ?? 'User'}',
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  chat['lastMessage'] ?? '',
                  style: theme.textTheme.bodySmall,
                ),
                onTap: () {
                  // TODO: Navigate to ChatDetailScreen with chatId and user info
                },
              );
            },
          );
        },
      ),
    );
  }
}
