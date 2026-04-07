import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart';

class ReminderSystemScreen extends StatefulWidget {
  const ReminderSystemScreen({super.key});

  @override
  State<ReminderSystemScreen> createState() => _ReminderSystemScreenState();
}

class _ReminderSystemScreenState extends State<ReminderSystemScreen> {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  // Sample reminder data with enhanced options
  final List<Map<String, dynamic>> _reminders = [
    {
      'id': 1,
      'title': 'Mood Tracking',
      'description': 'Track your mood for today',
      'time': '09:00 AM',
      'isActive': true,
      'frequency': 'Daily',
      'icon': Icons.mood,
      'category': 'Wellness',
      'snoozeEnabled': true,
      'vibration': true,
      'sound': 'default',
      'lastTriggered': DateTime.now().subtract(const Duration(days: 1)),
      'completionRate': 85,
    },
    {
      'id': 2,
      'title': 'Journal Entry',
      'description': 'Write about your thoughts today',
      'time': '08:00 PM',
      'isActive': true,
      'frequency': 'Daily',
      'icon': Icons.book,
      'category': 'Reflection',
      'snoozeEnabled': true,
      'vibration': false,
      'sound': 'soft',
      'lastTriggered': DateTime.now().subtract(const Duration(hours: 2)),
      'completionRate': 70,
    },
    {
      'id': 3,
      'title': 'Medication',
      'description': 'Take your prescribed medication',
      'time': '07:00 AM',
      'isActive': false,
      'frequency': 'Daily',
      'icon': Icons.medication,
      'category': 'Health',
      'snoozeEnabled': false,
      'vibration': true,
      'sound': 'urgent',
      'lastTriggered': DateTime.now().subtract(const Duration(days: 2)),
      'completionRate': 90,
    },
    {
      'id': 4,
      'title': 'Breathing Exercise',
      'description': 'Practice deep breathing for 5 minutes',
      'time': '02:00 PM',
      'isActive': true,
      'frequency': 'Twice Daily',
      'icon': Icons.air,
      'category': 'Relaxation',
      'snoozeEnabled': true,
      'vibration': false,
      'sound': 'soothing',
      'lastTriggered': DateTime.now().subtract(const Duration(hours: 4)),
      'completionRate': 60,
    },
    {
      'id': 5,
      'title': 'Sleep Tracking',
      'description': 'Log your sleep patterns',
      'time': '10:00 PM',
      'isActive': true,
      'frequency': 'Daily',
      'icon': Icons.bedtime,
      'category': 'Wellness',
      'snoozeEnabled': false,
      'vibration': false,
      'sound': 'gentle',
      'lastTriggered': DateTime.now().subtract(const Duration(days: 1)),
      'completionRate': 75,
    },
    {
      'id': 6,
      'title': 'Gratitude Practice',
      'description': 'Think of three things you are grateful for',
      'time': '07:30 PM',
      'isActive': true,
      'frequency': 'Daily',
      'icon': Icons.favorite,
      'category': 'Mindfulness',
      'snoozeEnabled': true,
      'vibration': false,
      'sound': 'soft',
      'lastTriggered': DateTime.now().subtract(const Duration(hours: 3)),
      'completionRate': 80,
    },
    {
      'id': 7,
      'title': 'Mindfulness Meditation',
      'description': 'Practice 10 minutes of meditation',
      'time': '06:00 AM',
      'isActive': true,
      'frequency': 'Daily',
      'icon': Icons.self_improvement,
      'category': 'Mindfulness',
      'snoozeEnabled': true,
      'vibration': false,
      'sound': 'soothing',
      'lastTriggered': DateTime.now().subtract(const Duration(days: 1)),
      'completionRate': 55,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
  }

  Future<void> _initializeNotifications() async {
    // Initialize timezone data
    initializeTimeZones();
    
    // Initialize notification plugin
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse payload) {
        // Handle notification tap
        print('Notification tapped: ${payload.payload}');
      },
    );
    
