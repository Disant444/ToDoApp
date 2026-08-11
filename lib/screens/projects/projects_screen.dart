import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/project_provider.dart';
import '../../providers/task_provider.dart';
import '../../models/project.dart';
import '../widgets/navigation_drawer.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key});

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  final Uuid _uuid = Uuid();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Proyectos'),
      ),
      body: Consumer<ProjectProvider>(
        builder: (context, projectProvider, child) {
          if (projectProvider.activeProjects.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.folder_open,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay proyectos',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: projectProvider.activeProjects.length,
            itemBuilder: (context, index) {
              final project = projectProvider.activeProjects[index];
              return _buildProjectCard(context, project, projectProvider);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddProjectDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildProjectCard(BuildContext context, Project project, ProjectProvider projectProvider) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final projectTasks = taskProvider.getTasksByProject(project.id);
        final completedTasks = projectTasks.where((t) => t.isCompleted).length;
        final progress = projectTasks.isEmpty ? 0.0 : completedTasks / projectTasks.length;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: InkWell(
            onTap: () => _showProjectDetails(context, project, taskProvider),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _parseColor(project.color),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            if (project.description != null)
                              Text(
                                project.description!,
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          switch (value) {
                            case 'edit':
                              _showEditProjectDialog(context, project);
                              break;
                            case 'complete':
                              _showCompleteConfirmation(context, project, projectProvider);
                              break;
                            case 'delete':
                              _showDeleteConfirmation(context, project, projectProvider);
                              break;
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 'edit', child: Text('Editar')),
                          const PopupMenuItem(value: 'complete', child: Text('Completar')),
                          const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: LinearProgressIndicator(
                          value: progress,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            _parseColor(project.color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '$completedTasks/${projectTasks.length}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (project.deadline != null)
                        Row(
                          children: [
                            const Icon(Icons.event, size: 16),
                            const SizedBox(width: 4),
                            Text(
                              'Vence: ${_formatDate(project.deadline!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      Row(
                        children: [
                          const Icon(Icons.task_alt, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '$projectTasks tareas',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAddProjectDialog(BuildContext context) {
    _showProjectFormDialog(context, null);
  }

  void _showEditProjectDialog(BuildContext context, Project project) {
    _showProjectFormDialog(context, project);
  }

  void _showProjectFormDialog(BuildContext context, Project? project) {
    final nameController = TextEditingController(text: project?.name ?? '');
    final descriptionController = TextEditingController(text: project?.description ?? '');
    String selectedColor = project?.color ?? '#2196F3';
    DateTime? selectedDeadline = project?.deadline;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(project == null ? 'Nuevo Proyecto' : 'Editar Proyecto'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del proyecto',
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
                const Text('Color del proyecto'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    '#2196F3',
                    '#4CAF50',
                    '#FF9800',
                    '#F44336',
                    '#9C27B0',
                    '#00BCD4',
                    '#FFC107',
                    '#795548',
                  ].map((color) {
                    return InkWell(
                      onTap: () => setState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _parseColor(color),
                          shape: BoxShape.circle,
                          border: selectedColor == color
                              ? Border.all(color: Colors.black, width: 2)
                              : null,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.calendar_today),
                  title: Text(
                    selectedDeadline != null
                        ? 'Fecha límite: ${_formatDate(selectedDeadline!)}'
                        : 'Sin fecha límite',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: selectedDeadline ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => selectedDeadline = date);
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
                if (nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('El nombre es requerido')),
                  );
                  return;
                }

                final projectProvider = context.read<ProjectProvider>();
                final newProject = Project(
                  id: project?.id ?? _uuid.v4(),
                  name: nameController.text.trim(),
                  description: descriptionController.text.trim(),
                  color: selectedColor,
                  createdAt: project?.createdAt ?? DateTime.now(),
                  deadline: selectedDeadline,
                  status: project?.status ?? ProjectStatus.active,
                );

                if (project == null) {
                  projectProvider.addProject(newProject);
                } else {
                  projectProvider.updateProject(newProject);
                }

                Navigator.pop(context);
              },
              child: Text(project == null ? 'Crear' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  void _showProjectDetails(BuildContext context, Project project, TaskProvider taskProvider) {
    final projectTasks = taskProvider.getTasksByProject(project.id);
    final completedTasks = projectTasks.where((t) => t.isCompleted).toList();
    final pendingTasks = projectTasks.where((t) => !t.isCompleted).toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(project.name),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (project.description != null) ...[
                  Text(project.description!),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    const Text('Estado: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(_getStatusText(project.status)),
                  ],
                ),
                const SizedBox(height: 8),
                if (project.deadline != null)
                  Row(
                    children: [
                      const Text('Fecha límite: ', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(_formatDate(project.deadline!)),
                    ],
                  ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 16),
                Text(
                  'Tareas (${projectTasks.length})',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                if (pendingTasks.isNotEmpty) ...[
                  const Text('Pendientes:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...pendingTasks.map((task) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.radio_button_unchecked),
                        title: Text(task.title),
                      )),
                ],
                if (completedTasks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text('Completadas:', style: TextStyle(fontWeight: FontWeight.bold)),
                  ...completedTasks.map((task) => ListTile(
                        dense: true,
                        leading: const Icon(Icons.check_circle),
                        title: Text(
                          task.title,
                          style: const TextStyle(decoration: TextDecoration.lineThrough),
                        ),
                      )),
                ],
              ],
            ),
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

  void _showCompleteConfirmation(BuildContext context, Project project, ProjectProvider projectProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Completar Proyecto'),
        content: const Text('¿Estás seguro de que quieres marcar este proyecto como completado?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final updatedProject = project.copyWith(status: ProjectStatus.completed);
              projectProvider.updateProject(updatedProject);
              Navigator.pop(context);
            },
            child: const Text('Completar'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, Project project, ProjectProvider projectProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Proyecto'),
        content: const Text('¿Estás seguro de que quieres eliminar este proyecto? Las tareas asociadas no se eliminarán.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              projectProvider.deleteProject(project.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  Color _parseColor(String colorString) {
    try {
      return Color(int.parse(colorString.replaceFirst('#', '0xFF')));
    } catch (e) {
      return Colors.blue;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _getStatusText(ProjectStatus status) {
    switch (status) {
      case ProjectStatus.active:
        return 'Activo';
      case ProjectStatus.completed:
        return 'Completado';
      case ProjectStatus.archived:
        return 'Archivado';
    }
  }
}
