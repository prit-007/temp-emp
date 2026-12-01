import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';

class CalendarEvent {
  final String id;
  final String companyId;
  final String title;
  final String? description;
  final String eventType;
  final String startDate;
  final String? endDate;
  final bool isAllDay;
  final String color;
  final String? createdBy;
  final String? createdAt;

  CalendarEvent({
    required this.id,
    required this.companyId,
    required this.title,
    this.description,
    required this.eventType,
    required this.startDate,
    this.endDate,
    this.isAllDay = true,
    this.color = '#3B82F6',
    this.createdBy,
    this.createdAt,
  });

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] ?? '',
      companyId: json['company_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      eventType: json['event_type'] ?? 'general',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'],
      isAllDay: json['is_all_day'] ?? true,
      color: json['color'] ?? '#3B82F6',
      createdBy: json['created_by'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'event_type': eventType,
      'start_date': startDate,
      'end_date': endDate,
      'is_all_day': isAllDay,
      'color': color,
    };
  }
}

final calendarEventsProvider = FutureProvider<List<CalendarEvent>>((ref) async {
  final api = ref.watch(apiClientProvider);
  final response = await api.get(ApiEndpoints.calendarEvents);
  final data = response.data as List? ?? [];
  return data
      .map((e) => CalendarEvent.fromJson(Map<String, dynamic>.from(e)))
      .toList();
});

class CalendarService {
  final ApiClient api;

  CalendarService(this.api);

  Future<List<CalendarEvent>> getEvents() async {
    final response = await api.get(ApiEndpoints.calendarEvents);
    final data = response.data as List? ?? [];
    return data
        .map((e) => CalendarEvent.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<CalendarEvent> createEvent({
    required String title,
    String? description,
    required String eventType,
    required String startDate,
    String? endDate,
    bool isAllDay = true,
    String color = '#3B82F6',
  }) async {
    final response = await api.post(ApiEndpoints.calendarEvents, data: {
      'title': title,
      'description': description,
      'event_type': eventType,
      'start_date': startDate,
      'end_date': endDate,
      'is_all_day': isAllDay,
      'color': color,
    });
    return CalendarEvent.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> updateEvent(String id, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.calendarEvents}/$id', data: updates);
  }

  Future<void> deleteEvent(String id) async {
    await api.delete('${ApiEndpoints.calendarEvents}/$id');
  }
}

final calendarServiceProvider = Provider<CalendarService>((ref) {
  return CalendarService(ref.watch(apiClientProvider));
});
