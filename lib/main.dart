// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

void main() {
  runApp(const StudyPlannerApp());
}

// STATIC: Root application widget
class StudyPlannerApp extends StatelessWidget {
  const StudyPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: StudyPlannerScreen(),
    );
  }
}

class StudyPlannerScreen extends StatefulWidget {
  const StudyPlannerScreen({super.key});

  @override
  State<StudyPlannerScreen> createState() => _StudyPlannerScreenState();
}

class _StudyPlannerScreenState extends State<StudyPlannerScreen> {
  // LOGIC: Goals list
  final List _goals = [
    {'subject': 'Mobile Application Development', 'hours': 2, 'done': false},
    {'subject': 'Database Systems', 'hours': 3, 'done': false},
    {'subject': 'Weekly Revision', 'hours': 1, 'done': false},
  ];

  // LOGIC: Computed statistics getters
  int get _totalHours =>
      _goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));

  int get _completedGoals =>
      _goals.where((goal) => goal['done'] as bool).length;

  int get _remainingGoals => _goals.length - _completedGoals;

  // LOGIC: Toggle done state
  void _toggleGoal(int index) {
    setState(() {
      _goals[index]['done'] = !(_goals[index]['done'] as bool);
    });
  }

  // LOGIC: Delete goal
  void _deleteGoal(int index) {
    setState(() {
      _goals.removeAt(index);
    });
  }

  // LOGIC: Open AddGoalScreen and wait for returned goal
  Future<void> _openAddGoalScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddGoalScreen()),
    );

    if (result == null || !mounted) {
      return;
    }

    setState(() {
      _goals.add(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: Top app bar with title
      appBar: AppBar(
        title: const Text('My Study Planner'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // STATIC: Summary statistics row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Total hours',
                    value: '$_totalHours',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Completed goals',
                    value: '$_completedGoals',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Remaining goals',
                    value: '$_remainingGoals',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            // STATIC: Section heading
            const Text(
              'Study Goals',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _goals.isEmpty
                  ? const Center(
                      child: Text(
                        'No study goals yet. Tap + to add one.',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _goals.length,
                      itemBuilder: (context, index) {
                        final goal = _goals[index];
                        final isDone = goal['done'] as bool;

                        return Card(
                          child: ListTile(
                            // CONNECTION: Toggle goal done status
                            leading: Checkbox(
                              value: isDone,
                              onChanged: (_) => _toggleGoal(index),
                            ),
                            onTap: () => _toggleGoal(index),
                            title: Text(
                              goal['subject'] as String,
                              style: TextStyle(
                                decoration: isDone
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: Colors.black,
                                decorationThickness: 2,
                              ),
                            ),
                            subtitle: Text('${goal['hours']} hours'),
                            // CONNECTION: Delete goal
                            trailing: IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteGoal(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      // CONNECTION: Open AddGoalScreen via Navigator.push
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// STATIC: Reusable summary card widget
class _StatCard extends StatelessWidget {
  final String label;
  final String value;

  const _StatCard({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// STATIC: Second screen to add a new goal
class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  // LOGIC: Controllers and validation error state
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  // LOGIC: Validate inputs and return goal map via Navigator.pop
  void _saveGoal() {
    final subject = _subjectController.text.trim();
    final hours = int.tryParse(_hoursController.text.trim());

    if (subject.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a subject name.';
      });
      return;
    }

    if (hours == null || hours <= 0) {
      setState(() {
        _errorMessage = 'Hours must be a number greater than 0.';
      });
      return;
    }

    Navigator.pop(context, {
      'subject': subject,
      'hours': hours,
      'done': false,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App bar for AddGoalScreen
      appBar: AppBar(
        title: const Text('Add Goal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // STATIC: Subject TextField
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // STATIC: Hours TextField
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Hours',
                border: OutlineInputBorder(),
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 16),
            // CONNECTION: Save button returning new goal
            ElevatedButton(
              onPressed: _saveGoal,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}