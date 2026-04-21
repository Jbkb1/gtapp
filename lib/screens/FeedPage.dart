import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:social_app/screens/GroupsPage.dart';
import 'ProfilePage.dart';
import 'SearchScreen.dart';
import 'CalendarScreen.dart';
import 'MakePostPage.dart';
import 'package:social_app/screens/MakePostPage.dart';
import 'NotiScreen.dart';
import 'Messages.dart';
import 'package:social_app/firebaseService.dart';
import 'SettingsScreen.dart';
import 'Leaderboard.dart';
import 'package:social_app/screens/OtherUsersProfile.dart';

class FeedPage extends StatefulWidget {
  const FeedPage({super.key});

  @override
  _FeedPageState createState() => _FeedPageState();
}

class _FeedPageState extends State<FeedPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    FeedPosts(),
    SearchScreen(),
    GroupsPage(),
    CalendarScreen(),
    ProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final logoAsset = isDark
        ? 'assets/LogoNBNW(W).png' // dark theme logo
        : 'assets/LogoNBNW(B).png'; // light theme logo

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        automaticallyImplyLeading: false,
        elevation: 0,
        title: _selectedIndex == 5
            ? null
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Image.asset(logoAsset, height: 30),
                      SizedBox(width: 10),
                      Text(
                        'THNK',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: Colors.lightBlue, // <-- Hardcoded blue
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  if (_selectedIndex == 0)
                    Row(
                      children: [
                        IconButton(
                          icon: FaIcon(FontAwesomeIcons.bolt, color: colorScheme.onSurface),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) => NotificationScreen(),
                          ),
                        ),
                        SizedBox(width: 10),
                        IconButton(
                          icon: FaIcon(FontAwesomeIcons.inbox, color: colorScheme.onSurface),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => MessagesScreen()),
                            );
                          },
                        ),
                      ],
                    ),
                  if (_selectedIndex == 4)
                    Row(
                      children: [
                        IconButton(
                          icon: FaIcon(FontAwesomeIcons.bars, color: colorScheme.onSurface),
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (context) => SettingsScreen()));
                          },
                        )
                      ],
                    ),
                ],
              ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        backgroundColor: theme.bottomNavigationBarTheme.backgroundColor ?? theme.scaffoldBackgroundColor,
        selectedItemColor: Colors.lightBlue, // <-- Hardcoded blue
        selectedIconTheme: IconThemeData(color: Colors.lightBlue), // <-- Hardcoded blue
        unselectedItemColor: theme.bottomNavigationBarTheme.unselectedItemColor ?? colorScheme.onSurface.withOpacity(0.6),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: FaIcon(FontAwesomeIcons.house), label: 'Home'),
          BottomNavigationBarItem(icon: FaIcon(FontAwesomeIcons.magnifyingGlass), label: 'Search'),
          BottomNavigationBarItem(icon: FaIcon(FontAwesomeIcons.peopleGroup), label: 'Groups'),
          BottomNavigationBarItem(icon: FaIcon(FontAwesomeIcons.calendar), label: 'Calendar'),
          BottomNavigationBarItem(icon: FaIcon(FontAwesomeIcons.user), label: 'Profile'),
        ],
      ),
    );
  }
}

class FeedPosts extends StatelessWidget {
  const FeedPosts({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Expanded(
      child: Column(
        children: [
          // 🏆 Leaderboard Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (_) => LeaderboardPage()));
                  },
                  icon: Icon(Icons.leaderboard, color: Colors.amber),
                  label: Text("Leaderboard", style: TextStyle(color: Colors.amber)),
                ),
              ],
            ),
          ),

