import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  bool _loading = true;
  String _firstName = '';
  Map<String, dynamic>? _activeChallenge;
  bool _hasCheckedInToday = false;
  Map<String, dynamic> _stats = {
    'totalSteps': 0,
    'totalMiles': 0.0,
    'streakDays': 0,
    'badges': 0,
  };
  List<Map<String, dynamic>> _recentBadges = [];
  List<Map<String, dynamic>> _groups = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      // Fetch profile
      final profileDoc = await _firestore.collection('profiles').doc(user.uid).get();
      if (profileDoc.exists) {
        setState(() {
          _firstName = profileDoc.data()?['first_name'] ?? '';
        });
      }

      // Fetch active challenge
      final challengeQuery = await _firestore
          .collection('challenge_participants')
          .where('user_id', isEqualTo: user.uid)
          .where('status', isEqualTo: 'approved')
          .limit(1)
          .get();

      if (challengeQuery.docs.isNotEmpty) {
        final participantData = challengeQuery.docs.first.data();
        final challengeDoc = await _firestore
            .collection('challenges')
            .doc(participantData['challenge_id'])
            .get();

        if (challengeDoc.exists) {
          setState(() {
            _activeChallenge = {
              'id': challengeDoc.id,
              ...challengeDoc.data()!,
            };
          });

          // Check today's check-in
          final today = DateTime.now();
          final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
          
          final checkinQuery = await _firestore
              .collection('daily_checkins')
              .where('user_id', isEqualTo: user.uid)
              .where('challenge_id', isEqualTo: challengeDoc.id)
              .where('checkin_date', isEqualTo: todayStr)
              .limit(1)
              .get();

          setState(() {
            _hasCheckedInToday = checkinQuery.docs.isNotEmpty;
          });

          // Fetch stats
          final checkinsQuery = await _firestore
              .collection('daily_checkins')
              .where('user_id', isEqualTo: user.uid)
              .get();

          int totalSteps = 0;
          for (var doc in checkinsQuery.docs) {
            totalSteps += (doc.data()['steps'] ?? 0) as int;
          }

          setState(() {
            _stats = {
              'totalSteps': totalSteps,
              'totalMiles': totalSteps * 0.0005,
              'streakDays': checkinsQuery.docs.length,
              'badges': 0,
            };
          });

          // Fetch badges
          final badgesQuery = await _firestore
              .collection('badge_history')
              .where('user_id', isEqualTo: user.uid)
              .orderBy('created_at', descending: true)
              .limit(3)
              .get();

          setState(() {
            _recentBadges = badgesQuery.docs.map((doc) => {
              'id': doc.id,
              ...doc.data(),
            }).toList();
            _stats['badges'] = badgesQuery.docs.length;
          });

          // Fetch groups
          final groupsQuery = await _firestore
              .collection('group_members')
              .where('user_id', isEqualTo: user.uid)
              .limit(3)
              .get();

          setState(() {
            _groups = groupsQuery.docs.map((doc) => {
              'id': doc.id,
              ...doc.data(),
            }).toList();
          });
        }
      }
    } catch (e) {
      print('Error loading dashboard: $e');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Image.asset(
          'assets/images/logoNB(B).png',
          height: 40,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.black),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: CircleAvatar(
              backgroundColor: Colors.blue[300],
              child: Text(
                _firstName.isNotEmpty ? _firstName[0].toUpperCase() : 'U',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, ${_firstName.isNotEmpty ? _firstName : 'there'}! 👋',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Track your progress and stay motivated',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.light_mode_outlined),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Stats Cards
              if (_activeChallenge != null) ...[
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Total Steps',
                        value: _stats['totalSteps'].toString(),
                        subtitle: '${_stats['totalMiles'].toStringAsFixed(1)} miles',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Streak',
                        value: _stats['streakDays'].toString(),
                        subtitle: 'days active',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        title: 'Badges Earned',
                        value: _recentBadges.length.toString(),
                        subtitle: 'achievements',
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        title: 'Groups',
                        value: _groups.length.toString(),
                        subtitle: 'joined',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // Main Content
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Column
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        // Check-in Card
                        if (_activeChallenge != null && !_hasCheckedInToday)
                          _CheckInCard(
                            challenge: _activeChallenge!,
                            onCheckIn: () {
                              setState(() {
                                _hasCheckedInToday = true;
                              });
                            },
                          ),
                        
                        if (_activeChallenge != null && _hasCheckedInToday)
                          _CheckedInCard(challengeId: _activeChallenge!['id']),

                        const SizedBox(height: 16),

                        // Active Challenge Card
                        _ActiveChallengeCard(challenge: _activeChallenge),

                        const SizedBox(height: 16),

                        // Recent Badges
                        if (_recentBadges.isNotEmpty)
                          _RecentBadgesCard(badges: _recentBadges),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Sidebar
                  Expanded(
                    flex: 1,
                    child: Column(
                      children: [
                        _QuickActionsCard(),
                        const SizedBox(height: 16),
                        if (_groups.isNotEmpty)
                          _MyGroupsCard(groups: _groups),
                        const SizedBox(height: 16),
                        _HelpCard(),
                      ],
                    ),
                  ),
                ],
              ),

              // Empty State
              if (_activeChallenge == null)
                _EmptyStateCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;

  const _StatCard({
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  final Map<String, dynamic> challenge;
  final VoidCallback onCheckIn;

  const _CheckInCard({required this.challenge, required this.onCheckIn});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.blue[700]!, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Daily Check-In',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Log your ${challenge['metric_unit_plural'] ?? 'steps'} for today',
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Steps',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCheckIn,
                child: const Text('Check In'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CheckedInCard extends StatelessWidget {
  final String challengeId;

  const _CheckedInCard({required this.challengeId});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.green, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text(
                  '✅ Checked In Today!',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Great job staying consistent!',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text(
              "You've logged your steps for today. Keep up the great work!",
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/progress');
              },
              child: const Text('View Progress'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveChallengeCard extends StatelessWidget {
  final Map<String, dynamic>? challenge;

  const _ActiveChallengeCard({this.challenge});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.emoji_events, color: Colors.blue[700]),
                const SizedBox(width: 8),
                const Text(
                  'Active Challenge',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (challenge != null) ...[
              Text(
                challenge!['title'] ?? '',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Text(
                'Track your ${challenge!['metric_unit_plural'] ?? 'steps'} and compete with others',
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/challenge-detail', arguments: challenge!['id']);
                    },
                    child: const Text('View Details'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.group, size: 16),
                    label: const Text('Groups'),
                  ),
                ],
              ),
            ] else ...[
              Center(
                child: Column(
                  children: [
                    Icon(Icons.track_changes, size: 48, color: Colors.grey[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Join a challenge to start tracking your fitness journey and competing with friends!',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/challenges');
                      },
                      child: const Text('Browse Challenges'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecentBadgesCard extends StatelessWidget {
  final List<Map<String, dynamic>> badges;

  const _RecentBadgesCard({required this.badges});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.military_tech, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    const Text(
                      'Recent Badges',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/badges');
                  },
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...badges.map((badge) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey[300]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.military_tech, size: 32, color: Colors.blue[700]),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          badge['title'] ?? 'Achievement',
                          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        Text(
                          '${badge['metric_value']} ${badge['metric_type']}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'New',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _ActionButton(
              icon: Icons.trending_up,
              label: 'View Leaderboard',
              onPressed: () {},
            ),
            _ActionButton(
              icon: Icons.show_chart,
              label: 'My Progress',
              onPressed: () {},
            ),
            _ActionButton(
              icon: Icons.military_tech,
              label: 'My Badges',
              onPressed: () {},
            ),
            _ActionButton(
              icon: Icons.person,
              label: 'Edit Profile',
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.all(12),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18),
            const SizedBox(width: 12),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _MyGroupsCard extends StatelessWidget {
  final List<Map<String, dynamic>> groups;

  const _MyGroupsCard({required this.groups});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.group),
                SizedBox(width: 8),
                Text(
                  'My Groups',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...groups.map((group) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.all(12),
                ),
                child: Text(group['name'] ?? 'Group'),
              ),
            )),
          ],
        ),
      ),
    );
  }
}

class _HelpCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey[100],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Need Help?',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check out our FAQ or contact support for assistance.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('View Settings'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey[300]!, style: BorderStyle.solid),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.emoji_events, size: 32, color: Colors.blue[700]),
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to GroupThnk!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Start your fitness journey by joining a challenge',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 16),
            Text(
              'Challenges help you stay motivated, compete with friends, and earn badges for your achievements.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/challenges');
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text('Explore Challenges'),
            ),
          ],
        ),
      ),
    );
  }
}