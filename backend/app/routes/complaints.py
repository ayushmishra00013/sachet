"""
Complaint routes for the Sachet application.
"""

from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from app import db
from app.models.complaint import Complaint
from app.models.user import User
from app.utils.validators import validate_complaint
from app.utils.helpers import generate_pagination
import datetime

complaints_bp = Blueprint('complaints', __name__, url_prefix='/api/complaints')

@complaints_bp.route('', methods=['POST'])
@jwt_required()
def create_complaint():
    """Create a new complaint."""
    data = request.get_json()
    identity = get_jwt_identity()
    
    # Check if the JWT token is for a user (not an admin)
    if identity.get('type') != 'user':
        return jsonify({'error': 'User authentication required'}), 403
    
    # Validate input data
    is_valid, errors = validate_complaint(data)
    if not is_valid:
        return jsonify(errors), 400
    
    # Get user_id from token
    user_id = identity.get('user_id')
    
    try:
        # Create new complaint
        new_complaint = Complaint(
            user_id=user_id,
            title=data['title'],
            description=data['description'],
            category=data['category'],
            latitude=data.get('latitude'),
            longitude=data.get('longitude'),
            address=data.get('address'),
            image_path=data.get('image_path'),
            priority=data.get('priority', 'medium')
        )
        
        db.session.add(new_complaint)
        db.session.commit()
        
        return jsonify({
            'message': 'Complaint submitted successfully',
            'complaint': new_complaint.to_dict()
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': f'Complaint submission failed: {str(e)}'}), 500

@complaints_bp.route('/my', methods=['GET'])
@jwt_required()
def get_my_complaints():
    """Get all complaints submitted by the current user."""
    identity = get_jwt_identity()
    
    # Check if the JWT token is for a user (not an admin)
    if identity.get('type') != 'user':
        return jsonify({'error': 'User authentication required'}), 403
    
    # Get user_id from token
    user_id = identity.get('user_id')
    
    # Get pagination parameters
    page = int(request.args.get('page', 1))
    limit = int(request.args.get('limit', 10))
    status = request.args.get('status')
    category = request.args.get('category')
    
    # Build query
    query = Complaint.query.filter_by(user_id=user_id)
    
    # Apply filters if provided
    if status:
        query = query.filter_by(status=status)
    if category:
        query = query.filter_by(category=category)
    
    # Order by created_at (newest first)
    query = query.order_by(Complaint.created_at.desc())
    
    # Get total count for pagination
    total_items = query.count()
    
    # Paginate
    complaints = query.offset((page - 1) * limit).limit(limit).all()
    
    # Generate response
    pagination = generate_pagination(page, limit, total_items)
    
    return jsonify({
        'complaints': [complaint.to_dict() for complaint in complaints],
        'pagination': pagination
    }), 200

@complaints_bp.route('/<complaint_id>', methods=['GET'])
def get_complaint_details(complaint_id):
    """Get details of a specific complaint."""
    # Find complaint by complaint_id (not the database ID)
    complaint = Complaint.query.filter_by(complaint_id=complaint_id).first()
    
    if not complaint:
        return jsonify({'error': 'Complaint not found'}), 404
    
    # Get the user who submitted the complaint
    user = User.query.get(complaint.user_id)
    
    # Get updates history
    updates = [update.to_dict() for update in complaint.updates]
    
    # Build response
    response = complaint.to_dict()
    response['user_name'] = user.name if user else 'Unknown'
    response['updates'] = updates
    
    return jsonify(response), 200
