import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:social_app/firebaseService.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class CheckInScreen extends StatefulWidget {
  final String challengeName;
  final String challengeId;
  final String? groupId;
  final String? groupName;

  const CheckInScreen({super.key, 
    required this.challengeName,
    required this.challengeId,
    this.groupId,
    this.groupName,
  });

  @override
  _CheckInScreenState createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final TextEditingController _noteController = TextEditingController();
  bool _checkedIn = false;
  bool _isPublic = true;
  bool _loadingUserSettings = true;
  File? _pickedImage;
  bool _uploadingImage = false;

  @override
  void initState() {
    super.initState();
    _loadUserPrivacySetting();
  }

  Future<void> _loadUserPrivacySetting() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
      final setting = userDoc.data()?['isPublic'] ?? true;
      setState(() {
        _isPublic = setting;
        _loadingUserSettings = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  void _submitCheckIn() async {
    final note = _noteController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('User not logged in.')),
      );
      return;
    }

    final userDoc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final username = userDoc['username'] ?? 'User';
    final userImage = userDoc['profileImageUrl'] ?? '';

    String? imageUrl;
    setState(() => _uploadingImage = true);

    // Upload image if picked
    if (_pickedImage != null) {
      final ref = FirebaseStorage.instance
          .ref()
          .child('checkin_images')
          .child('${user.uid}_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await ref.putFile(_pickedImage!);
      imageUrl = await ref.getDownloadURL();
    }

    setState(() => _uploadingImage = false);

    try {
      await FirebaseFirestore.instance.collection('checkins').add({
        'userId': user.uid,
        'username': username,
        'userImage': userImage,
        'note': note,
        'challengeId': widget.challengeId,
        'challengeName': widget.challengeName,
        'groupId': widget.groupId ?? '',
        'groupName': widget.groupName ?? '',
        'isPublic': _isPublic,
        'timestamp': FieldValue.serverTimestamp(),
        'imageUrl': imageUrl ?? '', // <-- Save the image URL
      });

      await FirebaseService().updateUserStreak(user.uid);

      setState(() {
        _checkedIn = true;
        _pickedImage = null;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Check-in successful!')),
      );
      _noteController.clear();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error submitting check-in: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Check-In'),
        centerTitle: true,
      ),
      body: _loadingUserSettings
          ? Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Challenge: ${widget.challengeName}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: _noteController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Log your progress (e.g., Studied 1 hour)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  SizedBox(height: 20),
                  if (_pickedImage != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12.0),
                      child: Image.file(_pickedImage!, height: 120),
                    ),
                  ElevatedButton.icon(
                    onPressed: _pickImage,
                    icon: Icon(Icons.camera_alt),
                    label: Text('Add Photo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightBlue,
                      foregroundColor: Colors.white,
                      minimumSize: Size(double.infinity, 40),
                    ),
                  ),
                  SizedBox(height: 20),
                  Row(
                    children: [
                      Checkbox(
                        value: _isPublic,
                        onChanged: (val) => setState(() => _isPublic = val ?? true),
                      ),
                      Text("Make this post public", style: TextStyle(color: Colors.white)),
                    ],
                  ),
                  SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _checkedIn || _uploadingImage ? null : _submitCheckIn,
                    style: ElevatedButton.styleFrom(
                      minimumSize: Size(double.infinity, 48),
                    ),
                    child: _uploadingImage
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text(_checkedIn ? 'Checked In' : 'Submit Check-In'),
                  ),
                ],
              ),
            ),
    );
  }
}
