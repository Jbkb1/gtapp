import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:video_player/video_player.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_app/firebaseService.dart';

class MakeAPostPage extends StatefulWidget {
  const MakeAPostPage({super.key});

  @override
  _MakeAPostPageState createState() => _MakeAPostPageState();
}

class _MakeAPostPageState extends State<MakeAPostPage> {
  CameraController? _cameraController;
  List<CameraDescription>? cameras;
  int selectedCameraIndex = 0;
  XFile? _selectedMedia;
  VideoPlayerController? _videoController;
  bool isVideo = false;
  bool isPublic = true;
  bool isStory = false;
  bool isRecording = false;
  final _captionController = TextEditingController();
  final FirebaseService _firebaseService = FirebaseService();

  // 🔥 Challenge selection
  String? selectedChallengeId;
  String? selectedChallengeName;
  List<Map<String, dynamic>> availableChallenges = [];

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _fetchAvailableChallenges(); // 🔥 Fetch challenges
  }

  Future<void> _initializeCamera() async {
    cameras = await availableCameras();
    _cameraController = CameraController(cameras![selectedCameraIndex], ResolutionPreset.high);
    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _flipCamera() async {
    if (cameras == null || cameras!.length < 2) return;
    selectedCameraIndex = (selectedCameraIndex + 1) % cameras!.length;
    await _cameraController?.dispose();
    _cameraController = CameraController(cameras![selectedCameraIndex], ResolutionPreset.high);
    await _cameraController!.initialize();
    if (mounted) setState(() {});
  }

  Future<void> _fetchAvailableChallenges() async {
    final userId = FirebaseAuth.instance.currentUser?.uid ?? "";
    final snapshot = await FirebaseFirestore.instance
        .collection('user_progress')
        .doc(userId)
        .collection('challenges')
        .get();
    setState(() {
      availableChallenges = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': data['name'] ?? 'Unnamed Challenge',
        };
      }).toList();
    });
  }

  Future<void> _captureMedia() async {
    XFile photo = await _cameraController!.takePicture();
    _handleMedia(photo, false);
  }

  Future<void> _startVideoRecording() async {
    await _cameraController!.startVideoRecording();
    setState(() {
      isRecording = true;
    });
  }

  Future<void> _stopVideoRecording() async {
    XFile video = await _cameraController!.stopVideoRecording();
    setState(() {
      isRecording = false;
    });
    _handleMedia(video, true);
  }

  void _handleMedia(XFile media, bool video) {
    setState(() {
      _selectedMedia = media;
      isVideo = video;
      if (video) {
        _videoController = VideoPlayerController.file(File(media.path))
          ..initialize().then((_) {
            setState(() {});
            _videoController!.play();
          });
      }
    });
  }

  Future<void> _pickFromGallery() async {
    final picker = ImagePicker();
    final media = await picker.pickImage(source: ImageSource.gallery)
        ?? await picker.pickVideo(source: ImageSource.gallery);
    if (media != null) {
      bool isVid = media.path.endsWith('.mp4') || media.path.endsWith('.mov');
      _handleMedia(media, isVid);
    }
  }

  Future<void> _submitPost() async {
    String? mediaUrl;
    if (_selectedMedia != null) {
      final file = File(_selectedMedia!.path);
      final folder = isVideo ? 'videos' : 'images';
      mediaUrl = await _firebaseService.uploadMedia(file, folder);
    }

    if (mediaUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('No media to upload')));
      return;
    }

    // 🔥 Include challenge tag in post data
    final postData = {
      'caption': _captionController.text.trim(),
      'mediaUrl': mediaUrl,
      'isPublic': isPublic,
      'isStory': isStory,
      'timestamp': Timestamp.now(),
      'userId': FirebaseAuth.instance.currentUser?.uid,
      'challengeId': selectedChallengeId,
      'challengeName': selectedChallengeName,
    };

    await FirebaseFirestore.instance.collection('posts').add(postData);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Post uploaded!')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _selectedMedia == null
          ? Stack(
              children: [
                _cameraController == null || !_cameraController!.value.isInitialized
                    ? Center(child: CircularProgressIndicator())
                    : CameraPreview(_cameraController!),
                Positioned(
                  bottom: 20,
                  left: 20,
                  right: 20,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      FloatingActionButton(
                        heroTag: 'gallery',
                        backgroundColor: Colors.black,
                        onPressed: _pickFromGallery,
                        child: Icon(Icons.photo_library, color: Colors.white),
                      ),
                      GestureDetector(
                        onLongPressStart: (_) => _startVideoRecording(),
                        onLongPressEnd: (_) => _stopVideoRecording(),
                        onTap: _captureMedia,
                        child: CircleAvatar(
                          radius: 35,
                          backgroundColor: isRecording ? Colors.red : Colors.white,
                          child: isRecording ? Icon(Icons.videocam, color: Colors.white) : null,
                        ),
                      ),
                      FloatingActionButton(
                        heroTag: 'flip',
                        backgroundColor: Colors.black,
                        onPressed: _flipCamera,
                        child: Icon(Icons.flip_camera_android, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ],
            )
          : Padding(
              padding: EdgeInsets.all(16),
              child: ListView(
                children: [
                  isVideo
                      ? AspectRatio(
                          aspectRatio: _videoController!.value.aspectRatio,
                          child: VideoPlayer(_videoController!),
                        )
                      : Image.file(File(_selectedMedia!.path)),
                  SizedBox(height: 10),
                  TextField(
                    controller: _captionController,
                    maxLines: 2,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: "Add a caption...",
                      hintStyle: TextStyle(color: Colors.grey),
                      filled: true,
                      fillColor: Colors.grey[800],
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                  SwitchListTile(
                    title: Text("Make Public", style: TextStyle(color: Colors.white)),
                    value: isPublic,
                    onChanged: (val) => setState(() => isPublic = val),
                  ),
                  SwitchListTile(
                    title: Text("Post as Story", style: TextStyle(color: Colors.white)),
                    value: isStory,
                    onChanged: (val) => setState(() => isStory = val),
                  ),
                  if (availableChallenges.isNotEmpty)
                    DropdownButtonFormField<String>(
                      dropdownColor: Colors.grey[900],
                      value: selectedChallengeId,
                      items: availableChallenges.map((challenge) {
                        return DropdownMenuItem<String>(
                          value: challenge['id'],
                          child: Text(
                            challenge['name'],
                            style: TextStyle(color: Colors.white),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          selectedChallengeId = val;
                          selectedChallengeName = availableChallenges.firstWhere((c) => c['id'] == val)['name'];
                        });
                      },
                      decoration: InputDecoration(
                        labelText: 'Select Challenge (Optional)',
                        labelStyle: TextStyle(color: Colors.white),
                        filled: true,
                        fillColor: Colors.grey[800],
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: _submitPost,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      padding: EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text('Post', style: TextStyle(fontSize: 18)),
                  ),
                  TextButton(
                    onPressed: () => setState(() => _selectedMedia = null),
                    child: Text('Retake / Select New', style: TextStyle(color: Colors.grey)),
                  ),
                ],
              ),
            ),
    );
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }
}
