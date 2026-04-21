import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OtherUserProfilePage extends StatefulWidget {
  final String otherUserId;

  const OtherUserProfilePage({super.key, required this.otherUserId});

  @override
  _OtherUserProfilePageState createState() => _OtherUserProfilePageState();
}

class _OtherUserProfilePageState extends State<OtherUserProfilePage> {
  bool _isFollowing = false;
  String username = '';
  String fullName = '';
  String profileImageUrl = '';
  int followers = 0;
  int following = 0;
  String bio = '';

  final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
    _checkFollowStatus();
  }

  Future<void> _loadUserInfo() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(widget.otherUserId).get();
    final userData = doc.data() ?? {};
    setState(() {
      username = userData['username'] ?? 'Unknown';
      fullName = '${userData['firstName'] ?? ''} ${userData['lastName'] ?? ''}'.trim();
      profileImageUrl = userData['profileImageUrl'] ?? '';
      bio = userData['bio'] ?? '';
    });

    final followersSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.otherUserId)
        .collection('followers')
        .get();
    final followingSnap = await FirebaseFirestore.instance
        .collection('users')
        .doc(widget.otherUserId)
        .collection('following')
        .get();

    setState(() {
      followers = followersSnap.docs.length;
      following = followingSnap.docs.length;
    });
  }

  Future<void> _checkFollowStatus() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('following')
        .doc(widget.otherUserId)
        .get();

    setState(() {
      _isFollowing = doc.exists;
    });
  }

  Future<void> _toggleFollow() async {
    final userRef = FirebaseFirestore.instance.collection('users');
    final timestamp = FieldValue.serverTimestamp();

    if (_isFollowing) {
      // Unfollow
      await userRef.doc(uid).collection('following').doc(widget.otherUserId).delete();
      await userRef.doc(widget.otherUserId).collection('followers').doc(uid).delete();
      setState(() {
        _isFollowing = false;
        followers -= 1;
      });
    } else {
      // Follow
      await userRef.doc(uid).collection('following').doc(widget.otherUserId).set({'timestamp': timestamp});
      await userRef.doc(widget.otherUserId).collection('followers').doc(uid).set({'timestamp': timestamp});
      setState(() {
        _isFollowing = true;
        followers += 1;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(username, style: theme.textTheme.titleLarge?.copyWith(color: Colors.lightBlue)),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundImage: profileImageUrl.isNotEmpty
                  ? NetworkImage(profileImageUrl)
                  : AssetImage('assets/profile_picture.png') as ImageProvider,
            ),
            SizedBox(height: 12),
            Text(
              fullName,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colorScheme.onSurface,
                fontSize: 18,
              ),
            ),
            if (bio.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                child: Text(
                  bio,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildStatBox(context, count: followers, label: 'Followers'),
                SizedBox(width: 20),
                _buildStatBox(context, count: following, label: 'Following'),
              ],
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _toggleFollow,
              style: ElevatedButton.styleFrom(
                backgroundColor: _isFollowing ? Colors.grey : Colors.lightBlue, // keep blue accent
                foregroundColor: Colors.white,
              ),
              child: Text(_isFollowing ? 'Unfollow' : 'Follow'),
            ),
            SizedBox(height: 30),
            Text(
              'User’s public posts or badges will show here...',
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.6)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(BuildContext context, {required int count, required String label}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      children: [
        Text(
          '$count',
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurface,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurface.withOpacity(0.6),
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
