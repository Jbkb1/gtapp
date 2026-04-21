import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:path/path.dart' as path;

class StoryUploadScreen extends StatefulWidget {
  const StoryUploadScreen({super.key});

  @override
  _StoryUploadScreenState createState() => _StoryUploadScreenState();
}

class _StoryUploadScreenState extends State<StoryUploadScreen> {
  File? _mediaFile;
  String? _mediaType; // 'image' or 'video'
  bool _isUploading = false;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _launchCamera();
  }

  Future<void> _launchCamera() async {
    final pickedMedia = await _picker.pickVideo(
      source: ImageSource.camera,
      maxDuration: Duration(seconds: 15), // Short video duration
      preferredCameraDevice: CameraDevice.front,
    );

    if (pickedMedia == null) {
      Navigator.pop(context); // User canceled
      return;
    }

    final file = File(pickedMedia.path);
    final isVideo = pickedMedia.path.endsWith('.mp4') || pickedMedia.mimeType?.contains('video') == true;

    setState(() {
      _mediaFile = file;
      _mediaType = isVideo ? 'video' : 'image';
    });
  }

  Future<void> _uploadStory() async {
    if (_mediaFile == null || _mediaType == null) return;

    setState(() => _isUploading = true);

    final uid = FirebaseAuth.instance.currentUser!.uid;
    final fileName = path.basename(_mediaFile!.path);
    final storageRef = FirebaseStorage.instance.ref().child('stories/$uid/$fileName');

    try {
      await storageRef.putFile(_mediaFile!);
      final downloadUrl = await storageRef.getDownloadURL();

      await FirebaseFirestore.instance
          .collection('stories')
          .doc(uid)
          .collection('userStories')
          .add({
        'url': downloadUrl,
        'type': _mediaType,
        'timestamp': Timestamp.now(),
      });

      Navigator.pop(context); // Return to feed
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed.')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Preview Story', style: TextStyle(color: Colors.lightBlue)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: _mediaFile == null
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Expanded(
                    child: _mediaType == 'image'
                        ? Image.file(_mediaFile!, fit: BoxFit.contain)
                        : Icon(Icons.videocam, color: Colors.white, size: 120),
                  ),
                  if (!_isUploading)
                    ElevatedButton.icon(
                      onPressed: _uploadStory,
                      icon: Icon(Icons.upload),
                      label: Text('Upload Story'),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlue),
                    )
                  else
                    CircularProgressIndicator(color: Colors.lightBlue),
                ],
              ),
            ),
    );
  }
}
