import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_app/screens/CreateGroupScreen.dart';
import 'package:social_app/screens/GroupDashboard.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  _GroupsPageState createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late String userId;

  @override
  void initState() {
    super.initState();
    userId = _auth.currentUser?.uid ?? "";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue), // keep blue for icons if you want
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => CreateGroupScreen(onGroupCreated: _refreshGroups)),
              );
            },
            icon: Icon(Icons.add, color: Colors.lightBlue), // keep blue for icon
            label: Text('Create Group', style: TextStyle(color: Colors.lightBlue)), // keep blue for label
            style: TextButton.styleFrom(
              foregroundColor: colorScheme.onPrimary,
              padding: EdgeInsets.symmetric(horizontal: 12),
            ),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: _firestore
            .collection('groups')
            .where('members', arrayContains: userId)
            .snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (!snapshot.hasData) return Center(child: CircularProgressIndicator(color: Colors.lightBlue));
          if (snapshot.data!.docs.isEmpty) {
            return Center(child: Text('You are not part of any groups yet.', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))));
          }
          return ListView.builder(
            padding: EdgeInsets.all(10),
            itemCount: snapshot.data!.docs.length,
            itemBuilder: (context, index) {
              var group = snapshot.data!.docs[index];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GroupDashboardScreen(groupId: group.id),
                    ),
                  );
                },
                child: _buildGroupTile(group, theme, colorScheme),
              );
            },
          );
        },
      ),
    );
  }

  void _refreshGroups() {
    setState(() {}); // force widget to refresh after group creation
  }

  Widget _buildGroupTile(DocumentSnapshot group, ThemeData theme, ColorScheme colorScheme) {
    String groupName = group['name'];
    String groupImage = group['profilePicture'] ?? 'assets/default_group.png';

    return FutureBuilder<DocumentSnapshot>(
      future: _firestore
          .collection('user_progress')
          .doc(userId)
          .collection('group_progress')
          .doc(group.id)
          .get(),
      builder: (context, AsyncSnapshot<DocumentSnapshot> progressSnapshot) {
        double progress = 0.0;
        if (progressSnapshot.hasData && progressSnapshot.data!.exists) {
          final data = progressSnapshot.data!.data() as Map<String, dynamic>?;
          if (data != null && data.containsKey('progress') && data['progress'] != null) {
            progress = (data['progress'] as num).toDouble() / 100.0;
          }
        }

        return Container(
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: colorScheme.shadow.withOpacity(0.2), blurRadius: 5, offset: Offset(2, 2))],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundImage: groupImage.startsWith('http')
                    ? NetworkImage(groupImage)
                    : AssetImage(groupImage) as ImageProvider,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(groupName, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                    SizedBox(height: 5),
                    if (progress > 0.0) _buildProgressBar(progress, colorScheme),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildProgressBar(double progress, ColorScheme colorScheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${(progress * 100).toInt()}% Completed', style: TextStyle(color: colorScheme.onSurface.withOpacity(0.7), fontSize: 14)),
        SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: colorScheme.surface.withOpacity(0.5),
            color: Colors.lightBlue, // keep blue for progress bar
            minHeight: 8,
          ),
        ),
      ],
    );
  }
}
