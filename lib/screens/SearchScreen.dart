import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'OtherUsersProfile.dart';
import 'GroupDashboard.dart';
import 'groupProfile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = "";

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

  void _updateSearchQuery(String value) {
    setState(() => _searchQuery = value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        title: TextField(
          cursorColor: colorScheme.primary,
          onChanged: _updateSearchQuery,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search',
            hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
            prefixIcon: Icon(Icons.search, color: colorScheme.onSurface.withOpacity(0.6)),
            filled: true,
            fillColor: colorScheme.surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: colorScheme.primary,
          labelColor: colorScheme.primary,
          unselectedLabelColor: colorScheme.onSurface.withOpacity(0.6),
          overlayColor: WidgetStateProperty.all(Colors.lightBlueAccent.withOpacity(0.1)), // <-- add this line
          tabs: [
            Tab(text: 'Groups'),
            Tab(text: 'People'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          GroupsTab(searchQuery: _searchQuery),
          PeopleTab(searchQuery: _searchQuery),
        ],
      ),
    );
  }
}

class GroupsTab extends StatefulWidget {
  final String searchQuery;
  const GroupsTab({super.key, required this.searchQuery});

  @override
  _GroupsTabState createState() => _GroupsTabState();
}

class _GroupsTabState extends State<GroupsTab> {
  List<String> userInterests = [];

  @override
  void initState() {
    super.initState();
    _loadUserInterests();
  }

  Future<void> _loadUserInterests() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
    final data = doc.data();
    if (data != null && data['interests'] != null) {
      setState(() {
        userInterests = List<String>.from(data['interests']);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Query query = FirebaseFirestore.instance.collection('groups');

    if (widget.searchQuery.isNotEmpty) {
      query = query
        .where('name', isGreaterThanOrEqualTo: widget.searchQuery)
        .where('name', isLessThanOrEqualTo: '${widget.searchQuery}\uf8ff');
    } else if (userInterests.isNotEmpty) {
      query = query.where('category', whereIn: userInterests);
    }

    return StreamBuilder<QuerySnapshot>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(child: Text("No results found", style: theme.textTheme.bodyLarge));
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return ListTile(
              title: Text(data['name'] ?? '', style: theme.textTheme.bodyLarge),
              subtitle: Text(data['category'] ?? '', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GroupProfileScreen(groupId: docs[index].id),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class PeopleTab extends StatelessWidget {
  final String searchQuery;
  const PeopleTab({super.key, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .where('username', isGreaterThanOrEqualTo: searchQuery)
          .where('username', isLessThanOrEqualTo: '$searchQuery\uf8ff')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

        final docs = snapshot.data!.docs;

        if (docs.isEmpty) {
          return Center(child: Text("No matching users", style: theme.textTheme.bodyLarge));
        }

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: data['profileImageUrl'] != null
                    ? NetworkImage(data['profileImageUrl'])
                    : AssetImage('assets/default_user.png') as ImageProvider,
              ),
              title: Text(data['username'] ?? '', style: theme.textTheme.bodyLarge),
             // subtitle: Text(data['bio'] ?? '', style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurface.withOpacity(0.6))),
              onTap: () {
                final currentUserId = FirebaseAuth.instance.currentUser?.uid;
                final tappedUserId = docs[index].id;

                if (tappedUserId != currentUserId) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => OtherUserProfilePage(otherUserId: tappedUserId),
                    ),
                  );
                }
              },
            );
          },
        );
      },
    );
  }
}
