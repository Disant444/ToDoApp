import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/task_provider.dart';
import '../../models/category.dart';
import '../widgets/navigation_drawer.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final Uuid _uuid = Uuid();
  final List<Category> _defaultCategories = [
    Category(id: '1', name: 'Trabajo', icon: 'work', color: '#2196F3', isDefault: true),
    Category(id: '2', name: 'Estudio', icon: 'school', color: '#4CAF50', isDefault: true),
    Category(id: '3', name: 'Personal', icon: 'person', color: '#FF9800', isDefault: true),
    Category(id: '4', name: 'Salud', icon: 'favorite', color: '#F44336', isDefault: true),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppNavigationDrawer(),
      appBar: AppBar(
        title: const Text('Categorías'),
      ),
      body: Consumer<TaskProvider>(
        builder: (context, taskProvider, child) {
          final allCategories = _getAllCategories(taskProvider);
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: allCategories.length,
            itemBuilder: (context, index) {
              final category = allCategories[index];
              final taskCount = taskProvider.getTasksByCategory(category.name).length;
              return _buildCategoryCard(context, category, taskCount);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddCategoryDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Category> _getAllCategories(TaskProvider taskProvider) {
    final customCategories = <Category>[];
    final categoryNames = <String>{};
    
    for (final task in taskProvider.tasks) {
      if (!categoryNames.contains(task.category)) {
        categoryNames.add(task.category);
        final isDefault = _defaultCategories.any((c) => c.name == task.category);
        if (!isDefault) {
          customCategories.add(Category(
            id: _uuid.v4(),
            name: task.category,
            icon: 'label',
            color: '#9C27B0',
            isDefault: false,
          ));
        }
      }
    }
    
    return [..._defaultCategories, ...customCategories];
  }

  Widget _buildCategoryCard(BuildContext context, Category category, int taskCount) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _parseColor(category.color),
          child: Icon(_getIconData(category.icon), color: Colors.white),
        ),
        title: Text(category.name),
        subtitle: Text('$taskCount tareas'),
        trailing: category.isDefault
            ? const Icon(Icons.lock, size: 16, color: Colors.grey)
            : IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _showDeleteConfirmation(context, category),
              ),
        onTap: () => _showCategoryDetails(context, category, taskCount),
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context) {
    final nameController = TextEditingController();
    String selectedIcon = 'label';
    String selectedColor = '#9C27B0';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nueva Categoría'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Icono'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    'label',
                    'star',
                    'favorite',
                    'home',
                    'car',
                    'shopping_cart',
                    'restaurant',
                    'fitness_center',
                  ].map((icon) {
                    return InkWell(
                      onTap: () => setState(() => selectedIcon = icon),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: selectedIcon == icon
                              ? Colors.blue.withOpacity(0.2)
                              : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(_getIconData(icon)),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                const Text('Color'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    '#9C27B0',
                    '#E91E63',
                    '#00BCD4',
                    '#8BC34A',
                    '#FFC107',
                    '#607D8B',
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
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Categoría creada. Crea una tarea para usarla.')),
                );
              },
              child: const Text('Crear'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryDetails(BuildContext context, Category category, int taskCount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: _parseColor(category.color),
              child: Icon(_getIconData(category.icon), color: Colors.white),
            ),
            const SizedBox(width: 12),
            Text(category.name),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tareas: $taskCount'),
            const SizedBox(height: 8),
            if (category.isDefault)
              const Text('Categoría predeterminada (no se puede eliminar)'),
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

  void _showDeleteConfirmation(BuildContext context, Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Categoría'),
        content: const Text('¿Estás seguro de que quieres eliminar esta categoría?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Categoría eliminada')),
              );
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

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'work':
        return Icons.work;
      case 'school':
        return Icons.school;
      case 'person':
        return Icons.person;
      case 'favorite':
        return Icons.favorite;
      case 'label':
        return Icons.label;
      case 'star':
        return Icons.star;
      case 'home':
        return Icons.home;
      case 'car':
        return Icons.directions_car;
      case 'shopping_cart':
        return Icons.shopping_cart;
      case 'restaurant':
        return Icons.restaurant;
      case 'fitness_center':
        return Icons.fitness_center;
      default:
        return Icons.label;
    }
  }
}
