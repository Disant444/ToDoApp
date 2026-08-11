import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/task_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../widgets/navigation_drawer.dart';
import '../../models/pomodoro_session.dart';

class ActivityHistoryScreen extends StatelessWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Historial de Actividades'),
      ),
      body: Consumer2<TaskProvider, PomodoroProvider>(
        builder: (context, taskProvider, pomodoroProvider, child) {
          final activities = _getAllActivities(taskProvider, pomodoroProvider);
          
          if (activities.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No hay actividades registradas',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: activities.length,
            itemBuilder: (context, index) {
              final activity = activities[index];
              return _buildActivityCard(context, activity);
            },
          );
        },
      ),
    );
  }

  List<ActivityItem> _getAllActivities(TaskProvider taskProvider, PomodoroProvider pomodoroProvider) {
    final activities = <ActivityItem>[];

    // Agregar tareas completadas
    for (final task in taskProvider.completedTasks) {
      if (task.completedAt != null) {
        activities.add(ActivityItem(
          type: ActivityType.taskCompleted,
          title: task.title,
          description: 'Tarea completada',
          timestamp: task.completedAt!,
          details: 'Categoría: ${task.category}',
        ));
      }
    }

    // Agregar sesiones de Pomodoro
    for (final session in pomodoroProvider.sessions) {
      activities.add(ActivityItem(
        type: ActivityType.pomodoroSession,
        title: _getSessionTypeLabel(session.type),
        description: 'Sesión de Pomodoro',
        timestamp: session.startTime,
        details: '${session.durationMinutes} minutos',
      ));
    }

    // Ordenar por fecha (más reciente primero)
    activities.sort((a, b) => b.timestamp.compareTo(a.timestamp));

    return activities;
  }

  Widget _buildActivityCard(BuildContext context, ActivityItem activity) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: _getActivityIcon(activity.type),
        title: Text(activity.title),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activity.description),
            Text(activity.details),
            Text(
              _formatDateTime(activity.timestamp),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ),
        onTap: () => _showActivityDetails(context, activity),
      ),
    );
  }

  void _showActivityDetails(BuildContext context, ActivityItem activity) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            _getActivityIcon(activity.type),
            const SizedBox(width: 12),
            Text(activity.title),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activity.description),
            const SizedBox(height: 8),
            Text(activity.details),
            const SizedBox(height: 8),
            Text(
              'Fecha: ${_formatDateTime(activity.timestamp)}',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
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

  Icon _getActivityIcon(ActivityType type) {
    switch (type) {
      case ActivityType.taskCompleted:
        return const Icon(Icons.check_circle, color: Colors.green);
      case ActivityType.pomodoroSession:
        return const Icon(Icons.timer, color: Colors.blue);
    }
  }

  String _getSessionTypeLabel(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return 'Sesión de Trabajo';
      case PomodoroType.shortBreak:
        return 'Descanso Corto';
      case PomodoroType.longBreak:
        return 'Descanso Largo';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      return 'Hoy, ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Ayer, ${DateFormat('HH:mm').format(dateTime)}';
    } else if (difference.inDays < 7) {
      return 'Hace ${difference.inDays} días';
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
    }
  }
}

enum ActivityType {
  taskCompleted,
  pomodoroSession,
}

class ActivityItem {
  final ActivityType type;
  final String title;
  final String description;
  final DateTime timestamp;
  final String details;

  ActivityItem({
    required this.type,
    required this.title,
    required this.description,
    required this.timestamp,
    required this.details,
  });
}
