import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_app/screens/OtherUsersProfile.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  // Only used if tier data isn't in Firestore
  String getTier(int streak) {
    if (streak >= 100) return 'Elite';
    if (streak >= 60) return 'Disciplined';
    if (streak >= 30) return 'Committed';
    if (streak >= 14) return 'Grinder';
    return 'Rookie';
  }

  String getTierEmoji(String tier) {
    switch (tier) {
      case 'Elite':
        return '👑';
      case 'Disciplined':
        return '🧘';
      case 'Committed':
        return '🎯';
      case 'Grinder':
        return '⚙️';
      default:
        return '🐣';
    }
  }

  Color getTierColor(String tier) {
    switch (tier) {
      case 'Elite':
        return Colors.yellowAccent;
      case 'Disciplined':
        return Colors.deepOrangeAccent;
      case 'Committed':
        return Colors.lightBlue;
      case 'Grinder':
        return Colors.greenAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          '🔥 Streak Leaderboard',
          style: theme.textTheme.titleLarge?.copyWith(
            color: colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        centerTitle: true,
      ),
     body: StreamBuilder<QuerySnapshot>(
  stream: FirebaseFirestore.instance
      .collection('users')
      .orderBy('streak', descending: true)
      .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

          final allUsers = snapshot.data!.docs;
          final currentUser = FirebaseAuth.instance.currentUser;
          final currentUserIndex = allUsers.indexWhere((doc) => doc.id == currentUser?.uid);

          final topUsers = allUsers.take(20).toList();

          return ListView(
            children: [
              if (currentUserIndex != -1)
                Container(
                  padding: EdgeInsets.all(16),
                  color: colorScheme.surfaceContainerHighest ?? Colors.black87,
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundImage: CachedNetworkImageProvider(
                          allUsers[currentUserIndex]['profileImageUrl'] ?? 'https://via.placeholder.com/150',
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              allUsers[currentUserIndex]['username'] ?? 'You',
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colorScheme.onSurface,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  allUsers[currentUserIndex]['tierEmoji'] ?? '❓',
                                  style: TextStyle(fontSize: 16),
                                ),
                                SizedBox(width: 6),
                                Text(
                                  allUsers[currentUserIndex]['tier'] ?? '',
                                  style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                                ),
                                SizedBox(width: 12),
                                Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                                Text(
                                  '${allUsers[currentUserIndex]['streak'] ?? 0}',
                                  style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '#${currentUserIndex + 1}',
                        style: TextStyle(color: Colors.lightBlue, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ],
                  ),
                ),

              Divider(color: colorScheme.outlineVariant ?? Colors.grey[700], height: 1),

              ...topUsers.asMap().entries.map((entry) {
                final index = entry.key;
                final doc = entry.value;
                final data = doc.data() as Map<String, dynamic>;
                final uid = doc.id;

                final tier = data['tier'] ?? 'Rookie';
                final tierEmoji = data['tierEmoji'] ?? getTierEmoji(tier);
                final tierColor = getTierColor(tier);

                return GestureDetector(
                  onTap: () {
                    if (uid != currentUser?.uid) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OtherUserProfilePage(otherUserId: uid),
                        ),
                      );
                    }
                  },
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundImage: CachedNetworkImageProvider(
                        data['profileImageUrl'] ?? 'https://via.placeholder.com/150',
                      ),
                    ),
                    title: Text(
                      data['username'] ?? 'User',
                      style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
                    ),
                    subtitle: Row(
                      children: [
                        Text(tierEmoji, style: TextStyle(fontSize: 16)),
                        SizedBox(width: 6),
                        Text('$tier Tier', style: TextStyle(color: tierColor)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.local_fire_department, color: Colors.orange),
                        SizedBox(width: 4),
                        Text('${data['streak'] ?? 0}', style: TextStyle(color: Colors.orange)),
                        SizedBox(width: 10),
                        Text('#${index + 1}', style: TextStyle(color: Colors.lightBlue)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}