import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:hostel_care/models/complaint_model.dart';
import 'package:hostel_care/app.dart';

class ComplaintDetailScreen extends StatelessWidget {
  final Complaint complaint;

  const ComplaintDetailScreen({super.key, required this.complaint});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Complaint Details'),
        leading: IconButton(
          icon: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(AppRadius.sm),
              border: Border.all(color: AppColors.border),
            ),
            child: Icon(Icons.arrow_back_rounded, size: 18),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16),
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: _getStatusColor(complaint.status).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: _getStatusColor(complaint.status).withValues(alpha: 0.3),
              ),
            ),
            alignment: Alignment.center,
            child: Text(
              complaint.status,
              style: TextStyle(
                color: _getStatusColor(complaint.status),
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    complaint.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                  SizedBox(height: 10),

                  // Meta info
                  Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _buildMetaChip(
                          Icons.tag_rounded,
                          '#${complaint.id.length >= 7 ? complaint.id.substring(0, 7).toUpperCase() : complaint.id.toUpperCase()}',
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          margin: EdgeInsets.symmetric(horizontal: 12),
                          color: AppColors.border,
                        ),
                        _buildMetaChip(
                          Icons.calendar_today_rounded,
                          DateFormat('MMM d, y').format(complaint.createdAt),
                        ),
                        Container(
                          width: 1,
                          height: 20,
                          margin: EdgeInsets.symmetric(horizontal: 12),
                          color: AppColors.border,
                        ),
                        _buildMetaChip(
                          Icons.location_on_outlined,
                          complaint.location,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),

                  // Description
                  Text(
                    complaint.description,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15,
                      height: 1.6,
                    ),
                  ),
                  SizedBox(height: 28),

                  // Info Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildInfoCard(
                          'Category',
                          complaint.category,
                          Icons.category_rounded,
                          AppColors.accent,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: _buildInfoCard(
                          'Priority',
                          complaint.priority,
                          Icons.flag_rounded,
                          complaint.priority == 'High'
                              ? AppColors.high
                              : AppColors.inProgress,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24),

                  // Assigned Staff
                  if (complaint.status != 'Pending')
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(Icons.person_rounded,
                                color: Colors.white, size: 24),
                          ),
                          SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'ASSIGNED STAFF',
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  complaint.assignedTo ?? 'Pending Assignment',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: AppColors.accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.phone_rounded,
                                color: AppColors.accent, size: 18),
                          ),
                        ],
                      ),
                    ),
                  SizedBox(height: 28),

                  // Timeline
                  Text(
                    'Activity Timeline',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 20),
                  _buildTimelineItem(
                    isFirst: true,
                    isLast: false,
                    isDone: true,
                    title: 'Complaint Filed',
                    date: DateFormat('MMM d, y â€¢ h:mm a')
                        .format(complaint.createdAt),
                    description: 'Ticket created successfully.',
                    icon: Icons.check_rounded,
                  ),
                  _buildTimelineItem(
                    isFirst: false,
                    isLast: false,
                    isDone: complaint.status != 'Open',
                    title: 'Assigned to Maintenance',
                    date: complaint.status != 'Open'
                        ? DateFormat('MMM d, y â€¢ h:mm a').format(
                            complaint.createdAt.add(const Duration(hours: 4)))
                        : '',
                    description: complaint.status != 'Open'
                        ? '${complaint.assignedTo ?? "Staff"} has been assigned.'
                        : 'Pending assignment.',
                    icon: Icons.person_add_rounded,
                  ),
                  _buildTimelineItem(
                    isFirst: false,
                    isLast: false,
                    isDone: complaint.status == 'Resolved',
                    title: 'Inspection Scheduled',
                    date: complaint.status == 'Resolved'
                        ? DateFormat('MMM d, y â€¢ h:mm a').format(
                            complaint.createdAt.add(const Duration(days: 1)))
                        : '',
                    description: 'Technician will visit ${complaint.location}.',
                    icon: Icons.access_time_rounded,
                  ),
                  _buildTimelineItem(
                    isFirst: false,
                    isLast: true,
                    isDone: complaint.status == 'Resolved',
                    title: 'Resolution',
                    date: complaint.status == 'Resolved'
                        ? DateFormat('MMM d, y').format(complaint.updatedAt)
                        : '',
                    description: complaint.status == 'Resolved'
                        ? 'Issue has been resolved.'
                        : 'Pending resolution.',
                    icon: Icons.check_circle_outlined,
                  ),
                ],
              ),
            ),
          ),

          // Bottom Bar
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                  top: BorderSide(color: AppColors.border, width: 1)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                label: Text(
                  'Message Support',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.card,
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaChip(IconData icon, String text) {
    return Expanded(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.accent),
          SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
      String label, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          SizedBox(height: 10),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: AppColors.textMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),
          SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem({
    required bool isFirst,
    required bool isLast,
    required bool isDone,
    required String title,
    required String date,
    required String description,
    required IconData icon,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    gradient: isDone ? AppColors.accentGradient : null,
                    color: isDone ? null : Colors.transparent,
                    shape: BoxShape.circle,
                    border: isDone
                        ? null
                        : Border.all(color: AppColors.textMuted, width: 1.5),
                  ),
                  child: Icon(
                    icon,
                    size: 14,
                    color: isDone ? Colors.white : AppColors.textMuted,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(1),
                        color: isDone
                            ? AppColors.accent.withValues(alpha: 0.3)
                            : AppColors.border,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: isDone
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (date.isNotEmpty) ...[
                    SizedBox(height: 3),
                    Text(
                      date,
                      style: TextStyle(
                        color: AppColors.accent,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                  SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'open':
        return AppColors.open;
      case 'in progress':
      case 'active':
        return AppColors.inProgress;
      case 'resolved':
      case 'fixed':
        return AppColors.resolved;
      default:
        return AppColors.textMuted;
    }
  }
}
