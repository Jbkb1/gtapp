import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:social_app/firebaseService.dart';
import 'package:social_app/screens/EditProfile.dart';
import 'FollowersFollowing.dart'; 
import 'GroupDashboard.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String userId = FirebaseAuth.instance.currentUser?.uid ?? "";
  String username = 'User';
  int streak = 0;
  int followersCount = 0;
  int followingCount = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadUserData();
    _calculateStreak();
    _listenToFollowCounts();
  }

  Future<void> _loadUserData() async {
    final userDoc = await _firestore.collection('users').doc(userId).get();
    setState(() {
      username = userDoc.data()?['username'] ?? 'User';
    });
  }

  void _calculateStreak() async {
    final firebaseService = FirebaseService();
    final result = await firebaseService.calculateStreak(userId);
    setState(() => streak = result);
  }

  void _listenToFollowCounts() {
    _firestore.collection('users').doc(userId).collection('followers').snapshots().listen((snapshot) {
      setState(() => followersCount = snapshot.docs.length);
    });

    _firestore.collection('users').doc(userId).collection('following').snapshots().listen((snapshot) {
      setState(() => followingCount = snapshot.docs.length);
    });
  }

  void _navigateToFollowScreen(String type) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FollowersFollowingScreen(userId: userId, type: type),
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
        automaticallyImplyLeading: false,
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Column(
              children: [
                SizedBox(height: 20),
                // --- Profile Picture and rest of your widgets ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: AssetImage('assets/profile_picture.png'),
                  ),
                ),
                Text(
                  username,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.local_fire_department, color: Colors.orange, size: 18),
                    SizedBox(width: 4),
                    Text('$streak-day streak', style: TextStyle(color: Colors.orange, fontSize: 14)),
                  ],
                ),
                SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: () => _navigateToFollowScreen('followers'),
                      child: Column(
                        children: [
                          Text('$followersCount', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                          Text('Followers', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
                        ],
                      ),
                    ),
                    SizedBox(width: 40),
                    GestureDetector(
                      onTap: () => _navigateToFollowScreen('following'),
                      child: Column(
                        children: [
                          Text('$followingCount', style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
                          Text('Following', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                TabBar(
                  controller: _tabController,
                  indicatorColor: Colors.lightBlue, // keep blue accent
                  labelColor: Colors.lightBlue, // keep blue accent
                  unselectedLabelColor: colorScheme.onSurface.withOpacity(0.6),
                  tabs: [
                    Tab(text: 'Check-Ins'),
                    Tab(text: 'Challenges'),
                    Tab(text: 'Badges'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildPostsTab(theme, colorScheme),
                      _buildChallengesTab(theme, colorScheme),
                      _buildBadgesTab(theme, colorScheme),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Edit Profile button in the top right
          Positioned(
            top: 0,
            right: 16,
            child: SizedBox(
              width: 120,
              height: 32,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: Icon(Icons.edit, color: colorScheme.onSurface, size: 18),
                label: Text(
                  "Edit Profile",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => EditProfilePage()));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostsTab(ThemeData theme, ColorScheme colorScheme) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('posts')
          .where('userId', isEqualTo: userId)
          .orderBy('timestamp', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final post = docs[index].data() as Map<String, dynamic>;
            final isPublic = post['isPublic'] ?? true;
            final isCurrentUser = userId == FirebaseAuth.instance.currentUser!.uid;

            if (!isPublic && !isCurrentUser) return SizedBox();

            final caption = post['caption'] ?? '';
            final mediaUrl = post['mediaUrl'] ?? '';
            final challenge = post['challengeName'] ?? '';
            final group = post['groupName'] ?? '';

            return Card(
              color: colorScheme.surface,
              margin: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (caption.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(caption, style: theme.textTheme.bodyLarge),
                    ),
                  if (mediaUrl.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(mediaUrl),
                    ),
                  if (challenge.isNotEmpty || group.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          if (group.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.blueGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Group: $group', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white, fontSize: 12)),
                            ),
                          if (challenge.isNotEmpty) SizedBox(width: 6),
                          if (challenge.isNotEmpty)
                            Container(
                              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.lightBlue,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Challenge: $challenge', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white, fontSize: 12)),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

Widget _buildChallengesTab(ThemeData theme, ColorScheme colorScheme) {
  return StreamBuilder<QuerySnapshot>(
    stream: _firestore
        .collection('users')
        .doc(userId)
        .collection('joinedChallenges')
        .snapshots(),
    builder: (context, snapshot) {
      if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

      final challenges = snapshot.data!.docs;

      return ListView.builder(
        itemCount: challenges.length,
        itemBuilder: (context, index) {
          final data = challenges[index].data() as Map<String, dynamic>;
          final name = data['title'] ?? 'Challenge';
          final groupId = data['groupId'] ?? '';
          final challengeId = challenges[index].id;
          final progress = (data['progress'] ?? 0) / 100.0;

          return ListTile(
            title: Text(name, style: theme.textTheme.bodyLarge),
            subtitle: LinearProgressIndicator(
              value: progress,
              backgroundColor: colorScheme.surface.withOpacity(0.5),
              color: Colors.lightBlue,
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GroupDashboardScreen(groupId: groupId),
                ),
              );
            },
          );
        },
      );
    },
  );
}

  Widget _buildBadgesTab(ThemeData theme, ColorScheme colorScheme) {
    return Center(
      child: Text("No badges yet.", style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface.withOpacity(0.7))),
    );
  }
}
