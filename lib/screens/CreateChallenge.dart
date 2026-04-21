import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateChallengeScreen extends StatefulWidget {
  final String groupId;

  const CreateChallengeScreen({super.key, required this.groupId});

  @override
  _CreateChallengeScreenState createState() => _CreateChallengeScreenState();
}

class _CreateChallengeScreenState extends State<CreateChallengeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _maxParticipantsController = TextEditingController();
  final _personalGoalController = TextEditingController();
  final _groupGoalController = TextEditingController();

  int _duration = 7;
  final List<int> _durations = List.generate(30, (i) => i + 1);

  @override
  void initState() {
    super.initState();
    _maxParticipantsController.addListener(_updateGroupGoal);
    _personalGoalController.addListener(_updateGroupGoal);
  }

  void _updateGroupGoal() {
    final maxParticipants = int.tryParse(_maxParticipantsController.text) ?? 0;
    final personalGoal = int.tryParse(_personalGoalController.text) ?? 0;
    final groupGoal = maxParticipants * personalGoal;
    _groupGoalController.text = groupGoal > 0 ? groupGoal.toString() : '';
  }

  @override
  void dispose() {
    _maxParticipantsController.removeListener(_updateGroupGoal);
    _personalGoalController.removeListener(_updateGroupGoal);
    _maxParticipantsController.dispose();
    _personalGoalController.dispose();
    _groupGoalController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitChallenge() async {
    if (!_formKey.currentState!.validate()) return;

    final userId = FirebaseAuth.instance.currentUser!.uid;

    await FirebaseFirestore.instance
        .collection('groups')
        .doc(widget.groupId)
        .collection('challenges')
        .add({
      'title': _nameController.text.trim(),
      'description': _descriptionController.text.trim(),
      'duration': _duration,
      'maxParticipants': int.parse(_maxParticipantsController.text),
      'personalGoalCheckIns': int.parse(_personalGoalController.text),
      'groupGoalCheckIns': int.parse(_groupGoalController.text),
      'joinedUsers': [],
      'creatorId': userId,
      'createdAt': Timestamp.now(),
    });

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        title: Text('Create Challenge', style: theme.textTheme.titleLarge?.copyWith(color: Colors.lightBlue)),
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(_nameController, 'Challenge Name', theme, colorScheme),
              _buildDropdown(theme, colorScheme),
              _buildTextField(_maxParticipantsController, 'Max Participants', theme, colorScheme, isNumber: true),
              _buildTextField(_descriptionController, 'Description', theme, colorScheme, maxLines: 3),
              _buildTextField(_personalGoalController, 'Personal Goal Check-ins', theme, colorScheme, isNumber: true),
              _buildTextField(_groupGoalController, 'Group Goal Check-ins', theme, colorScheme, isNumber: true, readOnly: true),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _submitChallenge,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlue,
                  padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                ),
                child: Text('Create Challenge', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    ThemeData theme,
    ColorScheme colorScheme, {
    bool isNumber = false,
    int maxLines = 1,
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        maxLines: maxLines,
        readOnly: readOnly,
        validator: (value) => value == null || value.trim().isEmpty ? 'Required' : null,
        style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _buildDropdown(ThemeData theme, ColorScheme colorScheme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: DropdownButtonFormField<int>(
        value: _duration,
        items: _durations
            .map((d) => DropdownMenuItem(
                  value: d,
                  child: Text('$d ', style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface)),
                ))
            .toList(),
        onChanged: (val) => setState(() => _duration = val!),
        style: theme.textTheme.bodyLarge?.copyWith(color: colorScheme.onSurface),
        dropdownColor: colorScheme.surfaceContainerHighest ?? Colors.grey[100],
        decoration: InputDecoration(
          labelText: 'Duration',
          labelStyle: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.7)),
          filled: true,
          fillColor: colorScheme.surfaceContainerHighest ?? Colors.grey[100],
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
