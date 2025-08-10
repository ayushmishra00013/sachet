import 'package:flutter/material.dart';
import '../models/complaint.dart';
import '../services/complaint_service.dart';

class ComplaintProvider with ChangeNotifier {
  final ComplaintService _complaintService = ComplaintService();
  List<Complaint> _complaints = [];
  bool _isLoading = false;

  List<Complaint> get complaints => _complaints;
  bool get isLoading => _isLoading;

  Future<void> loadComplaints() async {
    _isLoading = true;
    notifyListeners();

    _complaints = await _complaintService.getUserComplaints();

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> submitComplaint(Complaint complaint) async {
    _isLoading = true;
    notifyListeners();

    final success = await _complaintService.submitComplaint(complaint);
    if (success) {
      _complaints.insert(0, complaint); // Add to beginning of list
    }

    _isLoading = false;
    notifyListeners();
    return success;
  }
}
