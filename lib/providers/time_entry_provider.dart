import 'package:flutter/material.dart';
import 'package:time_tracker/models/time_entry.dart';
import 'package:time_tracker/models/project.dart';
import 'package:time_tracker/models/task.dart';
import 'package:localstorage/localstorage.dart';
import 'dart:convert';

class TimeEntryProvider with ChangeNotifier {
  final LocalStorage storage;
  List<TimeEntry> _entries = [];

  // list of projects
  final List<Project> _projects = [
    Project(id: '1', name: 'Project Alpha'),
    Project(id: '2', name: 'Project Beta'),
    Project(id: '3', name: 'Project Gamma'),
    Project(id: '4', name: 'Project Delta'),
    Project(id: '5', name: 'Project Epsilon'),
  ];

  // list of tasks
  final List<Task> _tasks = [
    Task(id: '1', name: 'Task A'),
    Task(id: '2', name: 'Task B'),
    Task(id: '3', name: 'Task G'),
    Task(id: '4', name: 'Task D'),
    Task(id: '5', name: 'Task E'),
  ];

  //Getters
  List<TimeEntry> get entries => _entries;
  List<Project> get projects => _projects;
  List<Task> get tasks => _tasks;

  TimeEntryProvider(this.storage){
    _loadTimesFromStorage();
  }

  void _loadTimesFromStorage() async {
    // await storage.ready;
    var storedTimes = await storage.getItem('times');
    if (storedTimes != null) {
      _entries = List<TimeEntry>.from(
        (storedTimes as List).map((item) => TimeEntry.fromJson(item)),
      );
      notifyListeners();
    }
  }

  // add an time entry
  void addTimeEntry(TimeEntry entry) {
    _entries.add(entry);
    _saveTimesToStorage();
    notifyListeners();
  }

  void _saveTimesToStorage() {
    storage.setItem(
      'times', jsonEncode(_entries.map((e) => e.toJson()).toList())
    );
  }

  void addOrUpdateTimeEntry(TimeEntry timeEntry) {
    int index = _entries.indexWhere((e) => e.id == timeEntry.id);
    if (index != -1) {
      //update existing time entry
      _entries[index] = timeEntry;
    } else {
      _entries.add(timeEntry);
    }
    _saveTimesToStorage();
    notifyListeners();
  }

  void deleteTimeEntry(String id) {
    _entries.removeWhere((entry) => entry.id == id);
    _saveTimesToStorage();
    notifyListeners();
  }

  // add a project
  void addProject(Project project) {
    if (!_projects.any((pro) => pro.name == project.name)) {
      _projects.add(project);
      notifyListeners();
    }
  }

  // delete a project
  void deleteProject(String id) {
    _projects.removeWhere((project) => project.id == id);
    notifyListeners();
  }

  // add a task
  void addTask(Task task) {
    if (!_tasks.any((ta) => ta.name == task.name)) {
      _tasks.add(task);
      notifyListeners();
    }
  }

  // delete a task
  void deleteTask(String id) {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
  }

  void removeTimeEntry(String id) {
    _entries.removeWhere((entries) => entries.id == id);
    _saveTimesToStorage();
    notifyListeners();
  }

}