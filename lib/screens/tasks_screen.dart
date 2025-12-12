import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:crm_app/providers/task_provider.dart';
import 'package:crm_app/models/task.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({Key? key}) : super(key: key);

  @override
  _TasksScreenState createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Задачи'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddTaskDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildStatusFilter(taskProvider),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => taskProvider.loadTasks(),
              child: _buildContent(taskProvider),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilter(TaskProvider provider) {
    final List<Map<String, dynamic>> statuses = [
      {'value': 'all', 'label': 'Все', 'color': Colors.grey},
      {'value': 'todo', 'label': 'К выполнению', 'color': Colors.grey},
      {'value': 'in_progress', 'label': 'В работе', 'color': Colors.blue},
      {'value': 'done', 'label': 'Выполнено', 'color': Colors.green},
      {'value': 'cancelled', 'label': 'Отменено', 'color': Colors.red},
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: statuses.map((status) {
          final isSelected = provider.filterStatus == status['value'];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(status['label'] as String),
              selected: isSelected,
              onSelected: (_) {
                provider.setFilterStatus(status['value'] as String);
              },
              backgroundColor: isSelected
                  ? status['color'] as Color
                  : Colors.grey[200],
              selectedColor: status['color'] as Color,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildContent(TaskProvider provider) {
    if (provider.isLoading && provider.tasks.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && provider.tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(provider.error!),
            ElevatedButton(
              onPressed: () => provider.loadTasks(),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (provider.tasks.isEmpty) {
      return const Center(
        child: Text('Нет задач'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.tasks.length,
      itemBuilder: (context, index) {
        final task = provider.tasks[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: task.statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Icon(
                  _getStatusIcon(task.status),
                  color: task.statusColor,
                ),
              ),
            ),
            title: Text(
              task.title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                if (task.clientName != null) Text('Клиент: ${task.clientName}'),
                if (task.dealTitle != null) Text('Сделка: ${task.dealTitle}'),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: task.statusColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task.statusText,
                        style: TextStyle(
                          color: task.statusColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: task.priorityColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        task.priorityText,
                        style: TextStyle(
                          color: task.priorityColor,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      task.formattedDueDate,
                      style: TextStyle(
                        fontSize: 12,
                        color: task.isOverdue ? Colors.red : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.more_vert),
              onPressed: () {
                _showTaskActions(context, task, provider);
              },
            ),
            onTap: () {
              _showTaskDetails(context, task);
            },
          ),
        );
      },
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'todo':
        return Icons.check_box_outline_blank;
      case 'in_progress':
        return Icons.hourglass_bottom;
      case 'done':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.help_outline;
    }
  }

  void _showAddTaskDialog(BuildContext context) {
    final _formKey = GlobalKey<FormState>();
    final _titleController = TextEditingController();
    final _descriptionController = TextEditingController();
    String _priority = 'medium';
    String _status = 'todo';
    DateTime? _dueDate;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Добавить задачу'),
          content: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Название задачи',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Введите название';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Описание',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _priority,
                    decoration: const InputDecoration(
                      labelText: 'Приоритет',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'low',
                        child: Text('Низкий'),
                      ),
                      DropdownMenuItem(
                        value: 'medium',
                        child: Text('Средний'),
                      ),
                      DropdownMenuItem(
                        value: 'high',
                        child: Text('Высокий'),
                      ),
                      DropdownMenuItem(
                        value: 'urgent',
                        child: Text('Срочный'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _priority = value;
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _status,
                    decoration: const InputDecoration(
                      labelText: 'Статус',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'todo',
                        child: Text('К выполнению'),
                      ),
                      DropdownMenuItem(
                        value: 'in_progress',
                        child: Text('В работе'),
                      ),
                      DropdownMenuItem(
                        value: 'done',
                        child: Text('Выполнено'),
                      ),
                      DropdownMenuItem(
                        value: 'cancelled',
                        child: Text('Отменено'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        _status = value;
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Срок выполнения'),
                    subtitle: Text(
                      _dueDate != null
                          ? DateFormat('dd.MM.yyyy HH:mm').format(_dueDate!)
                          : 'Не указан',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.calendar_month),
                      onPressed: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (date != null) {
                          setState(() {
                            _dueDate = date;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (_formKey.currentState!.validate()) {
                  final task = Task(
                    id: 0,
                    title: _titleController.text,
                    description: _descriptionController.text,
                    priority: _priority,
                    status: _status,
                    dueDate: _dueDate,
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                    owner: 1,
                  );

                  try {
                    await Provider.of<TaskProvider>(context, listen: false)
                        .createTask(task);
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  void _showTaskActions(
    BuildContext context,
    Task task,
    TaskProvider provider,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('Редактировать'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: реализовать редактирование
                },
              ),
              ListTile(
                leading: const Icon(Icons.change_circle),
                title: const Text('Изменить статус'),
                onTap: () {
                  Navigator.pop(context);
                  _showChangeStatusDialog(context, task, provider);
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text('Удалить', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteDialog(context, task, provider);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(task.title),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Статус: ${task.statusText}'),
                const SizedBox(height: 8),
                Text('Приоритет: ${task.priorityText}'),
                const SizedBox(height: 8),
                Text('Срок: ${task.formattedDueDate}'),
                if (task.isOverdue)
                  const Text(
                    'ПРОСРОЧЕНО!',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                  ),
                const SizedBox(height: 8),
                if (task.clientName != null) Text('Клиент: ${task.clientName}'),
                if (task.dealTitle != null) Text('Сделка: ${task.dealTitle}'),
                const SizedBox(height: 8),
                if (task.description.isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Описание:'),
                      Text(task.description),
                    ],
                  ),
                const SizedBox(height: 8),
                Text('Создана: ${DateFormat('dd.MM.yyyy HH:mm').format(task.createdAt)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Закрыть'),
            ),
          ],
        );
      },
    );
  }

  void _showChangeStatusDialog(
    BuildContext context,
    Task task,
    TaskProvider provider,
  ) {
    String? newStatus;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Изменить статус задачи'),
          content: DropdownButtonFormField<String>(
            value: task.status,
            decoration: const InputDecoration(
              labelText: 'Новый статус',
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(
                value: 'todo',
                child: Text('К выполнению'),
              ),
              DropdownMenuItem(
                value: 'in_progress',
                child: Text('В работе'),
              ),
              DropdownMenuItem(
                value: 'done',
                child: Text('Выполнено'),
              ),
              DropdownMenuItem(
                value: 'cancelled',
                child: Text('Отменено'),
              ),
            ],
            onChanged: (value) {
              newStatus = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (newStatus != null && newStatus != task.status) {
                  try {
                    await provider.updateTaskStatus(task.id, newStatus!);
                    Navigator.pop(context);
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Ошибка: $e')),
                    );
                  }
                }
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    Task task,
    TaskProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Удалить задачу?'),
          content: Text('Вы уверены, что хотите удалить задачу "${task.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Отмена'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                try {
                  await provider.deleteTask(task.id);
                  Navigator.pop(context);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Ошибка: $e')),
                  );
                }
              },
              child: const Text('Удалить', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }
}