import 'package:emp_manage_system/screens/commons/kanban_task/board_task.dart';
import 'package:flutter/material.dart';
import 'package:appflowy_board/appflowy_board.dart';

class KanbanBoardPage extends StatefulWidget {
  const KanbanBoardPage({Key? key}) : super(key: key);

  @override
  _KanbanBoardPageState createState() => _KanbanBoardPageState();
}

class _KanbanBoardPageState extends State<KanbanBoardPage> {
  final AppFlowyBoardController controller = AppFlowyBoardController(
    onMoveGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {
      debugPrint('Move item from $fromIndex to $toIndex');
    },
    onMoveGroupItem: (groupId, fromIndex, toIndex) {
      debugPrint('Move $groupId:$fromIndex to $groupId:$toIndex');
    },
    onMoveGroupItemToGroup: (fromGroupId, fromIndex, toGroupId, toIndex) {
      debugPrint('Move $fromGroupId:$fromIndex to $toGroupId:$toIndex');
    },
  );

  late AppFlowyBoardScrollController boardController;

  @override
  void initState() {
    super.initState();
    boardController = AppFlowyBoardScrollController();
    initializeBoard();
  }

  void initializeBoard() {
    final group1 = AppFlowyGroupData(id: "To Do", name: "To Do", items: [
      TaskItem(Task(
        id: '1',
        title: "Implement login screen",
        description: "Create a login screen with email and password fields",
        createdAt: DateTime.now(),
        modifiedAt: DateTime.now(),
        assignedTo: "John Doe",
        assignedBy: "Project Manager",
        status: "To Do",
        timeLimit: Duration(days: 2),
      )),
      TaskItem(Task(
        id: '2',
        title: "Design UI mockups",
        description: "Create mockups for the main app screens",
        createdAt: DateTime.now(),
        modifiedAt: DateTime.now(),
        assignedTo: "Jane Smith",
        assignedBy: "Project Manager",
        status: "To Do",
        timeLimit: Duration(days: 3),
      )),
    ]);

    final group2 = AppFlowyGroupData(
      id: "In_Progress",
      name: "In Progress",
      items: <AppFlowyGroupItem>[
        TaskItem(Task(
          id: '3',
          title: "Implement API integration",
          description: "Integrate the app with the backend API",
          createdAt: DateTime.now(),
          modifiedAt: DateTime.now(),
          assignedTo: "Mike Johnson",
          assignedBy: "Tech Lead",
          status: "In Progress",
          timeLimit: Duration(days: 5),
        )),
      ],
    );

    controller.addGroup(group1);
    controller.addGroup(group2);
  }

  void _addNewGroup() {
    final newGroup = AppFlowyGroupData(
      id: 'New Group',
      name: 'New Group',
      items: [],
    );
    controller.addGroup(newGroup);
  }

  void _addNewTask(AppFlowyGroupData group) {
    final newTask = TaskItem(Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: "New Task",
      description: "Task description",
      createdAt: DateTime.now(),
      modifiedAt: DateTime.now(),
      assignedTo: "New Assignee",
      assignedBy: "Project Manager",
      status: group.id,
      timeLimit: Duration(days: 1),
    ));
    // controller.getGroupController(group.id)!.addItem(newTask);
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final double columnWidth = screenWidth * 0.9;
    final double sideMargin = screenWidth * 0.05;
    final double columnHeight = screenHeight * 0.8;

    final config = AppFlowyBoardConfig(
      stretchGroupHeight: false,
      groupCornerRadius: 5,
      boardCornerRadius: 10,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text('Kanban Board'),
        actions: [
          IconButton(
            icon: Icon(Icons.add_box),
            onPressed: _addNewGroup,
          ),
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            SizedBox(width: sideMargin),
            SizedBox(
              width: columnWidth,
              child: AppFlowyBoard(
                controller: controller,
                cardBuilder: (context, group, groupItem) {
                  return AppFlowyGroupCard(
                    key: ValueKey(groupItem.id),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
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
                      _addNewTask(columnData);
                    },
                  );
                },
                headerBuilder: (context, columnData) {
                  return AppFlowyGroupHeader(
                    icon: const Icon(Icons.lightbulb_circle),
                    title: SizedBox(
                      width: columnWidth * 0.6,
                      child: TextField(
                        controller: TextEditingController()
                          ..text = columnData.headerData.groupName,
                        onSubmitted: (val) {
                          controller
                              .getGroupController(columnData.headerData.groupId)!
                              .updateGroupName(val);
                        },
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
            ),
            SizedBox(width: sideMargin),
          ],
        ),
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
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueAccent),
            ),
            SizedBox(height: 8),
            Text(
              task.description,
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Assigned to: ${task.assignedTo}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                Text(
                  'Due: ${_formatDuration(task.timeLimit)}',
                  style: TextStyle(fontSize: 12, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inDays > 0) {
      return '${duration.inDays}d';
    } else if (duration.inHours > 0) {
      return '${duration.inHours}h';
    } else {
      return '${duration.inMinutes}m';
    }
  }
}

class TaskItem extends AppFlowyGroupItem {
  final Task task;

  TaskItem(this.task);

  @override
  String get id => task.id ?? '';
}
