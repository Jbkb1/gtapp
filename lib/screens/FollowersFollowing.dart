import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FollowersFollowingScreen extends StatefulWidget {
  final String userId;
  final String type; // 'followers' or 'following'

  const FollowersFollowingScreen({super.key, required this.userId, required this.type});

  @override
  _FollowersFollowingScreenState createState() => _FollowersFollowingScreenState();
}

class _FollowersFollowingScreenState extends State<FollowersFollowingScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildUserList(String collection) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(widget.userId)
          .collection(collection)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());
        final users = snapshot.data!.docs;

        if (users.isEmpty) {
          return Center(child: Text("No users", style: TextStyle(color: Colors.white)));
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final data = users[index].data() as Map<String, dynamic>;
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: data['profileImageUrl'] != null
                    ? NetworkImage(data['profileImageUrl'])
                    : AssetImage('assets/default_user.png') as ImageProvider,
              ),
              title: Text(data['username'] ?? '', style: TextStyle(color: Colors.white)),
              subtitle: Text(data['bio'] ?? '', style: TextStyle(color: Colors.grey)),
              onTap: () {
                // TODO: Navigate to the user's profile page
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        //title: Text('Connections'),
        backgroundColor: Colors.black,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.blue,
          labelColor: Colors.blue,
          tabs: [
            Tab(text: 'Followers'),
            Tab(text: 'Following'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUserList('followers'),
          _buildUserList('following'),
        ],
      ),
    );
  }
}
