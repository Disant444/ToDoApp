import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../providers/task_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../widgets/navigation_drawer.dart';
import '../../models/pomodoro_session.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Estadísticas'),
      ),
      body: Consumer2<TaskProvider, PomodoroProvider>(
        builder: (context, taskProvider, pomodoroProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildOverviewCards(context, taskProvider, pomodoroProvider),
                const SizedBox(height: 24),
                _buildWeeklyProductivityChart(context, taskProvider),
                const SizedBox(height: 24),
                _buildTaskCompletionChart(context, taskProvider),
                const SizedBox(height: 24),
                _buildPomodoroStats(context, pomodoroProvider),
                const SizedBox(height: 24),
                _buildCategoryBreakdown(context, taskProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewCards(
    BuildContext context,
    TaskProvider taskProvider,
    PomodoroProvider pomodoroProvider,
  ) {
    final totalTasks = taskProvider.tasks.length;
    final completedTasks = taskProvider.completedTasks.length;
    final completionRate = totalTasks > 0 ? (completedTasks / totalTasks * 100).round() : 0;
    final totalPomodoroTime = pomodoroProvider.sessions.fold<int>(
      0,
      (sum, session) => sum + session.durationMinutes,
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Tareas Totales',
                totalTasks.toString(),
                Icons.task_alt,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Completadas',
                completedTasks.toString(),
                Icons.check_circle,
                Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Tasa de Completación',
                '$completionRate%',
                Icons.percent,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                'Tiempo Pomodoro',
                '${totalPomodoroTime}min',
                Icons.timer,
                Colors.purple,
              ),
            ),
          ],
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

  Widget _buildWeeklyProductivityChart(BuildContext context, TaskProvider taskProvider) {
    final weeklyData = _getWeeklyTaskData(taskProvider.tasks);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Productividad Semanal',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: weeklyData.reduce((a, b) => a > b ? a : b) + 1,
                  barGroups: List.generate(7, (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: weeklyData[index].toDouble(),
                          color: Theme.of(context).colorScheme.primary,
                          width: 16,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              days[value.toInt()],
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCompletionChart(BuildContext context, TaskProvider taskProvider) {
    final completed = taskProvider.completedTasks.length;
    final pending = taskProvider.pendingTasks.length;
    final total = completed + pending;

    if (total == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'No hay datos para mostrar',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estado de Tareas',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: [
                    PieChartSectionData(
                      value: completed.toDouble(),
                      title: 'Completadas\n$completed',
                      color: Colors.green,
                      radius: 80,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                    PieChartSectionData(
                      value: pending.toDouble(),
                      title: 'Pendientes\n$pending',
                      color: Colors.orange,
                      radius: 80,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPomodoroStats(BuildContext context, PomodoroProvider provider) {
    final sessions = provider.sessions;
    final workSessions = sessions.where((s) => s.type == PomodoroType.work).length;
    final breakSessions = sessions.where((s) => 
        s.type == PomodoroType.shortBreak || s.type == PomodoroType.longBreak).length;
    final totalWorkTime = sessions
        .where((s) => s.type == PomodoroType.work)
        .fold<int>(0, (sum, s) => sum + s.durationMinutes);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estadísticas Pomodoro',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildPomodoroStat(
                  context,
                  'Sesiones de Trabajo',
                  workSessions.toString(),
                  Icons.work,
                  Colors.blue,
                ),
                _buildPomodoroStat(
                  context,
                  'Sesiones de Descanso',
                  breakSessions.toString(),
                  Icons.coffee,
                  Colors.green,
                ),
                _buildPomodoroStat(
                  context,
                  'Tiempo Total',
                  '${totalWorkTime}min',
                  Icons.access_time,
                  Colors.purple,
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (sessions.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Historial Reciente'),
                  const SizedBox(height: 8),
                  ...sessions.take(5).map((session) => ListTile(
                        dense: true,
                        leading: _getSessionTypeIcon(session.type),
                        title: Text(_getSessionTypeLabel(session.type)),
                        subtitle: Text(_formatDate(session.startTime)),
                        trailing: Text('${session.durationMinutes} min'),
                      )),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPomodoroStat(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(BuildContext context, TaskProvider taskProvider) {
    final categoryCounts = <String, int>{};
    for (final task in taskProvider.tasks) {
      categoryCounts[task.category] = (categoryCounts[task.category] ?? 0) + 1;
    }

    if (categoryCounts.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'No hay datos de categorías',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Desglose por Categoría',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            ...categoryCounts.entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(entry.key),
                    ),
                    Text(
                      '${entry.value} tareas',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    SizedBox(
                      width: 100,
                      child: LinearProgressIndicator(
                        value: entry.value / taskProvider.tasks.length,
                        backgroundColor: Colors.grey[300],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  List<int> _getWeeklyTaskData(List tasks) {
    final now = DateTime.now();
    final weekData = List.filled(7, 0);
    
    for (final task in tasks) {
      if (task.completedAt != null) {
        final daysDiff = now.difference(task.completedAt!).inDays;
        if (daysDiff < 7 && daysDiff >= 0) {
          final dayIndex = (now.weekday - daysDiff - 1) % 7;
          if (dayIndex >= 0 && dayIndex < 7) {
            weekData[dayIndex]++;
          }
        }
      }
    }
    
    return weekData;
  }

  Icon _getSessionTypeIcon(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return const Icon(Icons.work, color: Colors.blue, size: 20);
      case PomodoroType.shortBreak:
        return const Icon(Icons.coffee, color: Colors.green, size: 20);
      case PomodoroType.longBreak:
        return const Icon(Icons.weekend, color: Colors.purple, size: 20);
    }
  }

  String _getSessionTypeLabel(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return 'Trabajo';
      case PomodoroType.shortBreak:
        return 'Descanso Corto';
      case PomodoroType.longBreak:
        return 'Descanso Largo';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
