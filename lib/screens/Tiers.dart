import 'package:flutter/material.dart';

class TiersScreen extends StatelessWidget {
  // List of Tier Badges with Emojis and Descriptions
  final List<Map<String, dynamic>> tiers = [
    {
      "name": "🐣 ",
      "title": "Rookie",
      "description": "Everyone starts somewhere! Welcome to the journey.",
    },
    {
      "name": "⚙️ ",
      "title": "Grinder",
      "description": "You’re consistent and putting in the work. Keep grinding!",
    },
    {
      "name": "🎯 ",
      "title": "Committed",
      "description": "You’ve locked in your goals and show up day after day.",
    },
    {
      "name": "🧘 ",
      "title": "Disciplined",
      "description": "You maintain habits with intention and control.",
    },
    {
      "name": "👑 ",
      "title": "Elite",
      "description": "You’ve reached the top tier of dedication and performance. Keep Going!",
    },
  ];

  const TiersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Tiers',
          style: theme.textTheme.titleLarge?.copyWith(color: Colors.lightBlue),
        ),
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        iconTheme: IconThemeData(color: Colors.lightBlue),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: tiers.length,
        itemBuilder: (context, index) {
          final tier = tiers[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 16.0),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest ?? Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              boxShadow: [BoxShadow(color: colorScheme.shadow.withOpacity(0.08), blurRadius: 4)],
            ),
            child: ListTile(
              leading: Text(
                tier["name"],
                style: TextStyle(fontSize: 32),
              ),
              title: Text(
                tier["title"],
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                tier["description"],
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.7),
                  fontSize: 14,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

  // **🔹 Build Tier Card**
  Widget _buildTierCard({required String name, required IconData icon, required Color color, required String description}) {
    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black54, blurRadius: 5, offset: Offset(2, 2))],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            radius: 30,
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  description,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
