import 'package:flutter/material.dart';
import 'package:appflowy_board/appflowy_board.dart';
import 'package:uuid/uuid.dart';

class KanbanBoardPage extends StatefulWidget {
  const KanbanBoardPage({Key? key}) : super(key: key);

  @override
  _KanbanBoardPageState createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  late AppFlowyBoardController controller;
  late AppFlowyBoardScrollController boardController;
  late List<AppFlowyGroupData> groupData = [];

  @override
  void initState() {
    super.initState();
    boardController = AppFlowyBoardScrollController();
    _initializeBoard();
    _initializeController();
  }

  void _initializeBoard() {
    groupData = [
      _createGroup('To Do', [
        Task(title: 'Task 1', description: 'Description 1'),
        Task(title: 'Task 2', description: 'Description 2'),
      ]),
      _createGroup('In Progress', [
        Task(title: 'Task 3', description: 'Description 3'),
      ]),
      _createGroup('Done', []),
    ];
  }

  void _initializeController() {
    controller = AppFlowyBoardController(
      onMoveGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {
        setState(() {
          final movedGroup = groupData.removeAt(fromIndex);
          groupData.insert(toIndex, movedGroup);
        });
      },
      onMoveGroupItem: (groupId, fromIndex, toIndex) {
        setState(() {
          final group = groupData.firstWhere((g) => g.id == groupId);
          final movedItem = group.items.removeAt(fromIndex);
          group.items.insert(toIndex, movedItem);
        });
      },
      onMoveGroupItemToGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {
        setState(() {
          final fromGroup = groupData.firstWhere((g) => g.id == fromGroupId);
          final toGroup = groupData.firstWhere((g) => g.id == toGroupId);
          final movedItem = fromGroup.items.removeAt(fromIndex);
          toGroup.items.insert(toIndex, movedItem);
        });
      },
    );

    for (var group in groupData) {
      controller.addGroup(group);
    }
  }

  AppFlowyGroupData _createGroup(String name, List<Task> tasks) {
    return AppFlowyGroupData(
      id: const Uuid().v4(),
      name: name,
      items: tasks.map((task) => TaskItem(task)).toList(),
    );
  }

  void _addNewGroup(String groupName) {
    setState(() {
      final newGroup = _createGroup(groupName, []);
      groupData.add(newGroup);
      controller.addGroup(newGroup);
    });
  }

  void _addNewTask(String groupId, Task task) {
    setState(() {
      final group = groupData.firstWhere((g) => g.id == groupId);
      final newItem = TaskItem(task);
      group.items.add(newItem);
      controller.addGroupItem(groupId, newItem);
    });
  }

  void _createNewBoard() {
    setState(() {
      groupData.clear();
      controller.clear();
      _initializeBoard();
      _initializeController();
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double columnWidth = screenWidth * 0.9;
    final double columnHeight = screenHeight * 0.8;

    final config = AppFlowyBoardConfig(
      stretchGroupHeight: false,
      groupCornerRadius: 5,
      boardCornerRadius: 10,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kanban Board'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box),
            onPressed: _createNewBoard,
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              _addNewGroup('New Group');
            },
          ),
        ],
      ),
      body: AppFlowyBoard(
        controller: controller,
        cardBuilder: (context, group, groupItem) {
          return AppFlowyGroupCard(
            key: ValueKey(groupItem.id),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 3,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: _buildCard(groupItem),
          );
        },
        boardScrollController: boardController,
        footerBuilder: (context, columnData) {
          return AppFlowyGroupFooter(
            icon: const Icon(Icons.add, size: 20),
            title: const Text('New Task'),
            height: 50,
            margin: config.groupBodyPadding,
            onAddButtonClick: () {
              _addNewTask(
                columnData.headerData.groupId,
                Task(title: "New Task", description: "Description"),
              );
            },
          );
        },
        headerBuilder: (context, columnData) {
          return AppFlowyGroupHeader(
            icon: const Icon(Icons.lightbulb_sharp),
            title: Expanded(
              child: TextField(
                controller: TextEditingController()
                  ..text = columnData.headerData.groupName,
                onSubmitted: (val) {
                  setState(() {
                    controller.updateGroupName(
                        columnData.headerData.groupId, val);
                  });
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            addIcon: const Icon(Icons.add, size: 20),
            moreIcon: const Icon(Icons.more_horiz, size: 20),
            height: 50,
            margin: config.groupBodyPadding,
          );
        },
        groupConstraints: BoxConstraints(
          minWidth: columnWidth,
          maxWidth: columnWidth,
          minHeight: columnHeight,
          maxHeight: columnHeight,
        ),
        config: config,
      ),
    );
  }

  Widget _buildCard(AppFlowyGroupItem item) {
    if (item is TaskItem) {
      return TaskCard(task: item.task);
    }
    throw UnimplementedError();
  }
}

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
      ),
      elevation: 3,
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueAccent),
            ),
            const SizedBox(height: 8),
            Text(
              task.description,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text(
              'Created: ${task.createdAt}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }
}

class TaskItem extends AppFlowyGroupItem {
  final Task task;

  TaskItem(this.task);

  @override
  String get id => task.id ?? const Uuid().v4();
}

class Task {
  String? id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime? modifiedAt;
  final String? assignedTo;
  final String? assignedBy;
  final String? status;
  final Duration? timeLimit;

  Task({
    this.id,
    required this.title,
    required this.description,
    DateTime? createdAt,
    this.modifiedAt,
    this.assignedTo,
    this.assignedBy,
    this.status,
    this.timeLimit,
  }) : createdAt = createdAt ?? DateTime.now();
}

extension AppFlowyBoardControllerExtension on AppFlowyBoardController {
  void deleteGroup(String groupId) {
    final index = groupDatas.indexWhere((group) => group.id == groupId);
    if (index != -1) {
      groupDatas.removeAt(index);
    }
  }

  void updateGroupName(String groupId, String newName) {
    final index = groupDatas.indexWhere((group) => group.id == groupId);
    if (index != -1) {
      final updatedGroup = AppFlowyGroupData(
        id: groupDatas[index].id,
        name: newName,
        items: groupDatas[index].items,
      );
      groupDatas[index] = updatedGroup;
    }
  }
}
