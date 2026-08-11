import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/task_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/task.dart';
import '../widgets/navigation_drawer.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Dashboard'),
      ),
      body: Consumer2<TaskProvider, PomodoroProvider>(
        builder: (context, taskProvider, pomodoroProvider, child) {
          final pendingTasks = taskProvider.pendingTasks;
          final completedToday = taskProvider.completedTasks
              .where((t) => t.completedAt != null &&
                  _isSameDay(t.completedAt!, DateTime.now()))
              .length;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildGreeting(context),
                const SizedBox(height: 24),
                _buildStatsCards(
                  context,
                  pendingTasks.length,
                  completedToday,
                  pomodoroProvider.completedSessions,
                ),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Tareas Pendientes'),
                const SizedBox(height: 12),
                if (pendingTasks.isEmpty)
                  _buildEmptyState(context, 'No hay tareas pendientes')
                else
                  _buildPendingTasks(context, pendingTasks.take(5).toList()),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Próximas Actividades'),
                const SizedBox(height: 12),
                _buildUpcomingTasks(context, taskProvider.tasks),
                const SizedBox(height: 24),
                _buildSectionTitle(context, 'Calendario Resumido'),
                const SizedBox(height: 12),
                _buildMiniCalendar(context),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tasks'),
        icon: const Icon(Icons.add),
        label: const Text('Nueva Tarea'),
      ),
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = 'Buenos días';
    } else if (hour < 18) {
      greeting = 'Buenas tardes';
    } else {
      greeting = 'Buenas noches';
    }

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        final userName = authProvider.user?.displayName ?? 'Usuario';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$greeting, $userName',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Aquí está tu resumen de hoy',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatsCards(
    BuildContext context,
    int pendingTasks,
    int completedToday,
    int pomodoroSessions,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            context,
            'Pendientes',
            pendingTasks.toString(),
            Icons.task_alt,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Completadas Hoy',
            completedToday.toString(),
            Icons.check_circle,
            Colors.green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            context,
            'Pomodoro',
            pomodoroSessions.toString(),
            Icons.timer,
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: [
            Icon(
              Icons.inbox,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingTasks(BuildContext context, List tasks) {
    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: tasks.length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final task = tasks[index];
          return ListTile(
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (_) {
                context.read<TaskProvider>().toggleTaskCompletion(task.id);
              },
            ),
            title: Text(task.title),
            subtitle: task.dueDate != null
                ? Text('Vence: ${_formatDate(task.dueDate!)}')
                : null,
            trailing: _buildPriorityIcon(task.priority),
            onTap: () => _showTaskDetails(context, task),
          );
        },
      ),
    );
  }

  Widget _buildUpcomingTasks(BuildContext context, List tasks) {
    final upcomingTasks = tasks
        .where((t) => !t.isCompleted && t.dueDate != null)
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    if (upcomingTasks.isEmpty) {
      return _buildEmptyState(context, 'No hay actividades próximas');
    }

    return Card(
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: upcomingTasks.take(3).length,
        separatorBuilder: (context, index) => const Divider(),
        itemBuilder: (context, index) {
          final task = upcomingTasks[index];
          return ListTile(
            leading: const Icon(Icons.event),
            title: Text(task.title),
            subtitle: Text(_formatDate(task.dueDate!)),
            trailing: _buildPriorityIcon(task.priority),
          );
        },
      ),
    );
  }

  Widget _buildMiniCalendar(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatMonth(DateTime.now()),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                TextButton(
                  onPressed: () => context.push('/calendar'),
                  child: const Text('Ver todo'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildWeekDays(context),
            const SizedBox(height: 8),
            _buildCalendarDays(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekDays(BuildContext context) {
    final days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: days.map((day) {
        return Text(
          day,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarDays(BuildContext context) {
    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    
    final startOffset = (firstDayOfMonth.weekday - 1) % 7;
    
    return Column(
      children: List.generate(5, (week) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (day) {
            final dayNumber = week * 7 + day - startOffset + 1;
            final isValidDay = dayNumber > 0 && dayNumber <= lastDayOfMonth.day;
            final isToday = isValidDay && dayNumber == now.day;
            
            return SizedBox(
              width: 36,
              height: 36,
              child: Center(
                child: isValidDay
                    ? Container(
                        width: isToday ? 32 : null,
                        height: isToday ? 32 : null,
                        decoration: isToday
                            ? BoxDecoration(
                                color: Theme.of(context).colorScheme.primary,
                                shape: BoxShape.circle,
                              )
                            : null,
                        child: Center(
                          child: Text(
                            dayNumber.toString(),
                            style: TextStyle(
                              color: isToday
                                  ? Colors.white
                                  : Theme.of(context).colorScheme.onSurface,
                              fontWeight: isToday ? FontWeight.bold : null,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(),
              ),
            );
          }),
        );
      }),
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

  void _showTaskDetails(BuildContext context, dynamic task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(task.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (task.description != null) Text(task.description),
            if (task.dueDate != null)
              Text('Vence: ${_formatDate(task.dueDate)}'),
            Text('Categoría: ${task.category}'),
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

  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatMonth(DateTime date) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return months[date.month - 1];
  }
}
