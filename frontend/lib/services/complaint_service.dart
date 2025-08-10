import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/complaint.dart';

class ComplaintService {
  static const String _complaintsKey = 'complaints';

  // Categories for complaints
  static const List<String> categories = [
    'Garbage Collection',
    'Street Lights',
    'Road Damage',
    'Water Supply',
    'Drainage',
    'Public Transport',
    'Noise Pollution',
    'Other',
  ];

  // Submit a new complaint
  Future<bool> submitComplaint(Complaint complaint) async {
    try {
      // In a real app, this would send to government API
      // For now, we'll store locally
      final prefs = await SharedPreferences.getInstance();
      final complaintsJson = prefs.getString(_complaintsKey) ?? '[]';
      final List<dynamic> complaints = jsonDecode(complaintsJson);

      complaints.add(complaint.toJson());
      await prefs.setString(_complaintsKey, jsonEncode(complaints));

      // Simulate API call
      await Future.delayed(const Duration(seconds: 1));
      return true;
    } catch (e) {
      print('Error submitting complaint: $e');
      return false;
    }
  }

  // Get user's complaints
  Future<List<Complaint>> getUserComplaints() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final complaintsJson = prefs.getString(_complaintsKey) ?? '[]';
      final List<dynamic> complaintsData = jsonDecode(complaintsJson);

      return complaintsData
          .map((data) => Complaint.fromJson(data))
          .toList()
          .reversed
          .toList(); // Show newest first
    } catch (e) {
      print('Error fetching complaints: $e');
      return [];
    }
  }

  // Generate unique ID for complaint
  String generateComplaintId() {
    return 'COMPLAINT_${DateTime.now().millisecondsSinceEpoch}';
  }
}
