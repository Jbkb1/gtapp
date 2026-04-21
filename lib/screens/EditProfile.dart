import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_app/firebaseService.dart';
import 'ProfilePage.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  _EditProfilePageState createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();

  final FirebaseService _firebaseService = FirebaseService();
  bool _isLoading = false;

  final List<String> inappropriateWords = [
  'ass', 'bitch', 'bastard', 'crap', 'cunt', 'dick', 'fag', 'fuck', 'hoe',
  'jackass', 'jerk', 'kike', 'nazi', 'nigga', 'nigger', 'piss', 'porn',
  'prick', 'pussy', 'retard', 'shit', 'slut', 'spic', 'tits', 'twat', 'whore',
  'xxx', 'zaddy'
];


  @override
  void initState() {
    super.initState();
    _loadCurrentUserData();
  }

  Future<void> _loadCurrentUserData() async {
    final userData = await _firebaseService.getUserProfile();
    if (userData != null) {
      setState(() {
        _firstNameController.text = userData['firstName'] ?? '';
        _lastNameController.text = userData['lastName'] ?? '';
        _usernameController.text = userData['username'] ?? '';
      });
    }
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final username = _usernameController.text.trim();
    final bio = _bioController.text.trim();

    if (firstName.isEmpty || lastName.isEmpty || username.isEmpty) {
      _showSnackbar('Fields cannot be empty.');
      setState(() => _isLoading = false);
      return;
    }

    if (_containsInappropriateWord(firstName) ||
        _containsInappropriateWord(lastName) ||
        _containsInappropriateWord(username)) {
      _showSnackbar('Please use appropriate words.');
      setState(() => _isLoading = false);
      return;
    }

    final isTaken = await _firebaseService.checkUsernameTaken(username);
    if (isTaken) {
      _showSnackbar('Username is already taken.');
      setState(() => _isLoading = false);
      return;
    }

    await _firebaseService.updateUserProfile(
      firstName: firstName,
      lastName: lastName,
      username: username,
      bio: bio,
    );

    _showSnackbar('Profile updated successfully!');
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => ProfilePage()));
    setState(() => _isLoading = false);
  }

  bool _containsInappropriateWord(String input) {
    return inappropriateWords.any((word) => input.toLowerCase().contains(word));
  }

  void _showSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: TextStyle(color: Colors.white)), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text('Edit Profile', style: theme.textTheme.titleLarge?.copyWith(color: Colors.lightBlue)),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(height: 10),
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage('assets/profile_picture.png'),
                  radius: 50,
                  backgroundColor: colorScheme.surfaceContainerHighest ?? Colors.grey[800],
                ),
                GestureDetector(
                  onTap: () {},
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.lightBlue,
                    child: Icon(Icons.camera_alt, color: Colors.white, size: 18),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
            _buildTextField(
              controller: _firstNameController,
              label: 'First Name',
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildTextField(
              controller: _lastNameController,
              label: 'Last Name',
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildTextField(
              controller: _usernameController,
              label: 'Username',
              theme: theme,
              colorScheme: colorScheme,
            ),
            _buildTextField(
              controller: _bioController,
              label: 'bio',
              theme: theme,
              colorScheme: colorScheme,
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveChanges,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  foregroundColor: Colors.white, // <-- ensure text is white
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required ThemeData theme,
    required ColorScheme colorScheme,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextField(
        controller: controller,
        style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.lightBlue),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.lightBlue, width: 2),
          ),
        ),
      ),
    );
  }
}
