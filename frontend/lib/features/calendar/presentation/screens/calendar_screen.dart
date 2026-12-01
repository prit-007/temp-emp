import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';

import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final String eventType;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isAllDay;
  final String color;

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.eventType,
    required this.startDate,
    this.endDate,
    this.isAllDay = true,
    this.color = '#3B82F6',
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      eventType: json['event_type'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: json['end_date'] != null
          ? DateTime.parse(json['end_date'] as String)
          : null,
      isAllDay: json['is_all_day'] as bool? ?? true,
      color: json['color'] as String? ?? '#3B82F6',
    );
  }

  Color get eventColor {
    try {
      return Color(int.parse(color.replaceAll('#', '0xFF')));
    } catch (_) {
      return Colors.blue;
    }
  }
}

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  List<CalendarEvent> _events = [];
  bool _isLoading = false;
  Map<DateTime, List<CalendarEvent>> _eventMap = {};

  @override
  void initState() {
    super.initState();
    _selectedDay = DateTime.now();
    _loadEvents();
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final firstDay = DateTime(_focusedDay.year, _focusedDay.month, 1);
      final lastDay = DateTime(_focusedDay.year, _focusedDay.month + 1, 0);

      final response = await apiClient.get(
        ApiEndpoints.calendarEvents,
        queryParameters: {
          'start_date': DateFormat('yyyy-MM-dd').format(firstDay),
          'end_date': DateFormat('yyyy-MM-dd').format(lastDay),
        },
      );

      final data = response.data['data'] as List<dynamic>;
      final events = data
          .map((e) => CalendarEvent.fromJson(e as Map<String, dynamic>))
          .toList();

      final Map<DateTime, List<CalendarEvent>> map = {};
      for (final event in events) {
        final date = DateTime(
            event.startDate.year, event.startDate.month, event.startDate.day);
        map.putIfAbsent(date, () => []).add(event);
        if (event.endDate != null) {
          DateTime current = date.add(const Duration(days: 1));
          final end = DateTime(
              event.endDate!.year, event.endDate!.month, event.endDate!.day);
          while (current.isBefore(end) || current.isAtSameMomentAs(end)) {
            map.putIfAbsent(current, () => []).add(event);
            current = current.add(const Duration(days: 1));
          }
        }
      }

      setState(() {
        _events = events;
        _eventMap = map;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load events: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    final key = DateTime(day.year, day.month, day.day);
    return _eventMap[key] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final selectedEvents =
        _selectedDay != null ? _getEventsForDay(_selectedDay!) : [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Company Calendar'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateEventDialog,
            tooltip: 'Add Event',
          ),
        ],
      ),
      body: Column(
        children: [
          TableCalendar<CalendarEvent>(
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getEventsForDay,
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() => _calendarFormat = format);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
              _loadEvents();
            },
            calendarStyle: CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
              todayDecoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.5),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: HeaderStyle(
              formatButtonDecoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).primaryColor),
                borderRadius: BorderRadius.circular(20),
              ),
              formatButtonTextStyle:
                  TextStyle(color: Theme.of(context).primaryColor),
            ),
          ),
          const Divider(),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : selectedEvents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.event_busy,
                                size: 48, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text(
                              'No events on ${DateFormat('MMM d, yyyy').format(_selectedDay!)}',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: selectedEvents.length,
                        itemBuilder: (context, index) {
                          final event = selectedEvents[index];
                          return _buildEventCard(event);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventCard(CalendarEvent event) {
    final typeIcons = {
      'holiday': Icons.beach_access,
      'birthday': Icons.cake,
      'meeting': Icons.meeting_room,
      'leave': Icons.event_busy,
      'deadline': Icons.flag,
      'general': Icons.event,
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: event.eventColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            typeIcons[event.eventType] ?? Icons.event,
            color: event.eventColor,
            size: 24,
          ),
        ),
        title: Text(event.title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.description.isNotEmpty) Text(event.description),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.label, size: 12, color: Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  event.eventType.toUpperCase(),
                  style: TextStyle(
                      fontSize: 11,
                      color: event.eventColor,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        trailing: event.endDate != null
            ? Text(
                '${DateFormat('MMM d').format(event.startDate)} - ${DateFormat('MMM d').format(event.endDate!)}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              )
            : Text(
                DateFormat('MMM d').format(event.startDate),
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
      ),
    );
  }

  void _showCreateEventDialog() {
    showDialog(
      context: context,
      builder: (context) =>
          _CreateEventDialog(apiClient: ref.read(apiClientProvider)),
    ).then((result) {
      if (result == true) _loadEvents();
    });
  }
}

class _CreateEventDialog extends StatefulWidget {
  final ApiClient apiClient;
  const _CreateEventDialog({required this.apiClient});

  @override
  State<_CreateEventDialog> createState() => _CreateEventDialogState();
}

class _CreateEventDialogState extends State<_CreateEventDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  String _eventType = 'general';
  DateTime _startDate = DateTime.now();
  DateTime? _endDate;
  bool _isAllDay = true;
  bool _isLoading = false;

  final _eventTypes = [
    'general',
    'holiday',
    'birthday',
    'meeting',
    'deadline',
    'leave'
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : (_endDate ?? _startDate),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStart)
          _startDate = picked;
        else
          _endDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await widget.apiClient.post(
        ApiEndpoints.calendarEvents,
        data: {
          'title': _titleController.text.trim(),
          'description': _descController.text.trim(),
          'event_type': _eventType,
          'start_date': DateFormat('yyyy-MM-dd').format(_startDate),
          'end_date': _endDate != null
              ? DateFormat('yyyy-MM-dd').format(_endDate!)
              : null,
          'is_all_day': _isAllDay,
        },
      );

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event created successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create event: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Create Event'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                    labelText: 'Title', border: OutlineInputBorder()),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Title is required' : null,
                autofocus: true,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(
                    labelText: 'Description', border: OutlineInputBorder()),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _eventType,
                decoration: const InputDecoration(
                    labelText: 'Event Type', border: OutlineInputBorder()),
                items: _eventTypes
                    .map((t) => DropdownMenuItem(
                        value: t,
                        child: Text(t[0].toUpperCase() + t.substring(1))))
                    .toList(),
                onChanged: (v) => setState(() => _eventType = v!),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectDate(true),
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(DateFormat('MMM d, yyyy').format(_startDate)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _selectDate(false),
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(_endDate != null
                          ? DateFormat('MMM d, yyyy').format(_endDate!)
                          : 'End'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                title: const Text('All Day'),
                value: _isAllDay,
                onChanged: (v) => setState(() => _isAllDay = v),
                dense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel')),
        ElevatedButton(
          onPressed: _isLoading ? null : _submit,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Create'),
        ),
      ],
    );
  }
}
