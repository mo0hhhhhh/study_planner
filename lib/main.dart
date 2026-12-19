// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'database_helper.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseHelper.initDatabase();
  runApp(const StudyPlannerApp());
}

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
  final List _goals = [];

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    final goals = await DatabaseHelper.getGoals();
    if (!mounted) {
      return;
    }
    setState(() {
      _goals
        ..clear()
        ..addAll(goals);
    });
  }

  int get _totalHours =>
      _goals.fold(0, (sum, goal) => sum + (goal['hours'] as int));

  int get _completedGoals =>
      _goals.where((goal) => goal['done'] as bool).length;

  int get _remainingGoals => _goals.length - _completedGoals;

  Future<void> _toggleGoal(int index) async {
    final goal = _goals[index];
    final id = goal['id'] as int;
    final newDone = !(goal['done'] as bool);

    await DatabaseHelper.updateGoal(id, newDone);
    if (!mounted) {
      return;
    }

    setState(() {
      _goals[index]['done'] = newDone;
    });
  }

  Future<void> _deleteGoal(int index) async {
    final id = _goals[index]['id'] as int;

    await DatabaseHelper.deleteGoal(id);
    if (!mounted) {
      return;
    }

    setState(() {
      _goals.removeAt(index);
    });
  }

  Future<void> _openAddGoalScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddGoalScreen()),
    );

    if (result == null || !mounted) {
      return;
    }

    final id = await DatabaseHelper.insertGoal(result);
    if (!mounted) {
      return;
    }

    setState(() {
      _goals.add({
        'id': id,
        'subject': result['subject'],
        'hours': result['hours'],
        'done': result['done'],
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Study Planner'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
      floatingActionButton: FloatingActionButton(
        onPressed: _openAddGoalScreen,
        child: const Icon(Icons.add),
      ),
    );
  }
}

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

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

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
      appBar: AppBar(
        title: const Text('Add Goal'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _subjectController,
              decoration: const InputDecoration(
                labelText: 'Subject',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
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