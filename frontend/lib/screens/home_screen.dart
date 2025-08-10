import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/complaint_provider.dart';
import 'complaint_form_screen.dart';
import 'my_complaints_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ComplaintProvider>(context, listen: false).loadComplaints();
    });
  }

  void _logout() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.logout();

    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Clean Off-White background
      appBar: AppBar(
        title: const Text(
          'Sachet',
          style: TextStyle(
            fontFamily: 'SF Pro Display',
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Colors.white,
            letterSpacing: -0.3,
          ),
        ),
        backgroundColor: const Color(0xFF1A1A2E), // Deep Navy
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Welcome Card
            Consumer<AuthProvider>(
              builder: (context, authProvider, child) {
                return Card(
                  elevation: 8,
                  color: const Color(0xFFFFFFFF), // Pure White card
                  shadowColor: const Color(0x1A000000), // Subtle shadow
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF1A1A2E), // Deep Navy
                          Color(0xFF2E5266), // Slate Blue
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Welcome!',
                          style: TextStyle(
                            fontFamily: 'SF Pro Display',
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Hello ${authProvider.user?.name ?? 'Citizen'}',
                          style: const TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFD4AF37), // Elegant Gold
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Report city issues and help make our community better',
                          style: TextStyle(
                            fontFamily: 'SF Pro Text',
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.white70,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),

            const SizedBox(height: 16),

            // Action Buttons Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.0, // Changed from 1.2 to 1.0 for more height
              children: [
                _buildActionCard(
                  title: 'Submit Complaint',
                  subtitle: 'Report an issue',
                  icon: Icons.add_circle_outline,
                  color: const Color(0xFF1A1A2E), // Deep Navy
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ComplaintFormScreen(),
                      ),
                    );
                  },
                ),
                _buildActionCard(
                  title: 'My Complaints',
                  subtitle: 'Track your reports',
                  icon: Icons.list_alt,
                  color: const Color(0xFFD4AF37), // Elegant Gold
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MyComplaintsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Recent Complaints Summary
            Consumer<ComplaintProvider>(
              builder: (context, complaintProvider, child) {
                final recentComplaints = complaintProvider.complaints
                    .take(3)
                    .toList();

                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Recent Complaints',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => const MyComplaintsScreen(),
                                  ),
                                );
                              },
                              child: const Text('View All'),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        if (recentComplaints.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.inbox_outlined,
                                    size: 48,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    'No complaints yet',
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...recentComplaints.map(
                            (complaint) =>
                                _buildComplaintSummaryTile(complaint),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 8,
      color: const Color(0xFFFFFFFF), // Pure White card
      shadowColor: const Color(0x1A000000), // Subtle shadow
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16), // Reduced from 20 to 16
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.9), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min, // Added to prevent overflow
            children: [
              Icon(
                icon,
                size: 36,
                color: Colors.white,
              ), // Reduced from 44 to 36
              const SizedBox(height: 12), // Reduced from 16 to 12
              Flexible(
                // Wrapped in Flexible to prevent overflow
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'SF Pro Display',
                    fontSize: 16, // Reduced from 18 to 16
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2, // Added max lines
                  overflow: TextOverflow.ellipsis, // Added overflow handling
                ),
              ),
              const SizedBox(height: 4), // Reduced from 6 to 4
              Flexible(
                // Wrapped in Flexible to prevent overflow
                child: Text(
                  subtitle,
                  style: const TextStyle(
                    fontFamily: 'SF Pro Text',
                    fontSize: 12, // Reduced from 14 to 12
                    fontWeight: FontWeight.w400,
                    color: Colors.white70,
                    letterSpacing: -0.1,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1, // Added max lines
                  overflow: TextOverflow.ellipsis, // Added overflow handling
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildComplaintSummaryTile(complaint) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(complaint.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getCategoryIcon(complaint.category),
              color: _getStatusColor(complaint.status),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  complaint.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  complaint.category,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(complaint.status),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              complaint.status,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFD4AF37); // Elegant Gold
      case 'in progress':
        return const Color(0xFF2E5266); // Slate Blue
      case 'resolved':
        return const Color(0xFF28A745); // Professional Green
      case 'rejected':
        return const Color(0xFFDC3545); // Professional Red
      default:
        return const Color(0xFF6C757D); // Neutral Gray
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'garbage collection':
        return Icons.delete_outline;
      case 'street lights':
        return Icons.lightbulb_outline;
      case 'road damage':
        return Icons.construction;
      case 'water supply':
        return Icons.water_drop_outlined;
      case 'drainage':
        return Icons.water;
      case 'public transport':
        return Icons.directions_bus;
      case 'noise pollution':
        return Icons.volume_off;
      default:
        return Icons.report_problem_outlined;
    }
  }
}
