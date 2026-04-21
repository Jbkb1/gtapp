import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'GroupDashboard.dart';

class GroupProfileScreen extends StatefulWidget {
  final String groupId;

  const GroupProfileScreen({super.key, required this.groupId});

  @override
  _GroupProfileScreenState createState() => _GroupProfileScreenState();
}

class _GroupProfileScreenState extends State<GroupProfileScreen> {
  bool isMember = false;
  final userId = FirebaseAuth.instance.currentUser!.uid;
  late DocumentSnapshot groupSnapshot;

  @override
  void initState() {
    super.initState();
    checkMembership();
  }

  Future<void> checkMembership() async {
    final groupDoc = await FirebaseFirestore.instance.collection('groups').doc(widget.groupId).get();
    groupSnapshot = groupDoc;
    List members = groupDoc['members'] ?? [];
    setState(() {
      isMember = members.contains(userId);
    });
  }

  Future<void> joinGroup() async {
    final groupRef = FirebaseFirestore.instance.collection('groups').doc(widget.groupId);
    final userRef = FirebaseFirestore.instance.collection('users').doc(userId);

    await groupRef.update({
      'members': FieldValue.arrayUnion([userId])
    });

    await userRef.update({
      'joinedGroups': FieldValue.arrayUnion([widget.groupId])
    });

    setState(() {
      isMember = true;
    });

    // Navigate to group dashboard after join
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => GroupDashboardScreen(groupId: widget.groupId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance.collection('groups').doc(widget.groupId).get(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Scaffold(body: Center(child: CircularProgressIndicator()));

        final data = snapshot.data!.data() as Map<String, dynamic>;
        final name = data['name'] ?? 'Unnamed Group';
        final goal = data['goal'] ?? '';
        final photoUrl = data['profilePicture'] ?? 'https://via.placeholder.com/100';

        return Scaffold(
          appBar: AppBar(title: Text(name)),
          body: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                CircleAvatar(
                  backgroundImage: NetworkImage(photoUrl),
                  radius: 50,
                ),
                SizedBox(height: 20),
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 10),
                Text(goal, style: Theme.of(context).textTheme.bodyMedium),
                SizedBox(height: 20),
                isMember
                    ? ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => GroupDashboardScreen(groupId: widget.groupId),
                            ),
                          );
                        },
                        icon: Icon(Icons.group),
                        label: Text("Go to Dashboard"),
                      )
                    : ElevatedButton.icon(
                        onPressed: joinGroup,
                        icon: Icon(Icons.group_add),
                        label: Text("Join Group"),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}
