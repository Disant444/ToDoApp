import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../../providers/task_provider.dart';
import '../widgets/navigation_drawer.dart';
import '../../models/pomodoro_session.dart';

class PomodoroScreen extends StatelessWidget {
  const PomodoroScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Pomodoro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => _showSettingsDialog(context),
          ),
        ],
      ),
      body: Consumer<PomodoroProvider>(
        builder: (context, pomodoroProvider, child) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildTypeSelector(context, pomodoroProvider),
                  const SizedBox(height: 32),
                  _buildTimer(context, pomodoroProvider),
                  const SizedBox(height: 32),
                  _buildControls(context, pomodoroProvider),
                  const SizedBox(height: 32),
                  _buildTaskSelector(context, pomodoroProvider),
                  const SizedBox(height: 32),
                  _buildSessionInfo(context, pomodoroProvider),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTypeSelector(BuildContext context, PomodoroProvider provider) {
    return SegmentedButton<PomodoroType>(
      segments: const [
        ButtonSegment(
          value: PomodoroType.work,
          label: Text('Trabajo'),
          icon: Icon(Icons.work),
        ),
        ButtonSegment(
          value: PomodoroType.shortBreak,
          label: Text('Descanso Corto'),
          icon: Icon(Icons.coffee),
        ),
        ButtonSegment(
          value: PomodoroType.longBreak,
          label: Text('Descanso Largo'),
          icon: Icon(Icons.weekend),
        ),
      ],
      selected: {provider.currentType},
      onSelectionChanged: (Set<PomodoroType> selected) {
        provider.switchType(selected.first);
      },
    );
  }

  Widget _buildTimer(BuildContext context, PomodoroProvider provider) {
    return SizedBox(
      width: 280,
      height: 280,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 280,
            height: 280,
            child: CircularProgressIndicator(
              value: provider.progress,
              strokeWidth: 12,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                _getTypeColor(provider.currentType),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                provider.formattedTime,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _getTypeColor(provider.currentType),
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                _getTypeLabel(provider.currentType),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildControls(BuildContext context, PomodoroProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (!provider.isRunning && provider.currentSession == null)
          ElevatedButton.icon(
            onPressed: () => provider.startSession(),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Iniciar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: _getTypeColor(provider.currentType),
            ),
          )
        else if (provider.isRunning)
          Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => provider.pauseSession(),
                icon: const Icon(Icons.pause),
                label: const Text('Pausar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  backgroundColor: Colors.orange,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                onPressed: () => provider.cancelSession(),
                icon: const Icon(Icons.stop),
                label: const Text('Cancelar'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  backgroundColor: Colors.red,
                ),
              ),
            ],
          )
        else
          ElevatedButton.icon(
            onPressed: () => provider.resumeSession(),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Continuar'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              backgroundColor: _getTypeColor(provider.currentType),
            ),
          ),
      ],
    );
  }

  Widget _buildTaskSelector(BuildContext context, PomodoroProvider provider) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        final pendingTasks = taskProvider.pendingTasks;
        
        if (pendingTasks.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'No hay tareas pendientes para asignar',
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
                  'Asignar a tarea',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  value: provider.currentSession?.taskId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Selecciona una tarea',
                  ),
                  items: pendingTasks.map((task) {
                    return DropdownMenuItem(
                      value: task.id,
                      child: Text(task.title),
                    );
                  }).toList(),
                  onChanged: (value) {
                    // Update current session task if needed
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSessionInfo(BuildContext context, PomodoroProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildInfoItem(
                  context,
                  'Sesiones Hoy',
                  provider.completedSessions.toString(),
                  Icons.timer,
                ),
                _buildInfoItem(
                  context,
                  'Tiempo Total',
                  _formatTotalTime(provider.sessions),
                  Icons.access_time,
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Text(
              'Historial Reciente',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (provider.sessions.isEmpty)
              Text(
                'No hay sesiones registradas',
                style: TextStyle(color: Colors.grey[600]),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.sessions.take(5).length,
                itemBuilder: (context, index) {
                  final session = provider.sessions[index];
                  return ListTile(
                    leading: _getSessionTypeIcon(session.type),
                    title: Text(_getSessionTypeLabel(session.type)),
                    subtitle: Text(_formatDateTime(session.startTime)),
                    trailing: Text('${session.durationMinutes} min'),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  void _showSettingsDialog(BuildContext context) {
    final workController = TextEditingController(text: '25');
    final shortBreakController = TextEditingController(text: '5');
    final longBreakController = TextEditingController(text: '15');
    final sessionsController = TextEditingController(text: '4');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Configuración Pomodoro'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: workController,
                decoration: const InputDecoration(
                  labelText: 'Tiempo de trabajo (minutos)',
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: shortBreakController,
                decoration: const InputDecoration(
                  labelText: 'Descanso corto (minutos)',
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: longBreakController,
                decoration: const InputDecoration(
                  labelText: 'Descanso largo (minutos)',
                  border: OutlineInputBorder(),
                  suffixText: 'min',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: sessionsController,
                decoration: const InputDecoration(
                  labelText: 'Sesiones antes de descanso largo',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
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
              final provider = context.read<PomodoroProvider>();
              provider.updateSettings(
                workDuration: int.tryParse(workController.text) ?? 25,
                shortBreakDuration: int.tryParse(shortBreakController.text) ?? 5,
                longBreakDuration: int.tryParse(longBreakController.text) ?? 15,
                sessionsBeforeLongBreak: int.tryParse(sessionsController.text) ?? 4,
              );
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Color _getTypeColor(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return Colors.blue;
      case PomodoroType.shortBreak:
        return Colors.green;
      case PomodoroType.longBreak:
        return Colors.purple;
    }
  }

  String _getTypeLabel(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return 'Tiempo de Enfoque';
      case PomodoroType.shortBreak:
        return 'Descanso Corto';
      case PomodoroType.longBreak:
        return 'Descanso Largo';
    }
  }

  Icon _getSessionTypeIcon(PomodoroType type) {
    switch (type) {
      case PomodoroType.work:
        return const Icon(Icons.work, color: Colors.blue);
      case PomodoroType.shortBreak:
        return const Icon(Icons.coffee, color: Colors.green);
      case PomodoroType.longBreak:
        return const Icon(Icons.weekend, color: Colors.purple);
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

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  String _formatTotalTime(List sessions) {
    final totalMinutes = sessions.fold<int>(
      0,
      (sum, session) => sum + (session.durationMinutes as int),
    );
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m';
  }
}
