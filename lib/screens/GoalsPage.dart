import 'package:flutter/material.dart';
import 'package:social_app/firebaseService.dart';

class GoalsPage extends StatefulWidget {
  final double goalProgress; // Current progress percentage
  const GoalsPage({super.key, required this.goalProgress});

  @override
  _GoalsPageState createState() => _GoalsPageState();
}

class _GoalsPageState extends State<GoalsPage> {
  List<Map<String, dynamic>> _userGoals = [];

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final goals = await FirebaseService().fetchUserGoals();
    setState(() {
      _userGoals = goals;
    });
  }

  Future<void> _addNewGoal(String description) async {
    await FirebaseService().addGoal(description);
    _loadGoals();
  }

  void _showAddGoalDialog() {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text('Add New Goal', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: controller,
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Enter your goal description',
              hintStyle: TextStyle(color: Colors.grey),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: TextStyle(color: Colors.white)),
            ),
            TextButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  _addNewGoal(controller.text.trim());
                  Navigator.pop(context);
                }
              },
              child: Text('Add', style: TextStyle(color: Colors.lightBlue)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('Goals', style: TextStyle(color: Colors.lightBlue)),
        backgroundColor: Colors.black,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: Center(
        child: _userGoals.isEmpty
            ? Text('No goals found', style: TextStyle(color: Colors.grey))
            : ListView.builder(
                padding: EdgeInsets.all(20),
                itemCount: _userGoals.length,
                itemBuilder: (context, index) {
                  final goal = _userGoals[index];
                  return Card(
                    color: Colors.grey[850],
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      title: Text(goal['description'], style: TextStyle(color: Colors.white)),
                      subtitle: Text(
                        goal['completed'] ? 'Completed' : 'In Progress',
                        style: TextStyle(color: goal['completed'] ? Colors.green : Colors.orange),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddGoalDialog,
        backgroundColor: Colors.lightBlue,
        child: Icon(Icons.add),
      ),
    );
  }
}
