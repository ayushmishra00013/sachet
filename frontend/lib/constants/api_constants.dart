// API Constants for the Sachet government complaint app
// This file contains all API endpoint definitions for the frontend

class ApiConstants {
  // Base API URL
  static const String baseUrl = 'http://localhost:5000/api';

  // Authentication Endpoints
  static const String login = '$baseUrl/auth/login';
  static const String register = '$baseUrl/auth/register';

  // Complaint Endpoints
  static const String createComplaint = '$baseUrl/complaints';
  static const String myComplaints = '$baseUrl/complaints/my';
  static const String complaintDetails =
      '$baseUrl/complaints/'; // Append ID: complaintDetails + id

  // Upload Endpoint
  static const String uploadImage = '$baseUrl/upload/image';

  // Admin Endpoints
  static const String adminLogin = '$baseUrl/admin/login';
  static const String adminComplaints = '$baseUrl/admin/complaints';
  static const String adminComplaintStatus =
      '$baseUrl/admin/complaints/'; // Append ID: adminComplaintStatus + id + '/status'
  static const String adminDashboardStats = '$baseUrl/admin/dashboard/stats';

  // Request Headers
  static Map<String, String> getAuthHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Complaint Categories
  static const List<String> complaintCategories = [
    'garbage',
    'street_light',
    'road',
    'water',
    'electricity',
    'other',
  ];

  // Complaint Status Types
  static const List<String> complaintStatuses = [
    'pending',
    'in_progress',
    'resolved',
    'rejected',
  ];

  // Complaint Priority Levels
  static const List<String> priorityLevels = ['low', 'medium', 'high'];

  // Admin Roles
  static const List<String> adminRoles = ['super_admin', 'admin', 'operator'];

  // API Pagination Default Values
  static const int defaultPageSize = 10;
  static const int defaultPageNumber = 1;

  // File Upload Constraints
  static const int maxFileUploadSizeMB = 5;
  static const List<String> allowedImageFormats = ['jpg', 'jpeg', 'png'];

  // Query Parameters
  static const String paramPage = 'page';
  static const String paramLimit = 'limit';
  static const String paramSearch = 'search';
  static const String paramStatus = 'status';
  static const String paramCategory = 'category';
  static const String paramStartDate = 'start_date';
  static const String paramEndDate = 'end_date';

  // Admin API Response Keys
  static const String keyTotalComplaints = 'total_complaints';
  static const String keyPendingComplaints = 'pending_complaints';
  static const String keyResolvedComplaints = 'resolved_complaints';
  static const String keyMonthlyComplaints = 'monthly_complaints';
}
