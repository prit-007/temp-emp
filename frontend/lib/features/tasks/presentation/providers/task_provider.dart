import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/auth/presentation/providers/auth_provider.dart';
import 'package:emp_manage_system/features/tasks/data/models/task_model.dart';

final taskServiceProvider = Provider<TaskService>((ref) {
  return TaskService(ref.watch(apiClientProvider));
});

final myTasksProvider = FutureProvider<List<TaskModel>>((ref) async {
  final service = ref.watch(taskServiceProvider);
  return service.getMyTasks();
});

final teamTasksProvider = FutureProvider.family<List<TaskModel>, List<String>>((ref, memberIds) async {
  final service = ref.watch(taskServiceProvider);
  return service.getTeamTasks(memberIds);
});

final createTaskProvider = FutureProvider.family<void, CreateTaskRequest>((ref, request) async {
  final service = ref.watch(taskServiceProvider);
  await service.createTask(request);
  ref.invalidate(myTasksProvider);
});

class TaskService {
  final ApiClient api;

  TaskService(this.api);

  Future<List<TaskModel>> getMyTasks() async {
    final response = await api.get(ApiEndpoints.myTasks);
    final data = response.data as List;
    return data.map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<TaskModel>> getTeamTasks(List<String> memberIds) async {
    final response = await api.get(
      ApiEndpoints.teamTasks,
      queryParameters: {'member_ids': memberIds.join(',')},
    );
    final data = response.data as List;
    return data.map((e) => TaskModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<TaskModel> getTask(String taskId) async {
    final response = await api.get('${ApiEndpoints.tasks}/$taskId');
    return TaskModel.fromJson(Map<String, dynamic>.from(response.data));
  }

  Future<void> createTask(CreateTaskRequest request) async {
    await api.post(ApiEndpoints.tasks, data: request.toJson());
  }

  Future<void> updateTaskStatus(String taskId, String status) async {
    await api.patch('${ApiEndpoints.tasks}/$taskId/status', data: {'status': status});
  }

  Future<void> updateTask(String taskId, Map<String, dynamic> updates) async {
    await api.patch('${ApiEndpoints.tasks}/$taskId', data: updates);
  }

  Future<void> deleteTask(String taskId) async {
    await api.delete('${ApiEndpoints.tasks}/$taskId');
  }

  Future<void> logTime(String taskId, double hours) async {
    await api.post('${ApiEndpoints.tasks}/$taskId/time', data: {'hours': hours});
  }
}

class CreateTaskRequest {
  final String title;
  final String? description;
  final String assignedTo;
  final String? priority;
  final String? deadline;
  final double? estimatedHours;
  final String? category;

  CreateTaskRequest({
    required this.title,
    this.description,
    required this.assignedTo,
    this.priority,
    this.deadline,
    this.estimatedHours,
    this.category,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        if (description != null) 'description': description,
        'assigned_to': assignedTo,
        if (priority != null) 'priority': priority,
        if (deadline != null) 'deadline': deadline,
        if (estimatedHours != null) 'estimated_hours': estimatedHours,
        if (category != null) 'category': category,
      };
}
