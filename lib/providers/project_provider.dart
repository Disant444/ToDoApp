import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../core/config/app_config.dart';
import '../models/project.dart';

class ProjectProvider with ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  List<Project> _projects = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Project> get projects => _projects;
  List<Project> get activeProjects => 
      _projects.where((p) => p.status == ProjectStatus.active).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ProjectProvider() {
    loadProjects();
  }

  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();

    if (AppConfig.useLocalTestMode) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('projects')
          .orderBy('createdAt', descending: true)
          .get();

      _projects = snapshot.docs.map((doc) => Project.fromMap(doc.data())).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Future<bool> addProject(Project project) async {
    if (AppConfig.useLocalTestMode) {
      _projects.insert(0, project);
      notifyListeners();
      return true;
    }

    try {
      await _firestore.collection('projects').doc(project.id).set(project.toMap());
      _projects.insert(0, project);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProject(Project project) async {
    if (AppConfig.useLocalTestMode) {
      final index = _projects.indexWhere((p) => p.id == project.id);
      if (index != -1) {
        _projects[index] = project;
      }
      notifyListeners();
      return true;
    }

    try {
      await _firestore.collection('projects').doc(project.id).update(project.toMap());
      final index = _projects.indexWhere((p) => p.id == project.id);
      if (index != -1) {
        _projects[index] = project;
      }
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProject(String projectId) async {
    if (AppConfig.useLocalTestMode) {
      _projects.removeWhere((p) => p.id == projectId);
      notifyListeners();
      return true;
    }

    try {
      await _firestore.collection('projects').doc(projectId).delete();
      _projects.removeWhere((p) => p.id == projectId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Project? getProjectById(String projectId) {
    try {
      return _projects.firstWhere((p) => p.id == projectId);
    } catch (e) {
      return null;
    }
  }
}
