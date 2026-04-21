import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:social_app/screens/Challenges.dart';
import 'CreateChallenge.dart';
import 'dart:io';

class GroupDashboardScreen extends StatefulWidget {
  final String groupId;

  const GroupDashboardScreen({super.key, required this.groupId});

  @override
  _GroupDashboardScreenState createState() => _GroupDashboardScreenState();
}

class _GroupDashboardScreenState extends State<GroupDashboardScreen> {
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  bool isAdmin = false;

  Future<void> _checkInForChallenge(String challengeId, String challengeTitle, String challengeDescription) async {
    final now = DateTime.now();
    final checkinDocId = '$challengeId-${now.year}-${now.month}-${now.day}';

    final checkinRef = FirebaseFirestore.instance
        .collection('checkins')
        .doc(userId)
        .collection('challenge_checkins')
        .doc(checkinDocId);

    final alreadyCheckedIn = await checkinRef.get();
    if (alreadyCheckedIn.exists) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Already checked in today for this challenge.'),
      ));
      return;
    }

    final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
    if (pickedFile == null) return;

    File imageFile = File(pickedFile.path);
    String? caption = await _getCaption(
      challengeTitle: challengeTitle,
      challengeDescription: challengeDescription,
    );

    // Fetch user info for feed
    final userDoc = await FirebaseFirestore.instance.collection('users').doc(userId).get();
    final username = userDoc['username'] ?? 'User';
    final userImage = userDoc['profileImageUrl'] ?? '';

    final feedData = {
      'userId': userId,
      'username': username,
      'userImage': userImage,
      'groupId': widget.groupId,
      'challengeId': challengeId,
      'challengeTitle': challengeTitle,
      'timestamp': Timestamp.now(),
      'caption': caption,
      'imagePath': pickedFile.path,
    };
    // Also store the challenge in user_progress if not already present
final challengeRef = FirebaseFirestore.instance
    .collection('user_progress')
    .doc(userId)
    .collection('challenges')
    .doc(challengeId);

