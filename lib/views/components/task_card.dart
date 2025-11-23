import 'package:flutter/material.dart';

class TaskCard extends StatelessWidget {
  final String title;
  final String description;
  final String status;
  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    required this.title,
    required this.description,
    required this.status,
    this.onTap,
  });

  Color _statusColor() {
    switch (status.toLowerCase()) {
      case 'done':
        return Colors.green;
      case 'in progress':
        return Colors.orange;
      default:
        return Colors.brown;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      color: _statusColor(),
      margin: EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(title,
            style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(description,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: _statusColor(),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
