import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/complaint.dart';
import '../providers/complaint_provider.dart';
import '../utils/responsive.dart';

class MyComplaintsScreen extends StatefulWidget {
  const MyComplaintsScreen({super.key});

  @override
  State<MyComplaintsScreen> createState() => _MyComplaintsScreenState();
}

class _MyComplaintsScreenState extends State<MyComplaintsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  String _selectedFilter = 'All';

  final List<String> _filters = [
    'All',
    'Submitted',
    'In Progress',
    'Resolved',
    'Closed',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ComplaintProvider>(context, listen: false).loadComplaints();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  List<Complaint> _getFilteredComplaints(List<Complaint> complaints) {
    if (_selectedFilter == 'All') {
      return complaints;
    }
    return complaints
        .where((complaint) => complaint.status == _selectedFilter)
        .toList();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'submitted':
        return const Color(0xFFD4AF37);
      case 'in progress':
        return const Color(0xFF007AFF);
      case 'resolved':
        return const Color(0xFF28A745);
      case 'closed':
        return const Color(0xFF6C757D);
      default:
        return const Color(0xFF1A1A2E);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text(
          'My Complaints',
          style: ResponsiveTextStyles.getTitle(context).copyWith(
            color: Colors.white,
            fontSize: ResponsiveHelper.getFontSize(context, 18),
          ),
        ),
        backgroundColor: const Color(0xFF1A1A2E),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SafeArea(
          child: Column(
            children: [
              _buildFilterSection(),
              Expanded(
                child: Consumer<ComplaintProvider>(
                  builder: (context, complaintProvider, child) {
                    if (complaintProvider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF1A1A2E),
                          ),
                        ),
                      );
                    }

                    final filteredComplaints = _getFilteredComplaints(
                      complaintProvider.complaints,
                    );

                    if (filteredComplaints.isEmpty) {
                      return _buildEmptyState();
                    }

                    return RefreshIndicator(
                      onRefresh: () async {
                        await complaintProvider.loadComplaints();
                      },
                      color: const Color(0xFF1A1A2E),
                      child: ListView.builder(
                        padding: ResponsiveHelper.getResponsivePadding(context),
                        itemCount: filteredComplaints.length,
                        itemBuilder: (context, index) {
                          final complaint = filteredComplaints[index];
                          return _buildComplaintCard(complaint);
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilterSection() {
    return Container(
      height: 60,
      color: Colors.white,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilterChip(
              label: Text(
                filter,
                style: ResponsiveTextStyles.getBody(context).copyWith(
                  color: isSelected ? Colors.white : const Color(0xFF1A1A2E),
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  fontSize: ResponsiveHelper.getFontSize(context, 14),
                ),
              ),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
              backgroundColor: Colors.grey[200],
              selectedColor: const Color(0xFF1A1A2E),
              checkmarkColor: Colors.white,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  ResponsiveHelper.getCardBorderRadius(context),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildComplaintCard(Complaint complaint) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getCardBorderRadius(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getCardBorderRadius(context),
        ),
        onTap: () => _showComplaintDetails(complaint),
        child: Padding(
          padding: ResponsiveHelper.getResponsivePadding(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      complaint.title,
                      style: ResponsiveTextStyles.getTitle(context).copyWith(
                        fontSize: ResponsiveHelper.getFontSize(context, 16),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(complaint.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(
                        ResponsiveHelper.getCardBorderRadius(context) / 2,
                      ),
                      border: Border.all(
                        color: _getStatusColor(complaint.status),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      complaint.status,
                      style: ResponsiveTextStyles.getCaption(context).copyWith(
                        color: _getStatusColor(complaint.status),
                        fontWeight: FontWeight.w600,
                        fontSize: ResponsiveHelper.getFontSize(context, 12),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                complaint.description,
                style: ResponsiveTextStyles.getBody(context),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.category_outlined,
                    size: ResponsiveHelper.getIconSize(context, 16),
                    color: const Color(0xFF6C757D),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    complaint.category,
                    style: ResponsiveTextStyles.getCaption(context),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.access_time,
                    size: ResponsiveHelper.getIconSize(context, 16),
                    color: const Color(0xFF6C757D),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(complaint.createdAt),
                    style: ResponsiveTextStyles.getCaption(context),
                  ),
                ],
              ),
              if (complaint.address != null &&
                  complaint.address!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: ResponsiveHelper.getIconSize(context, 16),
                      color: const Color(0xFF6C757D),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        complaint.address!,
                        style: ResponsiveTextStyles.getCaption(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: ResponsiveHelper.getResponsivePadding(context),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: ResponsiveHelper.getIconSize(context, 80),
              color: const Color(0xFF6C757D),
            ),
            const SizedBox(height: 24),
            Text(
              _selectedFilter == 'All'
                  ? 'No complaints found'
                  : 'No $_selectedFilter complaints',
              style: ResponsiveTextStyles.getTitle(
                context,
              ).copyWith(color: const Color(0xFF6C757D)),
            ),
            const SizedBox(height: 8),
            Text(
              _selectedFilter == 'All'
                  ? 'You haven\'t submitted any complaints yet.'
                  : 'No complaints with $_selectedFilter status.',
              style: ResponsiveTextStyles.getBody(
                context,
              ).copyWith(color: const Color(0xFF6C757D)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showComplaintDetails(Complaint complaint) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildComplaintDetailsModal(complaint),
    );
  }

  Widget _buildComplaintDetailsModal(Complaint complaint) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: ResponsiveHelper.getResponsivePadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          complaint.title,
                          style: ResponsiveTextStyles.getTitle(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(
                            complaint.status,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(
                            ResponsiveHelper.getCardBorderRadius(context) / 2,
                          ),
                          border: Border.all(
                            color: _getStatusColor(complaint.status),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          complaint.status,
                          style: ResponsiveTextStyles.getCaption(context)
                              .copyWith(
                                color: _getStatusColor(complaint.status),
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildDetailRow(
                    'Category',
                    complaint.category,
                    Icons.category_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    'Date Submitted',
                    _formatDate(complaint.createdAt),
                    Icons.access_time,
                  ),
                  if (complaint.address != null &&
                      complaint.address!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    _buildDetailRow(
                      'Location',
                      complaint.address!,
                      Icons.location_on_outlined,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    'Description',
                    style: ResponsiveTextStyles.getTitle(context).copyWith(
                      fontSize: ResponsiveHelper.getFontSize(context, 16),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    complaint.description,
                    style: ResponsiveTextStyles.getBody(context),
                  ),
                  if (complaint.imagePath != null) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Photo Evidence',
                      style: ResponsiveTextStyles.getTitle(context).copyWith(
                        fontSize: ResponsiveHelper.getFontSize(context, 16),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getCardBorderRadius(context),
                        ),
                        border: Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(
                          ResponsiveHelper.getCardBorderRadius(context),
                        ),
                        child: Image.file(
                          File(complaint.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFF8F9FA),
                              child: const Center(
                                child: Icon(
                                  Icons.image_not_supported,
                                  size: 48,
                                  color: Color(0xFF6C757D),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Container(
            padding: ResponsiveHelper.getResponsivePadding(context),
            child: SizedBox(
              width: double.infinity,
              height: ResponsiveHelper.getButtonHeight(context),
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A2E),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      ResponsiveHelper.getCardBorderRadius(context),
                    ),
                  ),
                ),
                child: Text(
                  'Close',
                  style: ResponsiveTextStyles.getButton(
                    context,
                  ).copyWith(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          size: ResponsiveHelper.getIconSize(context, 16),
          color: const Color(0xFF6C757D),
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: ResponsiveTextStyles.getCaption(
            context,
          ).copyWith(fontWeight: FontWeight.w600),
        ),
        Expanded(
          child: Text(value, style: ResponsiveTextStyles.getCaption(context)),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        return '${difference.inMinutes}m ago';
      }
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
