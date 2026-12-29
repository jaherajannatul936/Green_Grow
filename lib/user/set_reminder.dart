import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import 'package:supabase_flutter/supabase_flutter.dart';

class WaterReminderScreen extends StatefulWidget {
  const WaterReminderScreen({super.key});

  @override
  State<WaterReminderScreen> createState() => _WaterReminderScreenState();
}

class _WaterReminderScreenState extends State<WaterReminderScreen> {
  final supabase = Supabase.instance.client;
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  String? selectedType;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  List<Map<String, dynamic>> upcomingReminders = [];
  Timer? _timer;
  bool _isSaving = false;
  bool _notificationsReady = false;

  @override
  void initState() {
    super.initState();
    _initializeNotifications();
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (mounted) _removeExpiredReminders();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _initializeNotifications() async {
    tz.initializeTimeZones();
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );
    try {
      await _notificationsPlugin.initialize(settings);
      _notificationsReady = true;
    } catch (error) {
      debugPrint('Notification initialization failed: $error');
    }
    await _loadReminders();
  }

  Future<void> _loadReminders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    try {
      final rows = await supabase
          .from('reminders')
          .select()
          .eq('user_id', user.id)
          .eq('active', true)
          .order('scheduled_at');
      final loaded = <Map<String, dynamic>>[];
      for (final row in rows) {
        final scheduledAt = DateTime.parse(
          row['scheduled_at'].toString(),
        ).toLocal();
        if (scheduledAt.isBefore(DateTime.now())) {
          await supabase
              .from('reminders')
              .update({'active': false})
              .eq('id', row['id'])
              .eq('user_id', user.id);
          continue;
        }
        final item = {
          ...row,
          'title': row['reminder_type'],
          'dateTime': scheduledAt,
          'displayTime': _displayTime(scheduledAt),
        };
        loaded.add(item);
        if (_notificationsReady) {
          try {
            await _scheduleNotification(
              row['reminder_type'].toString(),
              scheduledAt,
            );
          } catch (error) {
            debugPrint('Could not restore reminder notification: $error');
          }
        }
      }
      if (mounted) setState(() => upcomingReminders = loaded);
    } catch (error) {
      debugPrint('Reminder load failed: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load saved reminders: $error')),
        );
      }
    }
  }

  String _displayTime(DateTime dateTime) =>
      '${dateTime.day}/${dateTime.month}/${dateTime.year} at '
      '${dateTime.hour.toString().padLeft(2, '0')}:'
      '${dateTime.minute.toString().padLeft(2, '0')}';

  Future<void> _scheduleNotification(String title, DateTime dateTime) async {
    if (!_notificationsReady) {
      throw StateError('Local notifications are unavailable on this device.');
    }
    final scheduledAt = tz.TZDateTime.from(dateTime, tz.local);
    await _notificationsPlugin
        .zonedSchedule(
          dateTime.millisecondsSinceEpoch ~/ 1000,
          'Plant Care Alert',
          'It is time for: $title',
          scheduledAt,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'reminder_channel',
              'Reminders',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        )
        .timeout(const Duration(seconds: 5));
  }

  Future<void> _removeExpiredReminders() async {
    final user = supabase.auth.currentUser;
    if (user == null) return;
    final expired = upcomingReminders.where((reminder) {
      final DateTime reminderTime = reminder['dateTime'];
      return reminderTime.isBefore(DateTime.now());
    }).toList();
    for (final reminder in expired) {
      try {
        await supabase
            .from('reminders')
            .update({'active': false})
            .eq('id', reminder['id'])
            .eq('user_id', user.id);
        await _notificationsPlugin.cancel(
          (reminder['dateTime'] as DateTime).millisecondsSinceEpoch ~/ 1000,
        );
        if (mounted) {
          setState(() => upcomingReminders.remove(reminder));
        }
      } catch (error) {
        debugPrint('Could not deactivate expired reminder: $error');
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _saveReminder() async {
    if (_isSaving) return;
    if (selectedType == null || selectedDate == null || selectedTime == null) {
      _showMessage('Please fill all fields!');
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      _showMessage('Please sign in to save reminders.');
      return;
    }

    final fullDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      selectedTime!.minute,
    );
    if (fullDateTime.isBefore(DateTime.now())) {
      _showMessage('Please select a future time!');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final reminderType = selectedType!;
      final row = await supabase
          .from('reminders')
          .insert({
            'user_id': user.id,
            'reminder_type': reminderType,
            'scheduled_at': fullDateTime.toUtc().toIso8601String(),
            'message': 'It is time for: $reminderType',
            'active': true,
          })
          .select()
          .single();

      if (!mounted) return;
      setState(() {
        upcomingReminders.add({
          ...row,
          'title': reminderType,
          'dateTime': fullDateTime,
          'displayTime': _displayTime(fullDateTime),
        });
        upcomingReminders.sort(
          (a, b) =>
              (a['dateTime'] as DateTime).compareTo(b['dateTime'] as DateTime),
        );
        selectedType = null;
        selectedDate = null;
        selectedTime = null;
      });

      try {
        await _scheduleNotification(reminderType, fullDateTime);
        _showMessage('Reminder saved and scheduled.');
      } catch (error) {
        debugPrint('Reminder notification scheduling failed: $error');
        _showMessage(
          'Reminder was saved, but its notification could not be scheduled: $error',
        );
      }
    } catch (error) {
      debugPrint('Reminder save failed: $error');
      _showMessage('Could not save reminder: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => selectedDate = picked);
  }

  Future<void> _selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => selectedTime = picked);
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryGreen = Color(0xFF00A844);
    const Color titleBlue = Color(0xFF002B49);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(top: 60, bottom: 30, left: 10),
              decoration: const BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Text(
                    "Set Reminder",
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputCard(
                    label: "Reminder Type",
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: selectedType,
                      hint: const Text("Choose type"),
                      underline: const SizedBox(),
                      items: ["Watering", "Fertilizing", "Pruning"]
                          .map(
                            (t) => DropdownMenuItem(value: t, child: Text(t)),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => selectedType = val),
                    ),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: _selectDate,
                    child: _buildInputCard(
                      label: "Date",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null
                                ? "Select Date"
                                : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                          ),
                          const Icon(Icons.calendar_month, color: primaryGreen),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  GestureDetector(
                    onTap: _selectTime,
                    child: _buildInputCard(
                      label: "Time",
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedTime == null
                                ? "Select Time"
                                : selectedTime!.format(context),
                          ),
                          const Icon(Icons.access_time, color: primaryGreen),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      onPressed: _isSaving ? null : _saveReminder,
                      child: Text(
                        _isSaving ? "Saving..." : "Save Reminder",
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 35),
                  Text(
                    "Upcoming Reminders",
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: titleBlue,
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (upcomingReminders.isEmpty)
                    const Center(
                      child: Text(
                        "No active reminders",
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  else
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: upcomingReminders.length,
                      itemBuilder: (context, index) {
                        final item = upcomingReminders[index];
                        return _buildListItem(
                          item['title'] ?? "Reminder",
                          item['displayTime'] ?? "Time not set",
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard({required String label, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }

  Widget _buildListItem(String title, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Colors.green.shade50,
            child: Icon(
              title == "Watering" ? Icons.water_drop : Icons.eco,
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              Text(
                time,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