final challengeSnapshot = await challengeRef.get();
if (!challengeSnapshot.exists) {
  await challengeRef.set({
    'name': challengeTitle,
    'groupId': widget.groupId,
    'progress': 0,
    'joinedAt': Timestamp.now(),
  });
}


    await checkinRef.set(feedData);
    await FirebaseFirestore.instance.collection('groups').doc(widget.groupId).collection('feed').add(feedData);
    await FirebaseFirestore.instance.collection('users').doc(userId).collection('checkins').add(feedData);
    await FirebaseFirestore.instance.collection('main_feed').add(feedData);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Check-in successful!')));
  }

  Future<String?> _getCaption({
    required String challengeTitle,
    required String challengeDescription,
  }) async {
    String? caption;
    await showDialog(
      context: context,
      builder: (context) {
        TextEditingController controller = TextEditingController();
        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(challengeTitle, style: TextStyle(fontWeight: FontWeight.bold)),
              if (challengeDescription.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    challengeDescription,
                    style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                  ),
                ),
              SizedBox(height: 12),
              Text("Add Caption"),
            ],
          ),
          content: TextField(
            controller: controller,
            decoration: InputDecoration(hintText: "Say something..."),
          ),
          actions: [
            TextButton(
              onPressed: () {
                caption = controller.text;
                Navigator.pop(context);
              },
              child: Text("Submit"),
            )
          ],
        );
      },
    );
    return caption;
  }

  @override
  void initState() {
    super.initState();
    _checkIfAdmin();
  }

  Future<void> _checkIfAdmin() async {
    final doc = await FirebaseFirestore.instance.collection('groups').doc(widget.groupId).get();
    if (doc.exists && doc['adminId'] == userId) {
      setState(() {
        isAdmin = true;
      });
    }
  }

  Future<void> _deleteGroup() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Group'),
        content: Text('Are you sure you want to delete this group? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance.collection('groups').doc(widget.groupId).delete();
      Navigator.pop(context);
    }
  }

  Future<void> _deleteChallenge(String challengeId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Challenge'),
        content: Text('Are you sure you want to delete this challenge? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.groupId)
          .collection('challenges')
          .doc(challengeId)
          .delete();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Challenge deleted.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final groupRef = FirebaseFirestore.instance.collection('groups').doc(widget.groupId);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Group Dashboard', style: theme.textTheme.titleLarge?.copyWith(color: colorScheme.onSurface)),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      floatingActionButton: isAdmin
          ? Padding(
              padding: const EdgeInsets.only(bottom: 32.0),
              child: FloatingActionButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CreateChallengeScreen(groupId: widget.groupId),
                    ),
                  );
                },
                backgroundColor: Colors.lightBlueAccent,
                tooltip: 'Create Challenge',
                child: Icon(Icons.add, color: Colors.white),
              ),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      body: FutureBuilder<DocumentSnapshot>(
        future: groupRef.get(),
        builder: (context, groupSnapshot) {
          if (!groupSnapshot.hasData) return Center(child: CircularProgressIndicator());

          final groupData = groupSnapshot.data!.data() as Map<String, dynamic>;
          final groupName = groupData['name'] ?? 'Group';
          final groupGoal = groupData['goal'] ?? '';

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colorScheme.surface,
                      backgroundImage: NetworkImage(groupData['profilePicture'] ?? 'https://via.placeholder.com/100'),
                      radius: 30,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(groupName, style: theme.textTheme.titleLarge?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          )),
                          Text('Goal: $groupGoal', style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(0.7),
                          )),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 20),
                // --- Challenges List ---
                StreamBuilder<QuerySnapshot>(
                  stream: groupRef.collection('challenges').snapshots(),
                  builder: (context, challengeSnapshot) {
                    if (!challengeSnapshot.hasData) return CircularProgressIndicator();

                    final challenges = challengeSnapshot.data!.docs;

                    return Column(
                      children: challenges.map((challengeDoc) {
                        final challengeData = challengeDoc.data() as Map<String, dynamic>;
                        final challengeId = challengeDoc.id;
                        final challengeTitle = challengeData['title'] ?? 'Challenge';
                        final challengeDescription = challengeData['description'] ?? '';

                        return Card(
                          color: colorScheme.surface,
                          margin: EdgeInsets.symmetric(vertical: 8),
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Stack(
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            challengeTitle,
                                            style: theme.textTheme.titleMedium?.copyWith(
                                              color: colorScheme.onSurface,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        if (isAdmin)
                                          IconButton(
                                            icon: Icon(Icons.close, color: Colors.redAccent, size: 20),
                                            tooltip: 'Delete Challenge',
                                            onPressed: () => _deleteChallenge(challengeId),
                                          ),
                                      ],
                                    ),
                                    if (challengeDescription.isNotEmpty) ...[
                                      SizedBox(height: 4),
                                      Text(
                                        challengeDescription,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          color: colorScheme.onSurface.withOpacity(0.8),
                                        ),
                                      ),
                                    ],
                                    SizedBox(height: 10),
                                    // Group Progress Bar (real-time)
                                    StreamBuilder<DocumentSnapshot>(
                                      stream: groupRef.collection('challenges').doc(challengeId).snapshots(),
                                      builder: (context, snapshot) {
                                        double groupProgress = 0.0;
                                        if (snapshot.hasData && snapshot.data!.exists) {
                                          final data = snapshot.data!.data() as Map<String, dynamic>?;
                                          groupProgress = ((data?['progress'] ?? 0) / 100.0);
                                        }
                                        return _buildProgressBar(theme, colorScheme, "Challenge Progress", groupProgress);
                                      },
                                    ),
                                    // User Progress Bar (real-time)
                                    StreamBuilder<DocumentSnapshot>(
                                      stream: FirebaseFirestore.instance
                                          .collection('user_progress')
                                          .doc(userId)
                                          .collection('challenge_progress')
                                          .doc(challengeId)
                                          .snapshots(),
                                      builder: (context, userSnapshot) {
                                        double userProgress = 0.0;
                                        if (userSnapshot.hasData && userSnapshot.data!.exists) {
                                          final data = userSnapshot.data!.data() as Map<String, dynamic>?;
                                          userProgress = ((data?['progress'] ?? 0) / 100.0);
                                        }
                                        return _buildProgressBar(theme, colorScheme, "Your Progress", userProgress);
                                      },
                                    ),
                                    Center(
                                      child: ElevatedButton(
                                        onPressed: () => _checkInForChallenge(
                                          challengeId,
                                          challengeTitle,
                                          challengeDescription,
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          backgroundColor: Colors.lightBlueAccent,
                                        ),
                                        child: Text("Check in for Today"),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
                SizedBox(height: 32),
                // --- Check-in Feed ---
                Text(
                  "Recent Check-ins",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                StreamBuilder<QuerySnapshot>(
                  stream: groupRef.collection('feed').orderBy('timestamp', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
                    final checkins = snapshot.data!.docs;
                    if (checkins.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: Text('No check-ins yet.', style: theme.textTheme.bodyMedium),
                      );
                    }
                    return ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: checkins.length,
                      itemBuilder: (context, index) {
                        final data = checkins[index].data() as Map<String, dynamic>;
                        return Card(
                          color: colorScheme.surfaceContainerHighest,
                          margin: EdgeInsets.symmetric(vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundImage: data['userImage'] != null && data['userImage'] != ''
                                  ? NetworkImage(data['userImage'])
                                  : AssetImage('assets/profile_picture.png') as ImageProvider,
                            ),
                            title: Text('${data['username'] ?? 'User'} checked in!', style: theme.textTheme.bodyLarge),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (data['caption'] != null && data['caption'] != '')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2.0),
                                    child: Text(data['caption'], style: theme.textTheme.bodyMedium),
                                  ),
                                if (data['imagePath'] != null && data['imagePath'] != '')
                                  Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Image.file(File(data['imagePath']), height: 80),
                                  ),
                              ],
                            ),
                            trailing: data['challengeTitle'] != null
                                ? Text(data['challengeTitle'], style: theme.textTheme.bodySmall?.copyWith(color: Colors.lightBlue))
                                : null,
                          ),
                        );
                      },
                    );
                  },
                ),
                if (isAdmin) ...[
                  SizedBox(height: 32),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _deleteGroup,
                      icon: Icon(Icons.delete, color: Colors.white),
                      label: Text("Delete Group", style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        textStyle: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme, ColorScheme colorScheme, String label, double progress) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label - ${(progress * 100).toInt()}%',
            style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface)),
        SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: colorScheme.surface.withOpacity(0.5),
            color: Colors.lightBlueAccent,
          ),
        ),
        SizedBox(height: 16),
      ],
    );
  }
}
