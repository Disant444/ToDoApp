import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/pomodoro_provider.dart';
import '../widgets/navigation_drawer.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Configuración'),
      ),
      body: Consumer<SettingsProvider>(
        builder: (context, settingsProvider, child) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSectionTitle('Apariencia'),
              _buildThemeSetting(context, settingsProvider),
              const SizedBox(height: 24),
              _buildSectionTitle('Idioma'),
              _buildLanguageSetting(context, settingsProvider),
              const SizedBox(height: 24),
              _buildSectionTitle('Notificaciones'),
              _buildNotificationSetting(context, settingsProvider),
              _buildSoundSetting(context, settingsProvider),
              const SizedBox(height: 24),
              _buildSectionTitle('Pomodoro'),
              _buildPomodoroSettings(context),
              const SizedBox(height: 24),
              _buildSectionTitle('Información'),
              _buildAboutSection(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThemeSetting(BuildContext context, SettingsProvider provider) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.brightness_6),
        title: const Text('Tema'),
        subtitle: Text(_getThemeText(provider.themeMode)),
        trailing: DropdownButton<ThemeMode>(
          value: provider.themeMode,
          items: const [
            DropdownMenuItem(value: ThemeMode.system, child: Text('Sistema')),
            DropdownMenuItem(value: ThemeMode.light, child: Text('Claro')),
            DropdownMenuItem(value: ThemeMode.dark, child: Text('Oscuro')),
          ],
          onChanged: (value) {
            if (value != null) {
              provider.setThemeMode(value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildLanguageSetting(BuildContext context, SettingsProvider provider) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language),
        title: const Text('Idioma'),
        subtitle: Text(_getLanguageText(provider.language)),
        trailing: DropdownButton<String>(
          value: provider.language,
          items: const [
            DropdownMenuItem(value: 'es', child: Text('Español')),
            DropdownMenuItem(value: 'en', child: Text('English')),
          ],
          onChanged: (value) {
            if (value != null) {
              provider.setLanguage(value);
            }
          },
        ),
      ),
    );
  }

  Widget _buildNotificationSetting(BuildContext context, SettingsProvider provider) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.notifications),
        title: const Text('Notificaciones'),
        subtitle: const Text('Recibir notificaciones push'),
        value: provider.notificationsEnabled,
        onChanged: (value) {
          provider.setNotificationsEnabled(value);
        },
      ),
    );
  }

  Widget _buildSoundSetting(BuildContext context, SettingsProvider provider) {
    return Card(
      child: SwitchListTile(
        secondary: const Icon(Icons.volume_up),
        title: const Text('Sonidos'),
        subtitle: const Text('Reproducir sonidos de notificación'),
        value: provider.soundEnabled,
        onChanged: (value) {
          provider.setSoundEnabled(value);
        },
      ),
    );
  }

  Widget _buildPomodoroSettings(BuildContext context) {
    return Card(
      child: Consumer<PomodoroProvider>(
        builder: (context, pomodoroProvider, child) {
          return Column(
            children: [
              ListTile(
                leading: const Icon(Icons.timer),
                title: const Text('Configuración Pomodoro'),
                subtitle: Text(
                  'Trabajo: ${pomodoroProvider.workDuration}min, '
                  'Descanso corto: ${pomodoroProvider.shortBreakDuration}min, '
                  'Descanso largo: ${pomodoroProvider.longBreakDuration}min',
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => _showPomodoroSettingsDialog(context, pomodoroProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAboutSection(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.info),
            title: const Text('Acerca de'),
            subtitle: const Text('Task Manager v1.0.0'),
          ),
          ListTile(
            leading: const Icon(Icons.description),
            title: const Text('Términos y Condiciones'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Términos y Condiciones'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Al usar esta aplicación, aceptas nuestros términos de servicio y política de privacidad. '
                      'Esta aplicación es proporcionada "tal cual" sin garantías de ningún tipo. '
                      'Los datos se almacenan en Firebase y están sujetos a sus políticas de privacidad.',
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
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip),
            title: const Text('Política de Privacidad'),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Política de Privacidad'),
                  content: const SingleChildScrollView(
                    child: Text(
                      'Tu privacidad es importante para nosotros. '
                      'Recopilamos datos mínimos necesarios para el funcionamiento de la aplicación. '
                      'Tus datos se almacenan de forma segura en Firebase. '
                      'No compartimos tus datos con terceros sin tu consentimiento.',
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
            },
          ),
        ],
      ),
    );
  }

  void _showPomodoroSettingsDialog(BuildContext context, PomodoroProvider provider) {
    final workController = TextEditingController(text: provider.workDuration.toString());
    final shortBreakController = TextEditingController(text: provider.shortBreakDuration.toString());
    final longBreakController = TextEditingController(text: provider.longBreakDuration.toString());
    final sessionsController = TextEditingController(text: provider.sessionsBeforeLongBreak.toString());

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

  String _getThemeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.system:
        return 'Sistema';
      case ThemeMode.light:
        return 'Claro';
      case ThemeMode.dark:
        return 'Oscuro';
    }
  }

  String _getLanguageText(String language) {
    switch (language) {
      case 'es':
        return 'Español';
      case 'en':
        return 'English';
      default:
        return language;
    }
  }
}
