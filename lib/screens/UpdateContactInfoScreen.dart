import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UpdateContactInfoScreen extends StatefulWidget {
  const UpdateContactInfoScreen({super.key});

  @override
  _UpdateContactInfoScreenState createState() => _UpdateContactInfoScreenState();
}

class _UpdateContactInfoScreenState extends State<UpdateContactInfoScreen> {
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  void _loadUserInfo() async {
    final uid = _auth.currentUser!.uid;
    final userDoc = await _firestore.collection('users').doc(uid).get();
    final data = userDoc.data();
    if (data != null) {
      _emailController.text = data['email'] ?? '';
      _phoneController.text = data['phone'] ?? '';
    }
  }

  Future<void> _updateContactInfo() async {
    final uid = _auth.currentUser!.uid;
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();

    try {
      // Optional: update FirebaseAuth email
      if (email.isNotEmpty && email != _auth.currentUser!.email) {
        await _auth.currentUser!.updateEmail(email);
      }

      await _firestore.collection('users').doc(uid).update({
        'email': email,
        'phone': phone,
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Contact Info Updated Successfully')),
      );
    } catch (e) {
      print('Error updating info: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update contact info.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.lightBlue),
        title: Text(
          'Update Contact Info',
          style: theme.textTheme.titleLarge?.copyWith(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Colors.lightBlue,
          ),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Update your email or phone number',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 20),

            // Email Input Field
            TextField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: 'Email Address',
                prefixIcon: Icon(Icons.email, color: Colors.lightBlue),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
                labelStyle: TextStyle(color: colorScheme.onSurface),
              ),
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
            ),
            SizedBox(height: 20),

            // Phone Number Input Field
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone, color: Colors.lightBlue),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
                labelStyle: TextStyle(color: colorScheme.onSurface),
              ),
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
            ),
            SizedBox(height: 30),

            // Save Button
            Center(
              child: ElevatedButton(
                onPressed: _updateContactInfo,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text('Save Changes', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }
}
