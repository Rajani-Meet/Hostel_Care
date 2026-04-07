import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hostel_care/providers/complaint_provider.dart';
import 'package:hostel_care/app.dart';

class AssignStaffScreen extends StatefulWidget {
  final String complaintId;
  const AssignStaffScreen({super.key, required this.complaintId});

  @override
  State<AssignStaffScreen> createState() => _AssignStaffScreenState();
}

class _AssignStaffScreenState extends State<AssignStaffScreen> {
  final List<Map<String, String>> _staffList = [
    {'name': 'Ramesh Kumar', 'role': 'Plumber', 'id': 'staff_001'},
    {'name': 'Suresh Singh', 'role': 'Electrician', 'id': 'staff_002'},
    {'name': 'Mahesh Gupta', 'role': 'Carpenter', 'id': 'staff_003'},
    {'name': 'Dinesh Patel', 'role': 'Cleaner', 'id': 'staff_004'},
    {'name': 'Rajesh Verma', 'role': 'Wi-Fi Tech', 'id': 'staff_005'},
  ];

  String? _selectedStaffId;
  String _searchQuery = '';

  Future<void> _assignStaff() async {
    if (_selectedStaffId == null) return;

    final staff = _staffList.firstWhere((s) => s['id'] == _selectedStaffId);
    final provider = Provider.of<ComplaintProvider>(context, listen: false);

    try {
      final complaint = provider.complaints.firstWhere(
        (c) => c.id == widget.complaintId,
      );
      final updatedComplaint = complaint.copyWith(
        assignedTo: staff['name'],
        status: 'In Progress',
      );

      final success = await provider.updateComplaint(updatedComplaint);

      if (success && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Assigned to ${staff['name']}'),
            backgroundColor: AppColors.resolved,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to assign: $e'),
            backgroundColor: AppColors.high,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _staffList.where((s) {
      final q = _searchQuery.toLowerCase();
      return s['name']!.toLowerCase().contains(q) ||
          s['role']!.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text('Assign Staff'),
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
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: TextField(
              onChanged: (val) => setState(() => _searchQuery = val),
              style: TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(
                hintText: 'Search staff...',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final staff = filtered[index];
                final isSelected = _selectedStaffId == staff['id'];

                return GestureDetector(
                  onTap: () =>
                      setState(() => _selectedStaffId = staff['id']),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(bottom: 10),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accent.withValues(alpha: 0.08)
                          : AppColors.card,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: isSelected
                            ? AppColors.accent.withValues(alpha: 0.4)
                            : AppColors.border,
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? AppColors.accentGradient
                                : null,
                            color: isSelected ? null : AppColors.inputFill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Center(
                            child: Text(
                              staff['name']![0],
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.textSecondary,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                staff['name']!,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                              SizedBox(height: 3),
                              Container(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.accent.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  staff['role']!,
                                  style: TextStyle(
                                    color: AppColors.accent,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              gradient: AppColors.accentGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check_rounded,
                                color: Colors.white, size: 16),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Confirm Button
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.surface,
              border:
                  Border(top: BorderSide(color: AppColors.border, width: 1)),
            ),
            child: SizedBox(
              width: double.infinity,
              height: 54,
              child: Container(
                decoration: BoxDecoration(
                  gradient: _selectedStaffId != null
                      ? AppColors.accentGradient
                      : null,
                  color: _selectedStaffId == null
                      ? AppColors.inputFill
                      : null,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  boxShadow: _selectedStaffId != null
                      ? [
                          BoxShadow(
                            color: AppColors.accent.withValues(alpha: 0.25),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: ElevatedButton(
                  onPressed:
                      _selectedStaffId == null ? null : _assignStaff,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    disabledBackgroundColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: Text(
                    'CONFIRM ASSIGNMENT',
                    style: TextStyle(
                      color: _selectedStaffId != null
                          ? Colors.white
                          : AppColors.textMuted,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
