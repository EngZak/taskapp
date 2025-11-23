import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ProjectCard extends StatelessWidget {
  final String title;
  final String description;
  final int teamCount;
  final DateTime startDate;
  final DateTime deadline;
  final VoidCallback? onTap;

  const ProjectCard({
    super.key,
    required this.title,
    required this.description,
    required this.teamCount,
    required this.startDate,
    required this.deadline,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM');

    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 0.8,
        margin:  EdgeInsets.only(bottom: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        child: Container(
          padding:  EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: Colors.brown[50],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(
                title,
                style:  TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
               SizedBox(height: 6),
              // Description
              Text(
                description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 13,
                ),
              ),
               SizedBox(height: 12),

              // Info row (team, date)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Team count
                  Row(
                    children: [
                       Icon(Icons.group_outlined,
                          color: Colors.brown[700], size: 18),
                       SizedBox(width: 4),
                      Text(
                        "$teamCount Members",
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),

                  // Dates
                  Row(
                    children: [
                      Icon(Icons.calendar_today_outlined,
                          color: Colors.brown[400], size: 16),
                      SizedBox(width: 4),
                      Text(
                        "${dateFormat.format(startDate)} → ${dateFormat.format(deadline)}",
                        style: TextStyle(fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
