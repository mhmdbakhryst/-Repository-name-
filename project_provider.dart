import 'package:flutter/material.dart';
import '../models/project.dart';
import '../services/database_service.dart';

class ProjectProvider extends ChangeNotifier {
  List<Project> _projects = [];
  bool _isLoading = false;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;

  Future<void> loadProjects() async {
    _isLoading = true;
    notifyListeners();
    _projects = await DatabaseService.instance.getProjects();
    _isLoading = false;
    notifyListeners();
  }

  Future<int> addProject(Project project) async {
    final id = await DatabaseService.instance.insertProject(project);
    await loadProjects();
    return id;
  }

  Future<void> updateProject(Project project) async {
    await DatabaseService.instance.updateProject(project);
    await loadProjects();
  }

  Future<void> deleteProject(int id) async {
    await DatabaseService.instance.deleteProject(id);
    await loadProjects();
  }
}
