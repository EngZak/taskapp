import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:taskapp/viewmodels/auth/auth_vm.dart';

class UserDetailsScreen extends StatelessWidget {
  const UserDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = FirebaseAuth.instance;
    final db = FirebaseFirestore.instance;
    final current = auth.currentUser;

    if (current == null) {
      return const Center(
        child: Text('No user is signed in'),
      );
    }

    final userDocRef = db.collection('users').doc(current.uid);

    return Scaffold(
      appBar: AppBar(
        title: Text('Your Profile'),
      ),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: userDocRef.snapshots(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('Error: ${snap.error}'));
          }
          if (!snap.hasData || !snap.data!.exists) {
            return Center(child: Text('User document not found'));
          }

          Map<String, dynamic> data = snap.data!.data()!;
          String name = (data['name'] as String?) ?? current.displayName ?? 'Unnamed';
          String email = (data['email'] as String?) ?? current.email ?? 'No email';
          String phone = (data['phone'] as String?) ?? current.phoneNumber ?? 'No phone';
          String uid = current.uid;

          return SingleChildScrollView(
            padding: EdgeInsets.all(16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  child: Text(
                    _initialsFromName(name),
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 16),
                Text(name, style: Theme.of(context).textTheme.titleLarge),
                SizedBox(height: 24),

                _InfoTile(icon: Icons.email_outlined, label: 'Email', value: email),
                SizedBox(height: 12),
                _InfoTile(icon: Icons.phone_outlined, label: 'Phone', value: phone),
                SizedBox(height: 12),
                _InfoTile(icon: Icons.badge_outlined, label: 'User ID', value: uid),
                 SizedBox(height: 24),

                if (current.metadata.creationTime != null)
                  _InfoTile(
                    icon: Icons.event_available_outlined,
                    label: 'Created',
                    value: current.metadata.creationTime!.toLocal().toString(),
                  ),
                SizedBox(height: 12),
                if (current.metadata.lastSignInTime != null)
                  _InfoTile(
                    icon: Icons.login_outlined,
                    label: 'Last sign-in',
                    value: current.metadata.lastSignInTime!.toLocal().toString(),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _initialsFromName(String name) {
    List<String> parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      String s = parts.first;
      return (s.length <= 2 ? s : s.substring(0, 2)).toUpperCase();
    }
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelMedium),
              const SizedBox(height: 2),
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}