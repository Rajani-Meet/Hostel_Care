import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/providers/complaint_provider.dart';
import 'package:hostel_care/screens/assign_staff_screen.dart';
import 'package:hostel_care/app.dart';

class ManageComplaintsScreen extends StatefulWidget {
  const ManageComplaintsScreen({super.key});

  @override
  State<ManageComplaintsScreen> createState() => _ManageComplaintsScreenState();
}

class _ManageComplaintsScreenState extends State<ManageComplaintsScreen> {
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ComplaintProvider>(context, listen: false).loadComplaints();
    });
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

  void _showStatusDialog(String complaintId, String currentStatus) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update Status',
            style: TextStyle(fontWeight: FontWeight.w700)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: ['Open', 'In Progress', 'Resolved'].map((status) {
            return Container(
              margin: EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: currentStatus == status
                    ? AppColors.accent.withValues(alpha: 0.1)
                    : AppColors.inputFill,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: currentStatus == status
                      ? AppColors.accent.withValues(alpha: 0.3)
                      : AppColors.border,
                ),
              ),
              child: ListTile(
                title: Text(status,
                    style: TextStyle(fontWeight: FontWeight.w600)),
                leading: Radio<String>(
                  value: status,
                  groupValue: currentStatus,
                  activeColor: AppColors.accent,
                  onChanged: (val) {
                    Provider.of<ComplaintProvider>(context, listen: false)
                        .updateComplaintStatus(complaintId, val!);
                    Navigator.pop(context);
                  },
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(title: Text('Manage Complaints')),
      body: Column(
        children: [
          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
            child: Row(
              children: ['All', 'Open', 'In Progress', 'Resolved'].map(
                (filter) {
                  final isSelected = _filterStatus == filter;
                  return Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _filterStatus = filter),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.accent.withValues(alpha: 0.15)
                              : AppColors.card,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.accent.withValues(alpha: 0.4)
                                : AppColors.border,
                          ),
                        ),
                        child: Text(
                          filter,
                          style: TextStyle(
                            color:
                                isSelected ? AppColors.accent : AppColors.textMuted,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ).toList(),
            ),
          ),
          SizedBox(height: 4),

          Expanded(
            child: Consumer<ComplaintProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return Center(
                      child:
                          CircularProgressIndicator(color: AppColors.accent));
                }

                final complaints = provider.complaints.where((c) {
                  if (_filterStatus == 'All') return true;
                  return c.status == _filterStatus;
                }).toList();

                if (complaints.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox_rounded,
                            size: 48, color: AppColors.textMuted),
                        SizedBox(height: 12),
                        Text('No complaints found',
                            style: TextStyle(color: AppColors.textMuted)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  itemCount: complaints.length,
                  itemBuilder: (context, index) {
                    final complaint = complaints[index];
                    return Container(
                      margin: EdgeInsets.only(bottom: 12),
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(complaint.status)
                                      .withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  complaint.status.toUpperCase(),
                                  style: TextStyle(
                                    color: _getStatusColor(complaint.status),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 10,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              if (complaint.priority == 'High')
                                Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color:
                                        AppColors.high.withValues(alpha: 0.12),
                                    borderRadius:
                                        BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.warning_amber_rounded,
                                          size: 12,
                                          color: AppColors.high),
                                      SizedBox(width: 4),
                                      Text(
                                        'HIGH',
                                        style: TextStyle(
                                          color: AppColors.high,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          SizedBox(height: 12),
                          Text(
                            complaint.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.location_on_outlined,
                                  size: 13, color: AppColors.textMuted),
                              SizedBox(width: 4),
                              Text(
                                complaint.location,
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  icon: Icon(
                                      Icons.edit_note_rounded,
                                      size: 16),
                                  label: Text('Status'),
                                  onPressed: () => _showStatusDialog(
                                    complaint.id,
                                    complaint.status,
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    padding: EdgeInsets.symmetric(
                                        vertical: 10),
                                  ),
                                ),
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    gradient: AppColors.accentGradient,
                                    borderRadius: BorderRadius.circular(
                                        AppRadius.md),
                                  ),
                                  child: ElevatedButton.icon(
                                    icon: Icon(
                                        Icons.person_add_rounded,
                                        size: 16,
                                        color: Colors.white),
                                    label: Text('Assign',
                                        style: TextStyle(
                                            color: Colors.white)),
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AssignStaffScreen(
                                            complaintId: complaint.id,
                                          ),
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor:
                                          Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      padding:
                                          EdgeInsets.symmetric(
                                              vertical: 10),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
