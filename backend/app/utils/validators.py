"""
Validation utilities for the Sachet application.
"""

import re
from flask import request
from werkzeug.utils import secure_filename
import os

def validate_user_registration(data):
    """Validate user registration data.
    
    Args:
        data: Dictionary containing user registration data
        
    Returns:
        tuple: (is_valid, error_message)
    """
    errors = []
    
    # Check required fields
    required_fields = ['user_id', 'password', 'name']
    for field in required_fields:
        if field not in data or not data[field]:
            errors.append(f"Field '{field}' is required")
    
    if errors:
        return False, {'errors': errors}
    
    # Validate user_id format (alphanumeric and underscore)
    if not re.match(r'^[a-zA-Z0-9_]{4,50}$', data['user_id']):
        errors.append("User ID must be 4-50 alphanumeric characters or underscores")
    
    # Validate password strength
    if len(data['password']) < 6:
        errors.append("Password must be at least 6 characters")
    
    # Validate name
    if len(data['name']) < 2 or len(data['name']) > 100:
        errors.append("Name must be between 2 and 100 characters")
    
    # Validate email if provided
    if 'email' in data and data['email']:
        if not re.match(r'^[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+$', data['email']):
            errors.append("Invalid email format")
    
    # Validate phone if provided
    if 'phone' in data and data['phone']:
        if not re.match(r'^\d{10,15}$', data['phone']):
            errors.append("Phone number must be 10-15 digits")
    
    if errors:
        return False, {'errors': errors}
    
    return True, None

def validate_login(data):
    """Validate login data.
    
    Args:
        data: Dictionary containing login data
        
    Returns:
        tuple: (is_valid, error_message)
    """
    errors = []
    
    # Check required fields
    required_fields = ['user_id', 'password']
    for field in required_fields:
        if field not in data or not data[field]:
            errors.append(f"Field '{field}' is required")
    
    if errors:
        return False, {'errors': errors}
    
    return True, None

def validate_admin_login(data):
    """Validate admin login data.
    
    Args:
        data: Dictionary containing admin login data
        
    Returns:
        tuple: (is_valid, error_message)
    """
    errors = []
    
    # Check required fields
    required_fields = ['username', 'password']
    for field in required_fields:
        if field not in data or not data[field]:
            errors.append(f"Field '{field}' is required")
    
    if errors:
        return False, {'errors': errors}
    
    return True, None

def validate_complaint(data):
    """Validate complaint data.
    
    Args:
        data: Dictionary containing complaint data
        
    Returns:
        tuple: (is_valid, error_message)
    """
    errors = []
    
    # Check required fields
    required_fields = ['title', 'description', 'category']
    for field in required_fields:
        if field not in data or not data[field]:
            errors.append(f"Field '{field}' is required")
    
    if errors:
        return False, {'errors': errors}
    
    # Validate title
    if len(data['title']) < 5 or len(data['title']) > 200:
        errors.append("Title must be between 5 and 200 characters")
    
    # Validate description
    if len(data['description']) < 10:
        errors.append("Description must be at least 10 characters")
    
    # Validate category
    valid_categories = ['garbage', 'street_light', 'road', 'water', 'electricity', 'other']
    if data['category'] not in valid_categories:
        errors.append(f"Category must be one of: {', '.join(valid_categories)}")
    
    # Validate latitude and longitude if provided
    if 'latitude' in data and data['latitude'] is not None:
        try:
            lat = float(data['latitude'])
            if lat < -90 or lat > 90:
                errors.append("Latitude must be between -90 and 90")
        except (ValueError, TypeError):
            errors.append("Latitude must be a valid number")
    
    if 'longitude' in data and data['longitude'] is not None:
        try:
            lng = float(data['longitude'])
            if lng < -180 or lng > 180:
                errors.append("Longitude must be between -180 and 180")
        except (ValueError, TypeError):
            errors.append("Longitude must be a valid number")
    
    # Validate priority if provided
    if 'priority' in data and data['priority']:
        valid_priorities = ['low', 'medium', 'high']
        if data['priority'] not in valid_priorities:
            errors.append(f"Priority must be one of: {', '.join(valid_priorities)}")
    
    if errors:
        return False, {'errors': errors}
    
    return True, None

def validate_complaint_status_update(data):
    """Validate complaint status update data.
    
    Args:
        data: Dictionary containing status update data
        
    Returns:
        tuple: (is_valid, error_message)
    """
    errors = []
    
    # Check required fields
    if 'status' not in data or not data['status']:
        errors.append("Field 'status' is required")
    
    if errors:
        return False, {'errors': errors}
    
    # Validate status
    valid_statuses = ['pending', 'in_progress', 'resolved', 'rejected']
    if data['status'] not in valid_statuses:
        errors.append(f"Status must be one of: {', '.join(valid_statuses)}")
    
    if errors:
        return False, {'errors': errors}
    
    return True, None

def allowed_file(filename):
    """Check if file extension is allowed.
    
    Args:
        filename: Name of the file
        
    Returns:
        bool: True if file extension is allowed, False otherwise
    """
    from flask import current_app
    allowed_extensions = current_app.config['ALLOWED_EXTENSIONS']
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in allowed_extensions

def validate_image_file(file):
    """Validate uploaded image file.
    
    Args:
        file: File object from request
        
    Returns:
        tuple: (is_valid, error_message, secure_filename)
    """
    if not file:
        return False, "No file provided", None
    
    if not allowed_file(file.filename):
        return False, "File type not allowed. Supported formats: jpg, jpeg, png", None
    
    # Secure the filename
    filename = secure_filename(file.filename)
    
    return True, None, filename
