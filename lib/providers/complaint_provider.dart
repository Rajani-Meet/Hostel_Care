import 'package:flutter/foundation.dart';
import 'package:hostel_care/models/complaint_model.dart';
import 'package:hostel_care/repositories/complaint_repository.dart';

class ComplaintProvider with ChangeNotifier {
  final ComplaintRepository _repository = ComplaintRepository();
  List<Complaint> _complaints = [];
  bool _isLoading = false;

  List<Complaint> get complaints => _complaints;
  bool get isLoading => _isLoading;

  Future<void> loadComplaints({String? userId}) async {
    _isLoading = true;
    notifyListeners();

    try {
      _complaints = await _repository.getComplaints(userId: userId);
    } catch (e) {
      debugPrint("Error loading complaints: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createComplaint(Complaint complaint) async {
    try {
      final newComplaint = await _repository.createComplaint(complaint);
      _complaints.insert(0, newComplaint); // Add newly created complaint to top
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error creating complaint: $e");
      return false;
    }
  }

  Future<bool> updateComplaint(Complaint complaint) async {
    try {
      await _repository.updateComplaint(complaint);
      final index = _complaints.indexWhere((c) => c.id == complaint.id);
      if (index != -1) {
        _complaints[index] = complaint;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint("Error updating complaint: $e");
      return false;
    }
  }

  Future<void> deleteComplaint(String id) async {
    try {
      await _repository.deleteComplaint(id);
      _complaints.removeWhere((c) => c.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint("Error deleting complaint: $e");
    }
  }

  Future<bool> updateComplaintStatus(String id, String status) async {
    try {
      final index = _complaints.indexWhere((c) => c.id == id);
      if (index == -1) return false;

      final updatedComplaint = Complaint(
        id: _complaints[index].id,
        userId: _complaints[index].userId,
        title: _complaints[index].title,
        description: _complaints[index].description,
        category: _complaints[index].category,
        location: _complaints[index].location,
        priority: _complaints[index].priority,
        status: status,
        assignedTo: _complaints[index].assignedTo,
        createdAt: _complaints[index].createdAt,
        updatedAt: DateTime.now(),
      );

      await _repository.updateComplaint(updatedComplaint);
      _complaints[index] = updatedComplaint;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error updating status: $e");
      return false;
    }
  }
}