          // 🔁 Feed Stream
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('checkins')
                  .orderBy('timestamp', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Something went wrong', style: theme.textTheme.bodyLarge));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }

                final posts = snapshot.data!.docs;
                final currentUser = FirebaseAuth.instance.currentUser;

                final filteredPosts = posts.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final isPublic = data['isPublic'] ?? true;
                  return isPublic || data['userId'] == currentUser?.uid;
                }).toList();

                return ListView.builder(
                  itemCount: filteredPosts.length,
                  itemBuilder: (context, index) {
                    final post = filteredPosts[index].data() as Map<String, dynamic>;
                    return PostCard(
                      userName: post['username'] ?? 'Unknown',
                      userImage: post['userImage'] ?? 'https://via.placeholder.com/150',
                      contentImage: post['imageUrl'] ?? post['imagePath'] ?? '', // <-- updated line
                      contentText: post['note'] ?? '',
                      likeCount: 0,
                      commentCount: 0,
                      postId: filteredPosts[index].id,
                      postOwnerId: post['userId'] ?? '',
                      challengeName: post['challengeName'],
                      groupName: post['groupName'],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class PostCard extends StatefulWidget {
  final String userName;
  final String userImage;
  final String contentImage;
  final String contentText;
  final int likeCount;
  final int commentCount;
  final String postId;
  final String postOwnerId;
  final String? challengeName;
  final String? groupName;

  const PostCard({super.key, 
    required this.userName,
    required this.userImage,
    required this.contentImage,
    required this.contentText,
    required this.likeCount,
    required this.commentCount,
    required this.postId,
    required this.postOwnerId,
    this.challengeName,
    this.groupName,
  });

  @override
  _PostCardState createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  List<String> reactions = [];

  void _addReaction(String emoji) async {
    setState(() => reactions.add(emoji));
    await FirebaseFirestore.instance
        .collection('checkins')
        .doc(widget.postId)
        .collection('reactions')
        .add({
      'emoji': emoji,
      'userId': FirebaseAuth.instance.currentUser?.uid ?? '',
      'timestamp': Timestamp.now(),
    });
  }

  void _openEmojiPicker() async {
    final emoji = await showDialog<String>(
      context: context,
      builder: (context) {
        String selectedEmoji = '';
        final theme = Theme.of(context);
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text('React with an emoji', style: theme.textTheme.titleLarge),
          content: TextField(
            autofocus: true,
            style: TextStyle(fontSize: 24, color: theme.textTheme.bodyLarge?.color),
            onChanged: (val) => selectedEmoji = val,
            decoration: InputDecoration(
              hintText: '👍🏽🔥🎯',
              hintStyle: TextStyle(color: theme.hintColor),
            ),
          ),
          actions: [
            TextButton(
              child: Text('Send', style: TextStyle(color: theme.colorScheme.primary)),
              onPressed: () => Navigator.pop(context, selectedEmoji),
            )
          ],
        );
      },
    );
    if (emoji != null && emoji.isNotEmpty) _addReaction(emoji);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      child: Card(
        color: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ListTile(
              leading: GestureDetector(
                onTap: () {
                  final currentUserId = FirebaseAuth.instance.currentUser?.uid;
                  if (widget.postOwnerId != currentUserId) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OtherUserProfilePage(otherUserId: widget.postOwnerId),
                      ),
                    );
                  }
                },
                child: CircleAvatar(
                  backgroundImage: CachedNetworkImageProvider(widget.userImage),
                ),
              ),
              title: Text(
                widget.userName,
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.challengeName != null)
                    Text(
                      'Challenge: ${widget.challengeName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary, fontSize: 12),
                    ),
                  if (widget.groupName != null)
                    Text(
                      'Group: ${widget.groupName}',
                      style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.primary, fontSize: 12),
                    ),
                  Text(
                    widget.contentText,
                    style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
                  ),
                ],
              ),
              trailing: Icon(Icons.more_vert, color: colorScheme.onSurface),
            ),
            if (reactions.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Wrap(
                  spacing: 8,
                  children: reactions.map((e) => Text(e, style: TextStyle(fontSize: 20))).toList(),
                ),
              ),
            if (widget.contentImage.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: widget.contentImage.startsWith('http')
                    ? CachedNetworkImage(imageUrl: widget.contentImage)
                    : Image.file(File(widget.contentImage)),
              ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: FaIcon(FontAwesomeIcons.solidFaceSmile, color: Colors.amber),
                    onPressed: _openEmojiPicker,
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: FaIcon(FontAwesomeIcons.comment, color: colorScheme.onSurface.withOpacity(0.7)),
                        onPressed: () {},
                      ),
                      Text('${widget.commentCount}', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: FaIcon(FontAwesomeIcons.retweet, color: colorScheme.onSurface.withOpacity(0.7)),
                        onPressed: () async {
                          final userId = FirebaseAuth.instance.currentUser?.uid ?? "";
                          final postDoc = await FirebaseFirestore.instance.collection('checkins').doc(widget.postId).get();

                          if (postDoc.exists && (postDoc.data()?['isPublic'] ?? true)) {
                            await FirebaseFirestore.instance.collection('reposts').add({
                              'userId': userId,
                              'originalPostId': widget.postId,
                              'timestamp': Timestamp.now(),
                            });

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Post reposted successfully!')),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('This post cannot be reposted.')),
                            );
                          }
                        },
                      ),
                      Text('Repost', style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
