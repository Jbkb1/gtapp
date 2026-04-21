import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ChallengeDetailScreen extends StatefulWidget {
  final String groupId;
  final String challengeId;

  const ChallengeDetailScreen({super.key, required this.groupId, required this.challengeId});

  @override
  _ChallengeDetailScreenState createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final TextEditingController captionController = TextEditingController();

  File? _image;
  bool _isUploading = false;

  Future<void> _pickImageAndCheckIn() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);

    if (pickedFile == null) return;

    setState(() {
      _image = File(pickedFile.path);
    });

    _showCaptionDialog();
  }

  void _showCaptionDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.black,
        title: Text("Add Caption", style: TextStyle(color: Colors.white)),
        content: TextField(
          controller: captionController,
          style: TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: "Enter a caption...",
            hintStyle: TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[900],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Cancel", style: TextStyle(color: Colors.red)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _submitCheckIn();
            },
            child: Text("Check In", style: TextStyle(color: Colors.lightBlue)),
          ),
        ],
      ),
    );
  }

  Future<void> _submitCheckIn() async {
    if (_image == null) return;

    setState(() {
      _isUploading = true;
    });

    final user = _auth.currentUser!;
    final uid = user.uid;
    final usernameSnapshot = await _firestore.collection('users').doc(uid).get();
    final username = usernameSnapshot['username'] ?? 'Unknown';
    final timestamp = Timestamp.now();

    final ref = _storage.ref().child('checkins/${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg');
    final uploadTask = ref.putFile(_image!);
    final snapshot = await uploadTask;
    final imageUrl = await snapshot.ref.getDownloadURL();

    final checkInData = {
      'userId': uid,
      'username': username,
      'caption': captionController.text.trim(),
      'imageUrl': imageUrl,
      'timestamp': timestamp,
      'challengeId': widget.challengeId,
      'groupId': widget.groupId,
    };

    // Add to checkins collection
    await _firestore.collection('checkins').add(checkInData);

    // Add to group feed
    await _firestore.collection('groups').doc(widget.groupId).collection('feed').add(checkInData);

    // Add to user profile check-ins
    await _firestore.collection('users').doc(uid).collection('checkins').add(checkInData);

    captionController.clear();
    setState(() {
      _image = null;
      _isUploading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Check-in successful')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text("Challenge Details"),
        backgroundColor: Colors.black,
      ),
      body: _isUploading
          ? Center(child: CircularProgressIndicator(color: Colors.lightBlue))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _image != null
                      ? Image.file(_image!, height: 200)
                      : Icon(Icons.camera_alt, color: Colors.grey, size: 100),
                  SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _pickImageAndCheckIn,
                    icon: Icon(Icons.check),
                    label: Text("Check In with Photo"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
