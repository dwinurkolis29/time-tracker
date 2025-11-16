import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:time_tracker/models/time_entry.dart';
import 'package:time_tracker/providers/time_entry_provider.dart';
import 'package:time_tracker/screens/add_time_entry_screen.dart';

class HomeScreen extends StatefulWidget {

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Time Tracker'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white.withOpacity(0.5),
          tabs: const [
            Tab(text: 'All Entries'),
            Tab(text: 'Projects'),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green),
              child: Center(
                child: Text('Menu',
                    style: TextStyle(color: Colors.white, fontSize: 24)),
              ),
            ),
            ListTile(
              leading: Icon(Icons.folder, color: Colors.green[800]),
              title: Text('Projects'),
              onTap: () {
                Navigator.pop(context); // This closes the drawer
                Navigator.pushNamed(context, '/manage_projects');
              },
            ),
            ListTile(
              leading: Icon(Icons.note_alt, color: Colors.green[800]),
              title: Text('Taks'),
              onTap: () {
                Navigator.pop(context); // This closes the drawer
                Navigator.pushNamed(context, '/manage_taks');
              },
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          buildAllEntries(context),
          buildTimeEntryByProject(context),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (context) => AddTimeEntryScreen())),
        tooltip: 'Add Time Entry',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget buildAllEntries(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_off, size: 50),
                Text('No time entries yet!'),
                Text('Tap the + button to add a new time entry'),
              ],
            ),
          );
        }
        return ListView.builder(
          itemCount: provider.entries.length,
          itemBuilder: (context, index) {
            final timeEntry = provider.entries[index];
            String formattedDate =
            DateFormat('MMM dd, yyyy').format(timeEntry.date);
            return Dismissible(
                key: Key(timeEntry.id),
                direction: DismissDirection.endToStart,
                onDismissed: (direction) {
                  provider.removeTimeEntry(timeEntry.id);
                },
                background: Container(
                  color: Colors.red,
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                child: Card(
                  color: Colors.green[100],
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  child: ListTile(
                    title: Text(
                        "Total time : ${timeEntry.totalTime.toStringAsFixed(2)} hours"
                    ),
                    subtitle: Text(
                      "$formattedDate - Project: ${getProjectNameById(context, timeEntry.projectId)}"
                    ),
                    isThreeLine: true,
                  ),
                )
            );
          },
        );
      },
    );
  }

  Widget buildTimeEntryByProject(BuildContext context) {
    return Consumer<TimeEntryProvider>(
      builder: (context, provider, child) {
        if (provider.entries.isEmpty) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.timer_off, size: 50),
                Text('No time entries yet!'),
                Text('Tap the + button to add a new time entry'),
              ],
            ),
          );
        }

        //grouping entries by project
        var groupedEntries = groupBy(provider.entries, (TimeEntry e) => e.projectId);
        return ListView(
          children: groupedEntries.entries.map((entry) {
            String projectName = getProjectNameById(
                context, entry.key); // Ensure you implement this function
            double total = entry.value.fold(
                0.0, (double prev, TimeEntry element) => prev + element.totalTime);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(
                    "$projectName - Total: \$${total.toStringAsFixed(2)}",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                ),
                ListView.builder(
                  physics:
                  NeverScrollableScrollPhysics(), // to disable scrolling within the inner list view
                  shrinkWrap:
                  true, // necessary to integrate a ListView within another ListView
                  itemCount: entry.value.length,
                  itemBuilder: (context, index) {
                    TimeEntry timeEntry = entry.value[index];
                    return ListTile(
                      leading:
                      Icon(Icons.monetization_on, color: Colors.green[800]),
                      title: Text(
                          "Time: \$${timeEntry.totalTime.toStringAsFixed(2)} hours"),
                      subtitle: Text(DateFormat('MMM dd, yyyy')
                          .format(timeEntry.date)),
                    );
                  },
                ),
              ],
            );
          }).toList(),
        );
      },
    );
  }

  String getProjectNameById(BuildContext context, String projectId) {
    var project = Provider.of<TimeEntryProvider>(context, listen: false)
        .projects
        .firstWhere((pro) => pro.id == projectId);
    return project.name;
  }

}