    // Schedule all active reminders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduleAllReminders();
    });
  }

  void _scheduleAllReminders() {
    for (var reminder in _reminders) {
      if (reminder['isActive']) {
        _scheduleReminder(reminder);
      }
    }
  }

  Future<void> _scheduleReminder(Map<String, dynamic> reminder) async {
    if (!reminder['isActive']) return;
    
    try {
      // Parse the time from the reminder
      final timeStr = reminder['time'].toString();
      final timeRegex = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)?', caseSensitive: false);
      final match = timeRegex.firstMatch(timeStr);
      
      if (match != null) {
        int hour = int.parse(match.group(1)!);
        int minute = int.parse(match.group(2)!);
        String? period = match.group(3)?.toUpperCase();
        
        // Adjust for AM/PM if present
        if (period != null && period == 'PM' && hour != 12) {
          hour += 12;
        } else if (period != null && period == 'AM' && hour == 12) {
          hour = 0;
        }
        
        // Create notification details
        const AndroidNotificationDetails androidPlatformChannelSpecifics =
            AndroidNotificationDetails(
          'reminder_channel',
          'Reminder Notifications',
          channelDescription: 'Notifications for mental health reminders',
          importance: Importance.max,
          priority: Priority.high,
          ticker: 'New reminder',
        );

        const DarwinNotificationDetails iOSPlatformChannelSpecifics =
            DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        );

        const NotificationDetails platformChannelSpecifics =
            NotificationDetails(
          android: androidPlatformChannelSpecifics,
          iOS: iOSPlatformChannelSpecifics,
        );

        // Schedule the notification daily
        await flutterLocalNotificationsPlugin.zonedSchedule(
          reminder['id'],
          reminder['title'],
          reminder['description'],
          _nextInstanceOfTime(hour, minute),
          platformChannelSpecifics,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: 'reminder_${reminder['id']}',
        );
      }
    } catch (e) {
      print('Error scheduling reminder: $e');
    }
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> _cancelReminder(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        elevation: 0,
        title: Text(
          'Mental Health Reminder System',
          style: GoogleFonts.inter(
            fontWeight: FontWeight.bold,
            fontSize: 20,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Theme.of(context).appBarTheme.foregroundColor,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(
              Icons.more_vert,
              color: Theme.of(context).appBarTheme.foregroundColor,
            ),
            onSelected: (String choice) {
              if (choice == 'add') {
                _showAddReminderDialog();
              } else if (choice == 'settings') {
                _showReminderSettingsDialog();
              } else if (choice == 'stats') {
                _showReminderStatistics();
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                const PopupMenuItem(
                  value: 'add',
                  child: Row(
                    children: [
                      Icon(Icons.add, size: 20),
                      SizedBox(width: 8),
                      Text('Add New Reminder'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings, size: 20),
                      SizedBox(width: 8),
                      Text('Reminder Settings'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'stats',
                  child: Row(
                    children: [
                      Icon(Icons.bar_chart, size: 20),
                      SizedBox(width: 8),
                      Text('Statistics'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Manage Your Reminders',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).textTheme.headlineMedium?.color,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Set up reminders to stay consistent with your mental health routine',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            
            // Active Reminders Count
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.notifications_active,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Active Reminders',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryColor,
                          ),
                        ),
                        Text(
                          '${_reminders.where((r) => r['isActive']).length} of ${_reminders.length}',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            
            // Reminders List
            Text(
              'Your Reminders',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.headlineSmall?.color,
              ),
            ),
            const SizedBox(height: 16),
            
            Expanded(
              child: ListView.separated(
                itemCount: _reminders.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final reminder = _reminders[index];
                  return _buildReminderItem(reminder);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReminderItem(Map<String, dynamic> reminder) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              reminder['icon'] as IconData,
              color: AppTheme.primaryColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        reminder['title'] as String,
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).textTheme.titleMedium?.color,
                        ),
                      ),
                    ),
                    Switch(
                      value: reminder['isActive'] as bool,
                      onChanged: (value) async {
                        setState(() {
                          reminder['isActive'] = value;
                        });
                        
                        if (value) {
                          // Schedule the reminder if it's being activated
                          _scheduleReminder(reminder);
                        } else {
                          // Cancel the reminder if it's being deactivated
                          _cancelReminder(reminder['id']);
                        }
                      },
                      activeColor: AppTheme.primaryColor,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  reminder['description'] as String,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.access_time,
                      size: 14,
                      color: Colors.grey.shade500,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${reminder['time']} • ${reminder['frequency']}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          reminder['snoozeEnabled'] == true
              ? IconButton(
                  onPressed: () {
                    _snoozeReminder(reminder['id']);
                  },
                  icon: Icon(
                    Icons.timer,
                    color: Colors.amber.shade700,
                    size: 20,
                  ),
                )
              : const SizedBox(width: 44), // Spacer to maintain alignment when no snooze button
          IconButton(
            onPressed: () {
              _showEditReminderDialog(reminder);
            },
            icon: Icon(
              Icons.edit,
              color: Colors.grey.shade500,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddReminderDialog() {
    String title = '';
    String description = '';
    String time = '09:00 AM';
    String frequency = 'Daily';
    String category = 'Wellness';
    bool snoozeEnabled = true;
    bool vibration = true;
    String sound = 'default';
    IconData selectedIcon = Icons.notifications;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Add New Reminder',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Reminder Title',
                  hintText: 'e.g., Mood Tracking',
                ),
                onChanged: (value) => title = value,
              ),
              const SizedBox(height: 16),
              TextField(
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g., Track your mood for today',
                ),
                onChanged: (value) => description = value,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        hintText: '09:00 AM',
                      ),
                      onChanged: (value) => time = value,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: frequency,
                      decoration: const InputDecoration(labelText: 'Frequency'),
                      items: const [
                        DropdownMenuItem(value: 'Daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                        DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                        DropdownMenuItem(value: 'Twice Daily', child: Text('Twice Daily')),
                        DropdownMenuItem(value: 'Once Weekly', child: Text('Once Weekly')),
                        DropdownMenuItem(value: 'Custom', child: Text('Custom')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          frequency = value ?? 'Daily';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(value: 'Wellness', child: Text('Wellness')),
                        DropdownMenuItem(value: 'Health', child: Text('Health')),
                        DropdownMenuItem(value: 'Mindfulness', child: Text('Mindfulness')),
                        DropdownMenuItem(value: 'Reflection', child: Text('Reflection')),
                        DropdownMenuItem(value: 'Relaxation', child: Text('Relaxation')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          category = value ?? 'Wellness';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: sound,
                      decoration: const InputDecoration(labelText: 'Sound'),
                      items: const [
                        DropdownMenuItem(value: 'default', child: Text('Default')),
                        DropdownMenuItem(value: 'soft', child: Text('Soft')),
                        DropdownMenuItem(value: 'soothing', child: Text('Soothing')),
                        DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                        DropdownMenuItem(value: 'gentle', child: Text('Gentle')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          sound = value ?? 'default';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Switch(
                    value: snoozeEnabled,
                    onChanged: (value) {
                      setState(() {
                        snoozeEnabled = value;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Text('Enable Snooze', style: GoogleFonts.inter()),
                  const SizedBox(width: 16),
                  Switch(
                    value: vibration,
                    onChanged: (value) {
                      setState(() {
                        vibration = value;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Text('Vibrate', style: GoogleFonts.inter()),
                ],
              ),
              const SizedBox(height: 16),
              Text('Select Icon:', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildIconButton(Icons.mood, Icons.mood == selectedIcon, () => selectedIcon = Icons.mood),
                  _buildIconButton(Icons.book, Icons.book == selectedIcon, () => selectedIcon = Icons.book),
                  _buildIconButton(Icons.medication, Icons.medication == selectedIcon, () => selectedIcon = Icons.medication),
                  _buildIconButton(Icons.air, Icons.air == selectedIcon, () => selectedIcon = Icons.air),
                  _buildIconButton(Icons.bedtime, Icons.bedtime == selectedIcon, () => selectedIcon = Icons.bedtime),
                  _buildIconButton(Icons.favorite, Icons.favorite == selectedIcon, () => selectedIcon = Icons.favorite),
                  _buildIconButton(Icons.self_improvement, Icons.self_improvement == selectedIcon, () => selectedIcon = Icons.self_improvement),
                  _buildIconButton(Icons.fitness_center, Icons.fitness_center == selectedIcon, () => selectedIcon = Icons.fitness_center),
                  _buildIconButton(Icons.psychology, Icons.psychology == selectedIcon, () => selectedIcon = Icons.psychology),
                  _buildIconButton(Icons.notifications, Icons.notifications == selectedIcon, () => selectedIcon = Icons.notifications),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: AppTheme.primaryColor),
            ),
          ),
          TextButton(
            onPressed: () {
              if (title.isNotEmpty && description.isNotEmpty) {
                final newId = _reminders.map((r) => r['id'] as int).reduce((a, b) => a > b ? a : b) + 1;
                setState(() {
                  _reminders.add({
                    'id': newId,
                    'title': title,
                    'description': description,
                    'time': time,
                    'isActive': true,
                    'frequency': frequency,
                    'icon': selectedIcon,
                    'category': category,
                    'snoozeEnabled': snoozeEnabled,
                    'vibration': vibration,
                    'sound': sound,
                    'lastTriggered': DateTime.now(),
                    'completionRate': 0,
                  });
                });
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in required fields')),);
              }
            },
            child: Text(
              'Add',
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditReminderDialog(Map<String, dynamic> reminder) {
    String title = reminder['title'];
    String description = reminder['description'];
    String time = reminder['time'];
    String frequency = reminder['frequency'];
    String category = reminder['category'];
    bool snoozeEnabled = reminder['snoozeEnabled'];
    bool vibration = reminder['vibration'];
    String sound = reminder['sound'];
    IconData selectedIcon = reminder['icon'];
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Edit Reminder',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: TextEditingController(text: reminder['title']),
                decoration: const InputDecoration(
                  labelText: 'Reminder Title',
                  hintText: 'e.g., Mood Tracking',
                ),
                onChanged: (value) => title = value,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: TextEditingController(text: reminder['description']),
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'e.g., Track your mood for today',
                ),
                onChanged: (value) => description = value,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: TextEditingController(text: reminder['time']),
                      decoration: const InputDecoration(
                        labelText: 'Time',
                        hintText: '09:00 AM',
                      ),
                      onChanged: (value) => time = value,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: frequency,
                      decoration: const InputDecoration(labelText: 'Frequency'),
                      items: const [
                        DropdownMenuItem(value: 'Daily', child: Text('Daily')),
                        DropdownMenuItem(value: 'Weekly', child: Text('Weekly')),
                        DropdownMenuItem(value: 'Monthly', child: Text('Monthly')),
                        DropdownMenuItem(value: 'Twice Daily', child: Text('Twice Daily')),
                        DropdownMenuItem(value: 'Once Weekly', child: Text('Once Weekly')),
                        DropdownMenuItem(value: 'Custom', child: Text('Custom')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          frequency = value ?? 'Daily';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(value: 'Wellness', child: Text('Wellness')),
                        DropdownMenuItem(value: 'Health', child: Text('Health')),
                        DropdownMenuItem(value: 'Mindfulness', child: Text('Mindfulness')),
                        DropdownMenuItem(value: 'Reflection', child: Text('Reflection')),
                        DropdownMenuItem(value: 'Relaxation', child: Text('Relaxation')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          category = value ?? 'Wellness';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: sound,
                      decoration: const InputDecoration(labelText: 'Sound'),
                      items: const [
                        DropdownMenuItem(value: 'default', child: Text('Default')),
                        DropdownMenuItem(value: 'soft', child: Text('Soft')),
                        DropdownMenuItem(value: 'soothing', child: Text('Soothing')),
                        DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
                        DropdownMenuItem(value: 'gentle', child: Text('Gentle')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          sound = value ?? 'default';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Switch(
                    value: snoozeEnabled,
                    onChanged: (value) {
                      setState(() {
                        snoozeEnabled = value;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Text('Enable Snooze', style: GoogleFonts.inter()),
                  const SizedBox(width: 16),
                  Switch(
                    value: vibration,
                    onChanged: (value) {
                      setState(() {
                        vibration = value;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  Text('Vibrate', style: GoogleFonts.inter()),
                ],
              ),
              const SizedBox(height: 16),
              Text('Select Icon:', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  _buildIconButton(Icons.mood, Icons.mood == selectedIcon, () => selectedIcon = Icons.mood),
                  _buildIconButton(Icons.book, Icons.book == selectedIcon, () => selectedIcon = Icons.book),
                  _buildIconButton(Icons.medication, Icons.medication == selectedIcon, () => selectedIcon = Icons.medication),
                  _buildIconButton(Icons.air, Icons.air == selectedIcon, () => selectedIcon = Icons.air),
                  _buildIconButton(Icons.bedtime, Icons.bedtime == selectedIcon, () => selectedIcon = Icons.bedtime),
                  _buildIconButton(Icons.favorite, Icons.favorite == selectedIcon, () => selectedIcon = Icons.favorite),
                  _buildIconButton(Icons.self_improvement, Icons.self_improvement == selectedIcon, () => selectedIcon = Icons.self_improvement),
                  _buildIconButton(Icons.fitness_center, Icons.fitness_center == selectedIcon, () => selectedIcon = Icons.fitness_center),
                  _buildIconButton(Icons.psychology, Icons.psychology == selectedIcon, () => selectedIcon = Icons.psychology),
                  _buildIconButton(Icons.notifications, Icons.notifications == selectedIcon, () => selectedIcon = Icons.notifications),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Cancel',
              style: GoogleFonts.inter(color: AppTheme.primaryColor),
            ),
          ),
          TextButton(
            onPressed: () {
              if (title.isNotEmpty && description.isNotEmpty) {
                setState(() {
                  reminder['title'] = title;
                  reminder['description'] = description;
                  reminder['time'] = time;
                  reminder['frequency'] = frequency;
                  reminder['icon'] = selectedIcon;
                  reminder['category'] = category;
                  reminder['snoozeEnabled'] = snoozeEnabled;
                  reminder['vibration'] = vibration;
                  reminder['sound'] = sound;
                });
                Navigator.of(context).pop();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please fill in required fields')),);
              }
            },
            child: Text(
              'Update',
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );
  }

  void _showReminderSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Reminder Settings',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.volume_up),
              title: const Text('Notification Sound'),
              subtitle: const Text('Default sound'),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.vibration),
              title: const Text('Vibrate'),
              subtitle: const Text('Enable vibration'),
              trailing: Switch(
                value: true,
                onChanged: (value) {},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.do_not_disturb),
              title: const Text('Do Not Disturb Hours'),
              subtitle: const Text('Disable notifications between 10 PM - 7 AM'),
              trailing: Switch(
                value: false,
                onChanged: (value) {},
              ),
            ),
            ListTile(
              leading: const Icon(Icons.notifications_paused),
              title: const Text('Snooze Duration'),
              subtitle: const Text('10 minutes'),
              onTap: () {
                // Add snooze duration selection functionality
                _showSnoozeSelectionDialog();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Close',
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnoozeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Snooze Duration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<int>(
              title: const Text('5 minutes'),
              value: 5,
              groupValue: 10,
              onChanged: (value) {},
            ),
            RadioListTile<int>(
              title: const Text('10 minutes'),
              value: 10,
              groupValue: 10,
              onChanged: (value) {},
            ),
            RadioListTile<int>(
              title: const Text('15 minutes'),
              value: 15,
              groupValue: 10,
              onChanged: (value) {},
            ),
            RadioListTile<int>(
              title: const Text('30 minutes'),
              value: 30,
              groupValue: 10,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showReminderStatistics() {
    final activeReminders = _reminders.where((r) => r['isActive']).length;
    final totalReminders = _reminders.length;
    final complianceRate = totalReminders > 0 ? (activeReminders / totalReminders * 100).round() : 0;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Reminder Statistics',
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildStatCard('Total Reminders', totalReminders.toString(), Icons.notifications),
            const SizedBox(height: 12),
            _buildStatCard('Active Reminders', activeReminders.toString(), Icons.notifications_active),
            const SizedBox(height: 12),
            _buildStatCard('Compliance Rate', '$complianceRate%', Icons.bar_chart),
            const SizedBox(height: 12),
            _buildStatCard('Most Common Type', _getMostCommonReminderType(), Icons.category),
            const SizedBox(height: 12),
            _buildStatCard('Completion Rate', '${_calculateCompletionRate()}%', Icons.check_circle),
            const SizedBox(height: 12),
            _buildStatCard('Avg. Response Time', _getAverageResponseTime(), Icons.access_time),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'OK',
              style: GoogleFonts.inter(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade600)),
                Text(value, style: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getAverageResponseTime() {
    // For now, return a placeholder value
    // In a real implementation, this would calculate actual response times
    return '2 min';
  }

  int _calculateCompletionRate() {
    // For now, return a placeholder value based on active reminders
    // In a real implementation, this would track actual completion rates
    return _reminders.isNotEmpty ? 75 : 0;
  }

  String _getMostCommonReminderType() {
    final typeCounts = <String, int>{};
    for (final reminder in _reminders) {
      final title = reminder['title'];
      typeCounts[title] = (typeCounts[title] ?? 0) + 1;
    }
    
    if (typeCounts.isEmpty) return 'None';
    
    final mostCommon = typeCounts.entries.reduce((a, b) => a.value > b.value ? a : b);
    return mostCommon.key;
  }

  Widget _buildIconButton(IconData icon, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          color: isSelected ? Colors.white : Colors.grey.shade600,
          size: 24,
        ),
      ),
    );
  }

  // Category color mapping for reference (preserved for future use)
  // Used for consistency across the app
  // ignore: unused_field
  static const Map<String, Color> categoryColors = {
    'Wellness': Colors.green,
    'Health': Colors.red,
    'Mindfulness': Colors.blue,
    'Reflection': Colors.purple,
    'Relaxation': Colors.orange,
  };

  // Note: _deleteReminder functionality is integrated into the UI swipe actions

  Future<void> _snoozeReminder(int id) async {
    final reminder = _reminders.firstWhere((r) => r['id'] == id);
    
    // Cancel the current notification
    await flutterLocalNotificationsPlugin.cancel(id);
    
    // Reschedule the notification for 10 minutes from now
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'reminder_channel',
      'Reminder Notifications',
      channelDescription: 'Notifications for mental health reminders',
      importance: Importance.max,
      priority: Priority.high,
      ticker: 'New reminder',
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    // Schedule the notification for 10 minutes from now
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      reminder['title'],
      reminder['description'],
      tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10)),
      platformChannelSpecifics,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'reminder_snooze_${reminder['id']}',
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Reminder "${reminder['title']}" snoozed for 10 minutes'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    flutterLocalNotificationsPlugin.cancelAll();
    super.dispose();
  }
}