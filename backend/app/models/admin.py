"""
Admin model for the Sachet application.
"""

from app import db
from werkzeug.security import generate_password_hash, check_password_hash
from datetime import datetime

class Admin(db.Model):
    """Admin model representing administrative users of the system."""
    
    __tablename__ = 'admins'
    
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(50), unique=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(100), nullable=False)
    role = db.Column(db.Enum('super_admin', 'admin', 'operator'), default='operator')
    department = db.Column(db.String(50))
    is_active = db.Column(db.Boolean, default=True)
    created_at = db.Column(db.TIMESTAMP, default=datetime.utcnow)
    last_login = db.Column(db.TIMESTAMP, nullable=True)
    
    # Relationships
    assigned_complaints = db.relationship('Complaint', backref='assigned_admin', lazy=True, 
                                         foreign_keys='Complaint.assigned_to')
    complaint_updates = db.relationship('ComplaintUpdate', backref='admin', lazy=True)
    
    def __init__(self, username, password, name, email, role='operator', department=None):
        self.username = username
        self.password_hash = generate_password_hash(password)
        self.name = name
        self.email = email
        self.role = role
        self.department = department
    
    def check_password(self, password):
        """Verify password against stored hash."""
        return check_password_hash(self.password_hash, password)
    
    def update_last_login(self):
        """Update last login timestamp."""
        self.last_login = datetime.utcnow()
        db.session.commit()
    
    def to_dict(self):
        """Convert admin object to dictionary."""
        return {
            'id': self.id,
            'username': self.username,
            'name': self.name,
            'email': self.email,
            'role': self.role,
            'department': self.department,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'last_login': self.last_login.isoformat() if self.last_login else None,
            'is_active': self.is_active
        }
    
    def has_permission(self, required_role):
        """Check if admin has sufficient permissions based on role hierarchy."""
        role_hierarchy = {
            'super_admin': 3,
            'admin': 2,
            'operator': 1
        }
        return role_hierarchy.get(self.role, 0) >= role_hierarchy.get(required_role, 0)
