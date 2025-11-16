import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/time_entry.dart';
import 'package:time_tracker/providers/time_entry_provider.dart';
import 'package:time_tracker/models/project.dart';
import 'package:time_tracker/models/task.dart';
import 'package:time_tracker/widgets/add_project_dialog.dart';
import 'package:time_tracker/widgets/add_task_dialog.dart';

class AddTimeEntryScreen extends StatefulWidget {
  final TimeEntry? initialTime;

  const AddTimeEntryScreen({Key? key, this.initialTime}) : super(key: key);

  @override
  _AddTimeEntryScreenState createState() => _AddTimeEntryScreenState();
}

class _AddTimeEntryScreenState extends State<AddTimeEntryScreen> {

  String? _selectedProjectId;
  String? _selectedTaskId;
  DateTime _selectedDate = DateTime.now();
  late TextEditingController _totalTimeController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialTime?.projectId;
    _selectedTaskId = widget.initialTime?.taskId;
    _selectedDate = widget.initialTime?.date ?? DateTime.now();
    _totalTimeController = TextEditingController(
        text: widget.initialTime?.totalTime.toString() ?? '');
    _notesController = TextEditingController(text: widget.initialTime?.notes ?? '');
  }

  @override
  Widget build(BuildContext context) {
    final timeEntryProvider = Provider.of<TimeEntryProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          textAlign: TextAlign.center,
            widget.initialTime != null ? 'Edit Time Entry' : 'Add Time Entry'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Padding(padding: const EdgeInsets.only(bottom: 8),
              child: buildProjectDropdown(timeEntryProvider),),
            Padding(padding: const EdgeInsets.only(bottom: 8),
              child: buildTaskDropdown(timeEntryProvider),),
            buildDateField(_selectedDate),
            buildTextField(_totalTimeController, 'Total Time (hours)', TextInputType.number),
            buildTextField(_notesController, 'Note', TextInputType.multiline),
          ]
        )
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.all(8.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            minimumSize: Size(double.infinity, 50),
          ),
          onPressed: _saveTimeEntry,
          child: Text('Save Expense'),
        ),
      ),
    );
  }

  void _saveTimeEntry() {
    if (_totalTimeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please fill in all required fields!'))
      );
      return;
    }

    final timeEntry = TimeEntry(
      id: widget.initialTime?.id ?? DateTime.now().toString(),
      projectId: _selectedProjectId!,
      taskId: _selectedTaskId!,
      date: _selectedDate,
      totalTime: double.parse(_totalTimeController.text),
      notes: _notesController.text,
    );

    Provider.of<TimeEntryProvider>(context, listen: false)
        .addOrUpdateTimeEntry(timeEntry);
    Navigator.pop(context);
  }

  Widget buildTextField(
      TextEditingController controller, String label, TextInputType type) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
        keyboardType: type,
      ),
    );
  }

  String formattedDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _selectDate(DateTime selectedDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Widget buildDateField(DateTime selectedDate) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: TextEditingController(
            text: formattedDate(selectedDate)
        ),
        readOnly: true,
        decoration: InputDecoration(
          labelText: 'Date',
          border: OutlineInputBorder(),
          suffixIcon: IconButton(
            icon: Icon(Icons.calendar_today),
            onPressed: () => _selectDate(selectedDate),
          ),
        ),
        onTap: () => _selectDate(selectedDate),
      ),
    );
  }

  Widget buildProjectDropdown(TimeEntryProvider provider) {
    return DropdownButtonFormField<String>(
      value: _selectedProjectId,
      onChanged: (newValue) {
        if (newValue == 'New') {
          showDialog(
            context: context,
            builder: (context) => AddProjectDialog(onAdd: (newProject) {
              setState(() {
                _selectedProjectId =
                    newProject.id; // Automatically select the new category
                provider.addProject(
                    newProject); // Add to provider, assuming this method exists
              });
            }),
          );
        } else {
          setState(() => _selectedProjectId = newValue);
        }
      },
      items: provider.projects.map<DropdownMenuItem<String>>((project) {
        return DropdownMenuItem<String>(
          value: project.id,
          child: Text(project.name),
        );
      }).toList()
        ..add(DropdownMenuItem(
          value: "New",
          child: Text("Add New Project"),
        )),
      decoration: InputDecoration(
        labelText: 'Project',
        border: OutlineInputBorder(),
      ),
    );
  }

  Widget buildTaskDropdown(TimeEntryProvider provider) {
    return DropdownButtonFormField<String>(
      value: _selectedTaskId,
      onChanged: (newValue) {
        if (newValue == 'New') {
          showDialog(
            context: context,
            builder: (context) => AddTaskDialog(onAdd: (newTask) {
              setState(() {
                _selectedTaskId =
                    newTask.id; // Automatically select the new category
                provider.addTask(
                    newTask); // Add to provider, assuming this method exists
              });
            }),
          );
        } else {
          setState(() => _selectedTaskId = newValue);
        }
      },
      items: provider.tasks.map<DropdownMenuItem<String>>((task) {
        return DropdownMenuItem<String>(
          value: task.id,
          child: Text(task.name),
        );
      }).toList()
        ..add(DropdownMenuItem(
          value: "New",
          child: Text("Add New Task"),
        )),
      decoration: InputDecoration(
        labelText: 'Task',
        border: OutlineInputBorder(),
      ),
    );
  }

}