import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

class CreateGroupScreen extends StatefulWidget {
  final VoidCallback? onGroupCreated;

  const CreateGroupScreen({super.key, this.onGroupCreated});

  @override
  _CreateGroupScreenState createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final TextEditingController groupNameController = TextEditingController();
  final TextEditingController groupBioController = TextEditingController();
  String groupType = 'Public'; // Default group type
  File? groupImage;
  bool _isLoading = false;

  // Method to pick an image for the group
  Future<void> _pickGroupImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        groupImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _createGroup() async {
    final String name = groupNameController.text.trim();
    final String bio = groupBioController.text.trim();
    final user = FirebaseAuth.instance.currentUser;

    if (name.isEmpty || bio.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please fill in all required fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (groupImage != null) {
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('group_images')
            .child('${DateTime.now().millisecondsSinceEpoch}.jpg');

        await storageRef.putFile(groupImage!);
        imageUrl = await storageRef.getDownloadURL();
      }

      final groupRef = await FirebaseFirestore.instance.collection('groups').add({
        'name': name,
        'bio': bio,
        'type': groupType,
        'profilePicture': imageUrl ?? '',
        'createdBy': user?.uid,
        'adminId': user?.uid, // <-- This makes the creator the admin
        'members': [user?.uid],
        'admins': [user?.uid], // (optional, for multi-admin support)
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (widget.onGroupCreated != null) {
        widget.onGroupCreated!();
      }

      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Group Created Successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error creating group: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        title: Text('Create a New Group', style: TextStyle(color: Colors.lightBlueAccent)),
        iconTheme: IconThemeData(color: Colors.lightBlueAccent),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Group Image Picker
              Center(
                child: GestureDetector(
                  onTap: _pickGroupImage,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: colorScheme.surfaceContainerHighest ?? Colors.grey[800],
                    backgroundImage: groupImage != null ? FileImage(groupImage!) : null,
                    child: groupImage == null
                        ? Icon(Icons.camera_alt, size: 30, color: colorScheme.onSurface)
                        : null,
                  ),
                ),
              ),
              SizedBox(height: 20),

              _buildLabel("Group Name", theme, colorScheme),
              _buildTextField(controller: groupNameController, hint: "Enter group name", theme: theme, colorScheme: colorScheme),

              SizedBox(height: 20),
              _buildLabel("Group Type", theme, colorScheme),
              _buildDropdown(theme, colorScheme),

              SizedBox(height: 20),
              _buildLabel("Group Bio", theme, colorScheme),
              _buildTextField(controller: groupBioController, hint: "Enter group bio", maxLines: 3, theme: theme, colorScheme: colorScheme),

              SizedBox(height: 20),
              _buildPrivacyToggle(theme, colorScheme),

              SizedBox(height: 20),
              Center(
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _createGroup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlueAccent,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Colors.white)
                      : Text('Create Group', style: TextStyle(color: Colors.white, fontSize: 16)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, ThemeData theme, ColorScheme colorScheme) {
    return Text(text, style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface, fontSize: 16));
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[800],
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
      ),
      style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
    );
  }

  Widget _buildDropdown(ThemeData theme, ColorScheme colorScheme) {
    return DropdownButton<String>(
      value: groupType,
      items: ['Public', 'Private'].map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type, style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
        );
      }).toList(),
      onChanged: (newValue) {
        setState(() => groupType = newValue!);
      },
      dropdownColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
      style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
      underline: Container(height: 1, color: Colors.lightBlueAccent),
    );
  }

  Widget _buildPrivacyToggle(ThemeData theme, ColorScheme colorScheme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('Public', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
        Switch(
          value: groupType == 'Private',
          onChanged: (value) => setState(() => groupType = value ? 'Private' : 'Public'),
          activeColor: Colors.lightBlueAccent,
          inactiveThumbColor: colorScheme.onSurface.withOpacity(0.5),
          inactiveTrackColor: colorScheme.surfaceContainerHighest ?? Colors.grey[800],
        ),
        Text('Private', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
      ],
    );
  }
}
