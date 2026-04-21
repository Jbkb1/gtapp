import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _events = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    // Load custom events
    QuerySnapshot snapshot = await _firestore
        .collection('calendar')
        .where('userId', isEqualTo: uid)
        .get();

    final Map<DateTime, List<Map<String, dynamic>>> loadedEvents = {};

    for (var doc in snapshot.docs) {
      DateTime date = (doc['timestamp'] as Timestamp).toDate();
      String note = doc['note'] ?? '';
      String type = doc['type'];
      String timeStr = (date.hour != 0 || date.minute != 0)
          ? ' (${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')})'
          : '';
      final key = DateTime.utc(date.year, date.month, date.day);
      loadedEvents.putIfAbsent(key, () => []).add({
        'display': '$note$timeStr',
        'isChallenge': false,
        'docId': doc.id,
      });
    }

    // Load group challenges
    QuerySnapshot groupSnapshot = await _firestore
        .collection('groups')
        .where('members', arrayContains: uid)
        .get();

    for (var groupDoc in groupSnapshot.docs) {
      final groupId = groupDoc.id;
      final groupName = groupDoc['name'] ?? 'Group';
      final challengeSnapshot = await _firestore
          .collection('groups')
          .doc(groupId)
          .collection('challenges')
          .get();

      for (var challengeDoc in challengeSnapshot.docs) {
        final challenge = challengeDoc.data();
        if (challenge['dueDate'] != null) {
          DateTime dueDate = (challenge['dueDate'] as Timestamp).toDate();
          final key = DateTime.utc(dueDate.year, dueDate.month, dueDate.day);
          final challengeTitle = challenge['title'] ?? 'Challenge';
          loadedEvents.putIfAbsent(key, () => []).add({
            'display': '[Challenge] $challengeTitle ($groupName)',
            'isChallenge': true,
            'docId': null,
          });
        }
      }
    }

    setState(() {
      _events = loadedEvents;
    });
  }

  void _addEvent(String note, TimeOfDay? time) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || _selectedDay == null) return;

    final fullDateTime = time != null
        ? DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day, time.hour, time.minute)
        : DateTime(_selectedDay!.year, _selectedDay!.month, _selectedDay!.day);

    await _firestore.collection('calendar').add({
      'userId': uid,
      'timestamp': fullDateTime,
      'type': 'custom_event',
      'note': note,
    });

    _loadEvents();
  }

  void _deleteEvent(DateTime day, Map<String, dynamic> event) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null || event['isChallenge'] == true) return;

    final docId = event['docId'];
    if (docId != null) {
      await _firestore.collection('calendar').doc(docId).delete();
    }
    _loadEvents();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor ?? colorScheme.surface,
        automaticallyImplyLeading: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundImage: AssetImage('assets/profile_picture.png'),
                  radius: 20,
                ),
                SizedBox(width: 10),
                IconButton(
                  icon: FaIcon(FontAwesomeIcons.plus, color: colorScheme.onSurface),
                  onPressed: _showAddEventDialog,
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime.utc(2000, 1, 1),
            lastDay: DateTime.utc(2100, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) => setState(() => _calendarFormat = format),
            onPageChanged: (focusedDay) => _focusedDay = focusedDay,
            eventLoader: (day) => _events[DateTime.utc(day.year, day.month, day.day)] ?? [],
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              todayDecoration: BoxDecoration(
                color: Colors.lightBlueAccent,
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Colors.lightBlueAccent,
                shape: BoxShape.circle,
              ),
              markersAlignment: Alignment.bottomCenter,
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: (theme.textTheme.titleMedium ?? const TextStyle()).copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
              ),
              leftChevronIcon: Icon(Icons.chevron_left, color: colorScheme.onSurface),
              rightChevronIcon: Icon(Icons.chevron_right, color: colorScheme.onSurface),
            ),
          ),
          SizedBox(height: 10),
          Expanded(
            child: _selectedDay != null && _events[_selectedDay] != null
                ? ListView.builder(
                    itemCount: _events[_selectedDay]?.length ?? 0,
                    itemBuilder: (context, index) {
                      final event = _events[_selectedDay]?[index];
                      final isChallenge = event?['isChallenge'] ?? false;
                      return ListTile(
                        title: Text(
                          event?['display'] ?? '',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: isChallenge ? Colors.orange : colorScheme.onSurface,
                            fontWeight: isChallenge ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                        trailing: !isChallenge
                            ? IconButton(
                                icon: Icon(Icons.delete, color: Colors.lightBlueAccent),
                                onPressed: () => _deleteEvent(_selectedDay!, event!),
                              )
                            : null,
                      );
                    },
                  )
                : Center(
                    child: Text(
                      'No events for this day',
                      style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface.withOpacity(0.6)),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  void _showAddEventDialog() {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final TextEditingController eventController = TextEditingController();
    TimeOfDay? selectedTime;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: theme.dialogBackgroundColor,
          title: Text('Add Event', style: theme.textTheme.titleLarge),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: eventController,
                decoration: InputDecoration(
                  hintText: 'Event Name',
                  hintStyle: TextStyle(color: colorScheme.onSurface.withOpacity(0.6)),
                  filled: true,
                  fillColor: colorScheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: theme.textTheme.bodyLarge,
              ),
              SizedBox(height: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.lightBlueAccent,
                  foregroundColor: Colors.white,
                ),
                onPressed: () async {
                  final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.now(),
                    builder: (context, child) => Theme(
                      data: Theme.of(context).copyWith(
                        colorScheme: ColorScheme.dark(
                          primary: Colors.lightBlueAccent,
                          onPrimary: Colors.white,
                          onSurface: Colors.white,
                        ),
                        timePickerTheme: TimePickerThemeData(
                          dialBackgroundColor: Colors.grey[800],
                          dialHandColor: Colors.lightBlueAccent,
                        ),
                      ),
                      child: child!,
                    ),
                  );
                  if (time != null) {
                    selectedTime = time;
                  }
                },
                child: Text('Choose Time (Optional)', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text('Cancel', style: theme.textTheme.bodyLarge),
            ),
            TextButton(
              onPressed: () {
                if (eventController.text.isNotEmpty) {
                  _addEvent(eventController.text, selectedTime);
                  Navigator.pop(context);
                }
              },
              child: Text('Add', style: theme.textTheme.bodyLarge),
            ),
          ],
        );
      },
    );
  }
}
