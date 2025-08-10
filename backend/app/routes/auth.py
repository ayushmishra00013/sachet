"""
Authentication routes for the Sachet application.
"""

from flask import Blueprint, request, jsonify
from app import db
from app.models.user import User
from app.utils.validators import validate_user_registration, validate_login
from app.utils.auth import generate_token

auth_bp = Blueprint('auth', __name__, url_prefix='/api/auth')

@auth_bp.route('/register', methods=['POST'])
def register():
    """Register a new user."""
    data = request.get_json()
    
    # Validate input data
    is_valid, errors = validate_user_registration(data)
    if not is_valid:
        return jsonify(errors), 400
    
    # Check if user already exists
    existing_user = User.query.filter_by(user_id=data['user_id']).first()
    if existing_user:
        return jsonify({'error': 'User ID already exists'}), 409
    
    # Create new user
    try:
        new_user = User(
            user_id=data['user_id'],
            password=data['password'],
            name=data['name'],
            email=data.get('email'),
            phone=data.get('phone')
        )
        
        db.session.add(new_user)
        db.session.commit()
        
        # Generate token
        token = generate_token(new_user.id)
        
        return jsonify({
            'message': 'User registered successfully',
            'token': token,
            'user': new_user.to_dict(),
            'expires_in': 3600  # 1 hour in seconds
        }), 201
        
    except Exception as e:
        db.session.rollback()
        return jsonify({'error': f'Registration failed: {str(e)}'}), 500

@auth_bp.route('/login', methods=['POST'])
def login():
    """Log in an existing user."""
    data = request.get_json()
    
    # Validate input data
    is_valid, errors = validate_login(data)
    if not is_valid:
        return jsonify(errors), 400
    
    # Find user by user_id
    user = User.query.filter_by(user_id=data['user_id']).first()
    if not user or not user.check_password(data['password']):
        return jsonify({'error': 'Invalid credentials'}), 401
    
    # Check if user is active
    if not user.is_active:
        return jsonify({'error': 'Account is inactive'}), 403
    
    # Generate token
    token = generate_token(user.id)
    
    return jsonify({
        'message': 'Login successful',
        'token': token,
        'user': user.to_dict(),
        'expires_in': 3600  # 1 hour in seconds
    }), 200
