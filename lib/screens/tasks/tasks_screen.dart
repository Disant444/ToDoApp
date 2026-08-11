import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/task_provider.dart';
import '../../providers/project_provider.dart';
import '../../models/task.dart';
import '../widgets/navigation_drawer.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final Uuid _uuid = Uuid();
  String _filter = 'all';
  String? _categoryFilter;
  Priority? _priorityFilter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Tareas'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              setState(() {
                _filter = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'all', child: Text('Todas')),
              const PopupMenuItem(value: 'pending', child: Text('Pendientes')),
              const PopupMenuItem(value: 'completed', child: Text('Completadas')),
            ],
          ),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          List<Task> filteredTasks = _getFilteredTasks(taskProvider.tasks);

          if (filteredTasks.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay tareas',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredTasks.length,
            itemBuilder: (context, index) {
              final task = filteredTasks[index];
              return _buildTaskCard(context, task, taskProvider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddTaskDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Task> _getFilteredTasks(List<Task> tasks) {
    List<Task> filtered = List.from(tasks);

    switch (_filter) {
      case 'pending':
        filtered = filtered.where((t) => !t.isCompleted).toList();
        break;
      case 'completed':
        filtered = filtered.where((t) => t.isCompleted).toList();
        break;
    }

    if (_categoryFilter != null) {
      filtered = filtered.where((t) => t.category == _categoryFilter).toList();
    }

    if (_priorityFilter != null) {
      filtered = filtered.where((t) => t.priority == _priorityFilter).toList();
    }

    return filtered;
  }

  Widget _buildTaskCard(BuildContext context, Task task, TaskProvider taskProvider) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (_) => taskProvider.toggleTaskCompletion(task.id),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: task.isCompleted ? TextDecoration.lineThrough : null,
            color: task.isCompleted ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null && task.description!.isNotEmpty)
              Text(task.description!, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (task.dueDate != null)
              Text('Vence: ${_formatDate(task.dueDate!)}'),
            Text('Categoría: ${task.category}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildPriorityIcon(task.priority),
            PopupMenuButton<String>(
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _showEditTaskDialog(context, task);
                    break;
                  case 'delete':
                    _showDeleteConfirmation(context, task, taskProvider);
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'edit', child: Text('Editar')),
                const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
              ],
            ),
          ],
        ),
        onTap: () => _showTaskDetails(context, task),
      ),
    );
  }

  Widget _buildPriorityIcon(Priority priority) {
    IconData icon;
    Color color;

    switch (priority) {
      case Priority.high:
        icon = Icons.arrow_upward;
        color = Colors.red;
        break;
      case Priority.medium:
        icon = Icons.remove;
        color = Colors.orange;
        break;
      case Priority.low:
        icon = Icons.arrow_downward;
        color = Colors.green;
        break;
    }

    return Icon(icon, color: color, size: 20);
  }

  void _showAddTaskDialog(BuildContext context) {
    _showTaskFormDialog(context, null);
  }

  void _showEditTaskDialog(BuildContext context, Task task) {
    _showTaskFormDialog(context, task);
  }

  void _showTaskFormDialog(BuildContext context, Task? task) {
    final titleController = TextEditingController(text: task?.title ?? '');
    final descriptionController = TextEditingController(text: task?.description ?? '');
    Priority selectedPriority = task?.priority ?? Priority.medium;
    String selectedCategory = task?.category ?? 'Trabajo';
    DateTime? selectedDueDate = task?.dueDate;
    String? selectedProject = task?.projectId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(task == null ? 'Nueva Tarea' : 'Editar Tarea'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Título',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Descripción',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Priority>(
                  value: selectedPriority,
                  decoration: const InputDecoration(
                    labelText: 'Prioridad',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: Priority.low, child: Text('Baja')),
                    DropdownMenuItem(value: Priority.medium, child: Text('Media')),
                    DropdownMenuItem(value: Priority.high, child: Text('Alta')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedPriority = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Categoría',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Trabajo', child: Text('Trabajo')),
                    DropdownMenuItem(value: 'Estudio', child: Text('Estudio')),
                    DropdownMenuItem(value: 'Personal', child: Text('Personal')),
                    DropdownMenuItem(value: 'Salud', child: Text('Salud')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(
                    selectedDueDate != null
                        ? 'Fecha: ${_formatDate(selectedDueDate!)}'
                        : 'Sin fecha límite',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDueDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDueDate = date);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('El título es requerido')),
                  );
                  return;
                }

                final taskProvider = context.read<TaskProvider>();
                final newTask = Task(
                  id: task?.id ?? _uuid.v4(),
                  title: titleController.text.trim(),
                  description: descriptionController.text.trim(),
                  isCompleted: task?.isCompleted ?? false,
                  priority: selectedPriority,
                  category: selectedCategory,
                  projectId: selectedProject,
                  createdAt: task?.createdAt ?? DateTime.now(),
                  dueDate: selectedDueDate,
                  completedAt: task?.completedAt,
                );

                if (task == null) {
                  taskProvider.addTask(newTask);
                } else {
                  taskProvider.updateTask(newTask);
                }

                Navigator.pop(context);
              },
              child: Text(task == null ? 'Crear' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Task task, TaskProvider taskProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Tarea'),
        content: const Text('¿Estás seguro de que quieres eliminar esta tarea?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              taskProvider.deleteTask(task.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _showTaskDetails(BuildContext context, Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (task.description != null && task.description!.isNotEmpty) ...[
                const Text('Descripción:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text(task.description!),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  const Text('Estado: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(task.isCompleted ? 'Completada' : 'Pendiente'),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Prioridad: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  _buildPriorityIcon(task.priority),
                  const SizedBox(width: 4),
                  Text(_getPriorityText(task.priority)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Categoría: ', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(task.category),
                ],
              ),
              if (task.dueDate != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Vence: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_formatDate(task.dueDate!)),
                  ],
                ),
              ],
              if (task.createdAt != null) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text('Creada: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_formatDate(task.createdAt)),
                  ],
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getPriorityText(Priority priority) {
    switch (priority) {
      case Priority.high:
        return 'Alta';
      case Priority.medium:
        return 'Media';
      case Priority.low:
        return 'Baja';
    }
  }
}
