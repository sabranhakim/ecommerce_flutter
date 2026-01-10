import 'package:flutter/material.dart';
import '../models/user.dart';

class UserDetailScreen extends StatelessWidget {
  final User user;

  UserDetailScreen({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('ID: ${user.id}', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Email: ${user.email}', style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text('Role: ${user.role}', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}
