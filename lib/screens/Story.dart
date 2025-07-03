import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:video_player/video_player.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';

class StoryScreen extends StatefulWidget {
  final String userId;
  const StoryScreen({required this.userId});

  @override
  _StoryScreenState createState() => _StoryScreenState();
}

class _StoryScreenState extends State<StoryScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  List<Map<String, dynamic>> _stories = [];
  List<String> _storyDocIds = [];
  VideoPlayerController? _videoController;
  Timer? _progressTimer;
  double _progress = 0.0;
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fetchStories();
  }

  Future<void> _fetchStories() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('stories')
        .doc(widget.userId)
        .collection('userStories')
        .orderBy('timestamp')
        .get();

    final now = Timestamp.now();
    final validStories = snapshot.docs.where((doc) {
      final timestamp = doc['timestamp'] as Timestamp;
      return now.seconds - timestamp.seconds < 86400;
    }).toList();

    setState(() {
      _stories = validStories.map((doc) => doc.data() as Map<String, dynamic>).toList();
      _storyDocIds = validStories.map((doc) => doc.id).toList();
    });

    if (_stories.isNotEmpty) _loadStory(0);
  }

  void _loadStory(int index) async {
    _progressTimer?.cancel();
    _progress = 0.0;

    final storyRef = FirebaseFirestore.instance
        .collection('stories')
        .doc(widget.userId)
        .collection('userStories')
        .doc(_storyDocIds[index]);

    await storyRef.update({
      'views': FieldValue.arrayUnion([currentUserId])
    });

    if (_stories[index]['type'] == 'video') {
      _videoController = VideoPlayerController.network(_stories[index]['url'])
        ..initialize().then((_) {
          setState(() {});
          _videoController!.play();
          _startProgress(_videoController!.value.duration.inSeconds.toDouble());
        });
    } else {
      _videoController?.dispose();
      _videoController = null;
      _startProgress(5.0);
    }
  }

  void _startProgress(double duration) {
    _progressTimer = Timer.periodic(Duration(milliseconds: 50), (timer) {
      if (_progress >= 1.0) {
        timer.cancel();
        _nextStory();
      } else {
        setState(() {
          _progress += 0.05 / duration;
        });
      }
    });
  }

  void _nextStory() {
    if (_currentIndex < _stories.length - 1) {
      setState(() {
        _currentIndex++;
        _pageController.nextPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
        _loadStory(_currentIndex);
      });
    } else {
      Navigator.pop(context);
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _pageController.previousPage(duration: Duration(milliseconds: 300), curve: Curves.easeInOut);
        _loadStory(_currentIndex);
      });
    }
  }

  void _saveToHighlights(Map<String, dynamic> storyData) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(currentUserId)
        .collection('highlights')
        .add(storyData);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saved to highlights!')),
    );
  }

  void _showViewersList() async {
    final storyId = _storyDocIds[_currentIndex];
    final storyDoc = await FirebaseFirestore.instance
        .collection('stories')
        .doc(widget.userId)
        .collection('userStories')
        .doc(storyId)
        .get();

    final views = List<String>.from(storyDoc['views'] ?? []);

    if (views.isEmpty) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text('Viewers'),
          content: Text('No viewers yet.'),
        ),
      );
      return;
    }

    final userDocs = await Future.wait(views.map((uid) => FirebaseFirestore.instance.collection('users').doc(uid).get()));

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text('Viewers', style: TextStyle(color: Colors.lightBlue)),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: userDocs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final username = data['username'] ?? 'User';
              final profileImage = data['profileImageUrl'] ?? 'https://via.placeholder.com/150';
              return ListTile(
                leading: CircleAvatar(backgroundImage: NetworkImage(profileImage)),
                title: Text(username, style: TextStyle(color: Colors.white)),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _videoController?.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _stories.isEmpty
          ? Center(child: CircularProgressIndicator())
          : GestureDetector(
              onTapUp: (details) {
                final width = MediaQuery.of(context).size.width;
                if (details.globalPosition.dx < width / 3) {
                  _previousStory();
                } else {
                  _nextStory();
                }
              },
              child: Stack(
                children: [
                  PageView.builder(
                    controller: _pageController,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: _stories.length,
                    itemBuilder: (context, index) {
                      if (_stories[index]['type'] == 'video') {
                        return _videoController != null && _videoController!.value.isInitialized
                            ? AspectRatio(
                                aspectRatio: _videoController!.value.aspectRatio,
                                child: VideoPlayer(_videoController!),
                              )
                            : Center(child: CircularProgressIndicator());
                      } else {
                        return CachedNetworkImage(
                          imageUrl: _stories[index]['url'],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        );
                      }
                    },
                  ),
                  Positioned(
                    top: 50,
                    left: 10,
                    right: 10,
                    child: Row(
                      children: List.generate(_stories.length, (index) {
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(horizontal: 3),
                            height: 4,
                            decoration: BoxDecoration(
                              color: index == _currentIndex ? Colors.white : Colors.grey[700],
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Stack(
                              children: [
                                AnimatedContainer(
                                  duration: Duration(milliseconds: 50),
                                  width: index == _currentIndex
                                      ? MediaQuery.of(context).size.width * _progress
                                      : 0,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Colors.blueAccent,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    top: 40,
                    right: 20,
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.remove_red_eye_outlined, color: Colors.white),
                          onPressed: _showViewersList,
                        ),
                        IconButton(
                          icon: Icon(Icons.bookmark_add_outlined, color: Colors.white),
                          onPressed: () => _saveToHighlights(_stories[_currentIndex]),
                        ),
                        IconButton(
                          icon: Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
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
