import 'package:supabase_flutter/supabase_flutter.dart' as supabase;
import 'package:hostel_care/models/complaint_model.dart';

class ComplaintRepository {
  final _supabase = supabase.Supabase.instance.client;

  Future<Complaint> createComplaint(Complaint complaint) async {
    // We send payload without ID/Timestamp, let DB handle it, then return full object
    final response = await _supabase
        .from('complaints')
        .insert({
          'user_id': complaint.userId,
          'title': complaint.title,
          'description': complaint.description,
          'category': complaint.category,
          'location': complaint.location,
          'priority': complaint.priority,
          'status': complaint.status,
        })
        .select()
        .single();

    return Complaint.fromMap(response);
  }

  Future<List<Complaint>> getComplaints({String? userId}) async {
    var query = _supabase.from('complaints').select();

    if (userId != null) {
      query = query.eq('user_id', userId);
    }

    final response = await query.order('created_at', ascending: false);

    return (response as List).map((map) => Complaint.fromMap(map)).toList();
  }

  Future<void> updateComplaint(Complaint complaint) async {
    await _supabase
        .from('complaints')
        .update({
          'title': complaint.title,
          'description': complaint.description,
          'category': complaint.category,
          'location': complaint.location,
          'priority': complaint.priority,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', complaint.id);
  }

  Future<void> updateComplaintStatus(String id, String status) async {
    await _supabase
        .from('complaints')
        .update({
          'status': status,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id);
  }

  Future<void> deleteComplaint(String id) async {
    await _supabase.from('complaints').delete().eq('id', id);
  }
}
