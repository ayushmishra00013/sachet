"""
Authentication utilities for the Sachet application.
"""

import os
from flask import current_app, jsonify
from flask_jwt_extended import create_access_token, get_jwt_identity, verify_jwt_in_request
from functools import wraps
from datetime import datetime, timedelta

def generate_token(user_id, expires_delta=None):
    """Generate JWT token for a user.
    
    Args:
        user_id: User identifier
        expires_delta: Optional expiration time override
    
    Returns:
        str: JWT token
    """
    if expires_delta is None:
        expires_delta = timedelta(hours=1)
        
    identity = {'user_id': user_id, 'type': 'user'}
    access_token = create_access_token(
        identity=identity,
        expires_delta=expires_delta
    )
    return access_token

def generate_admin_token(admin_id, role, expires_delta=None):
    """Generate JWT token for an admin.
    
    Args:
        admin_id: Admin identifier
        role: Admin role (super_admin, admin, operator)
        expires_delta: Optional expiration time override
    
    Returns:
        str: JWT token
    """
    if expires_delta is None:
        expires_delta = timedelta(hours=8)
        
    identity = {'admin_id': admin_id, 'role': role, 'type': 'admin'}
    access_token = create_access_token(
        identity=identity,
        expires_delta=expires_delta
    )
    return access_token

def admin_required(fn):
    """Decorator to require admin authentication for a route."""
    @wraps(fn)
    def wrapper(*args, **kwargs):
        verify_jwt_in_request()
        identity = get_jwt_identity()
        
        if not identity or identity.get('type') != 'admin':
            return jsonify(error="Admin access required"), 403
        
        return fn(*args, **kwargs)
    return wrapper

def role_required(required_role):
    """Decorator to require specific admin role for a route.
    
    Args:
        required_role: Minimum required role (super_admin, admin, operator)
    """
    def decorator(fn):
        @wraps(fn)
        def wrapper(*args, **kwargs):
            verify_jwt_in_request()
            identity = get_jwt_identity()
            
            if not identity or identity.get('type') != 'admin':
                return jsonify(error="Admin access required"), 403
            
            # Role hierarchy
            role_hierarchy = {
                'super_admin': 3,
                'admin': 2,
                'operator': 1
            }
            
            user_role = identity.get('role', 'operator')
            if role_hierarchy.get(user_role, 0) < role_hierarchy.get(required_role, 0):
                return jsonify(error="Insufficient privileges"), 403
            
            return fn(*args, **kwargs)
        return wrapper
    return decorator
