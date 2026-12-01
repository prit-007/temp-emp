import 'package:emp_manage_system/core/api/api_client.dart';
import 'package:emp_manage_system/core/api/endpoints.dart';
import 'package:emp_manage_system/features/tasks/data/models/task_model.dart';

class TaskRepository {
  final ApiClient api;

  TaskRepository(this.api);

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

  Future<TaskModel> createTask({
    required String title,
    required String assignedTo,
    required String createdBy,
    String? description,
    String? priority,
    String? deadline,
    double? estimatedHours,
    String? category,
  }) async {
    final response = await api.post(ApiEndpoints.tasks, data: {
      'title': title,
      'assigned_to': assignedTo,
      'created_by': createdBy,
      if (description != null) 'description': description,
      if (priority != null) 'priority': priority,
      if (deadline != null) 'deadline': deadline,
      if (estimatedHours != null) 'estimated_hours': estimatedHours,
      if (category != null) 'category': category,
    });

    return TaskModel.fromJson(Map<String, dynamic>.from(response.data));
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
