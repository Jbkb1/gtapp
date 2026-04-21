import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';

class LanguageRegionScreen extends StatefulWidget {
  const LanguageRegionScreen({super.key});

  @override
  _LanguageRegionScreenState createState() => _LanguageRegionScreenState();
}

class _LanguageRegionScreenState extends State<LanguageRegionScreen> {
  final FirebaseService _firebaseService = FirebaseService();

  List<String> languages = ["English", "Spanish", "French", "German", "Chinese"];
  List<String> regions = ["United States", "Canada", "United Kingdom", "Australia", "India"];

  String selectedLanguage = "English";
  String selectedRegion = "United States";

  void _savePreferences() async {
    try {
      await _firebaseService.updatePreferences({
        'language': selectedLanguage,
        'region': selectedRegion,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Language & Region Updated')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update preferences')),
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
          'Language & Region',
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
              'Select Your Preferred Language',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedLanguage,
              dropdownColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
              iconEnabledColor: Colors.lightBlue,
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
              items: languages.map((String language) {
                return DropdownMenuItem<String>(
                  value: language,
                  child: Text(language, style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedLanguage = value!;
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.language, color: Colors.blue),
              ),
            ),
            SizedBox(height: 30),
            Text(
              'Select Your Region',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 16.0,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: selectedRegion,
              dropdownColor: colorScheme.surfaceContainerHighest ?? Colors.grey[900],
              iconEnabledColor: Colors.lightBlue,
              style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
              items: regions.map((String region) {
                return DropdownMenuItem<String>(
                  value: region,
                  child: Text(region, style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedRegion = value!;
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.public, color: Colors.blue),
              ),
            ),
            SizedBox(height: 40),
            Center(
              child: ElevatedButton(
                onPressed: _savePreferences,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                ),
                child: Text('Save Changes', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
