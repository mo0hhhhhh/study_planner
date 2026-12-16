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
      home: PhaseOneScreen(),
    );
  }
}

// STATIC: Static screen for Phase 1
class PhaseOneScreen extends StatelessWidget {
  const PhaseOneScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: Top app bar with title
      appBar: AppBar(
        title: const Text('My Study Planner'),
      ),
      // STATIC: Heading and hard-coded goal cards
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Study Goals',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Card(
              child: ListTile(
                title: Text('Mobile Application Development'),
                subtitle: Text('2 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Database Systems'),
                subtitle: Text('3 hours'),
              ),
            ),
            Card(
              child: ListTile(
                title: Text('Weekly Revision'),
                subtitle: Text('1 hour'),
              ),
            ),
          ],
        ),
      ),
      // STATIC: Floating action button with no logic yet
      floatingActionButton: FloatingActionButton(
        onPressed: null,
        child: const Icon(Icons.add),
      ),
    );
  }
}