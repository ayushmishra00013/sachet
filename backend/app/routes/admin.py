"""
Admin routes for the Sachet application.
"""

from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from app import db
from app.models.admin import Admin
from app.models.complaint import Complaint
from app.models.user import User
from app.utils.auth import generate_admin_token, admin_required, role_required
from app.utils.validators import validate_admin_login, validate_complaint_status_update
from app.utils.helpers import generate_pagination, format_date_range, get_monthly_stats
from sqlalchemy import and_, or_, func
from datetime import datetime, timedelta

admin_bp = Blueprint('admin', __name__, url_prefix='/api/admin')

@admin_bp.route('/login', methods=['POST'])
def login():
    """Admin login endpoint."""
    data = request.get_json()
    
    # Validate input data
    is_valid, errors = validate_admin_login(data)
    if not is_valid:
        return jsonify(errors), 400
    
    # Find admin by username
    admin = Admin.query.filter_by(username=data['username']).first()
    if not admin or not admin.check_password(data['password']):
        return jsonify({'error': 'Invalid credentials'}), 401
    
    # Check if admin is active
    if not admin.is_active:
        return jsonify({'error': 'Account is inactive'}), 403
    
    # Update last login timestamp
    admin.update_last_login()
    
    # Generate token
    token = generate_admin_token(admin.id, admin.role)
    
    return jsonify({
        'message': 'Login successful',
        'token': token,
        'admin': admin.to_dict(),
        'expires_in': 28800  # 8 hours in seconds
    }), 200

@admin_bp.route('/complaints', methods=['GET'])
@admin_required
def get_all_complaints():
    """Get all complaints with filtering and pagination."""
    # Get query parameters
    page = int(request.args.get('page', 1))
    limit = int(request.args.get('limit', 10))
    status = request.args.get('status')
    category = request.args.get('category')
    search = request.args.get('search')
    start_date = request.args.get('start_date')
    end_date = request.args.get('end_date')
    
    # Build base query
    query = Complaint.query
    
    # Apply filters if provided
    if status:
        query = query.filter_by(status=status)
    if category:
        query = query.filter_by(category=category)
    
    # Apply date range filter
    if start_date or end_date:
        start_dt, end_dt = format_date_range(start_date, end_date)
        if start_dt:
            query = query.filter(Complaint.created_at >= start_dt)
        if end_dt:
            query = query.filter(Complaint.created_at <= end_dt)
    
    # Apply search filter
    if search:
        search_term = f"%{search}%"
        query = query.filter(
            or_(
                Complaint.complaint_id.like(search_term),
                Complaint.title.like(search_term),
                Complaint.description.like(search_term),
                Complaint.address.like(search_term)
            )
        )
    
    # Order by created_at (newest first)
    query = query.order_by(Complaint.created_at.desc())
    
    # Get total count for pagination
    total_items = query.count()
    
    # Paginate
    complaints = query.offset((page - 1) * limit).limit(limit).all()
    
    # Fetch user information for each complaint
    result_complaints = []
    for complaint in complaints:
        complaint_dict = complaint.to_dict()
        
        # Add user name
        user = User.query.get(complaint.user_id)
        complaint_dict['user_name'] = user.name if user else 'Unknown'
        
        # Add assigned admin name if assigned
        if complaint.assigned_to:
            assigned_admin = Admin.query.get(complaint.assigned_to)
            complaint_dict['assigned_to_name'] = assigned_admin.name if assigned_admin else 'Unknown'
        
        result_complaints.append(complaint_dict)
    
    # Generate response
    pagination = generate_pagination(page, limit, total_items)
    
    return jsonify({
        'complaints': result_complaints,
        'pagination': pagination
    }), 200

@admin_bp.route('/complaints/<complaint_id>/status', methods=['PUT'])
@admin_required
def update_complaint_status(complaint_id):
    """Update the status of a complaint."""
    data = request.get_json()
    identity = get_jwt_identity()
    
    # Validate input data
    is_valid, errors = validate_complaint_status_update(data)
    if not is_valid:
        return jsonify(errors), 400
    
    # Find complaint by complaint_id (not the database ID)
    complaint = Complaint.query.filter_by(complaint_id=complaint_id).first()
    if not complaint:
        return jsonify({'error': 'Complaint not found'}), 404
    
    # Get admin_id from token
    admin_id = identity.get('admin_id')
    
    try:
        # Update status
        complaint.status = data['status']
        
        # Update admin notes if provided
        if 'admin_notes' in data and data['admin_notes']:
            complaint.admin_notes = data['admin_notes']
        
        # Update assigned_to if provided
        if 'assigned_to' in data:
            # Check if admin exists if assigned_to is provided
            if data['assigned_to']:
                assigned_admin = Admin.query.get(data['assigned_to'])
                if not assigned_admin:
                    return jsonify({'error': 'Assigned admin not found'}), 404
            
            complaint.assigned_to = data['assigned_to']
        
        # Set resolved_at timestamp if status is 'resolved'
        if data['status'] == 'resolved' and complaint.status != 'resolved':
            complaint.resolved_at = datetime.utcnow()
        
        # Create update history record
        from app.models.complaint_update import ComplaintUpdate
        update_message = data.get('update_message', f"Status updated to {data['status']}")
        update = ComplaintUpdate(
            complaint_id=complaint.id,
            admin_id=admin_id,
            old_status=complaint.status,
            new_status=data['status'],
            update_message=update_message
        )
        db.session.add(update)
        
        # Commit changes
        db.session.commit()
        
        # Return updated complaint
        return jsonify({
            'message': 'Complaint status updated successfully',
            'complaint': complaint.to_dict()
        }), 200
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': f'Status update failed: {str(e)}'}), 500

@admin_bp.route('/dashboard/stats', methods=['GET'])
@admin_required
def get_dashboard_stats():
    """Get statistics for the admin dashboard."""
    try:
        # Get all complaints
        all_complaints = Complaint.query.all()
        
        # Total complaints count
        total_complaints = len(all_complaints)
        
        # Count by status
        pending_count = sum(1 for c in all_complaints if c.status == 'pending')
        in_progress_count = sum(1 for c in all_complaints if c.status == 'in_progress')
        resolved_count = sum(1 for c in all_complaints if c.status == 'resolved')
        rejected_count = sum(1 for c in all_complaints if c.status == 'rejected')
        
        # Get monthly stats for the past 12 months
        monthly_complaints = get_monthly_stats(all_complaints, 12)
        
        # Count by category
        categories = ['garbage', 'street_light', 'road', 'water', 'electricity', 'other']
        category_counts = {}
        for category in categories:
            category_counts[category] = sum(1 for c in all_complaints if c.category == category)
        
        # Get recent complaints (last 10)
        recent_complaints = Complaint.query.order_by(Complaint.created_at.desc()).limit(5).all()
        recent_complaints_data = []
        for complaint in recent_complaints:
            complaint_dict = complaint.to_dict()
            user = User.query.get(complaint.user_id)
            complaint_dict['user_name'] = user.name if user else 'Unknown'
            recent_complaints_data.append(complaint_dict)
        
        # Calculate average resolution time for resolved complaints
        resolved_complaints = [c for c in all_complaints if c.status == 'resolved' and c.resolved_at]
        if resolved_complaints:
            total_resolution_time = sum(
                (c.resolved_at - c.created_at).total_seconds() / 3600 for c in resolved_complaints
            )
            avg_resolution_time = total_resolution_time / len(resolved_complaints)
        else:
            avg_resolution_time = 0
        
        return jsonify({
            'total_complaints': total_complaints,
            'pending_complaints': pending_count,
            'in_progress_complaints': in_progress_count,
            'resolved_complaints': resolved_count,
            'rejected_complaints': rejected_count,
            'monthly_complaints': monthly_complaints,
            'category_distribution': category_counts,
            'recent_complaints': recent_complaints_data,
            'avg_resolution_time_hours': round(avg_resolution_time, 2)
        }), 200
        
    except Exception as e:
        return jsonify({'error': f'Error fetching dashboard stats: {str(e)}'}), 500
