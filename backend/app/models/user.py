"""
User model for the Sachet application.
"""

from app import db
from werkzeug.security import generate_password_hash, check_password_hash
import uuid
from datetime import datetime

class User(db.Model):
    """User model representing citizens who can submit complaints."""
    
    __tablename__ = 'users'
    
    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.String(50), unique=True, nullable=False)
    password_hash = db.Column(db.String(255), nullable=False)
    name = db.Column(db.String(100), nullable=False)
    email = db.Column(db.String(100))
    phone = db.Column(db.String(15))
    created_at = db.Column(db.TIMESTAMP, default=datetime.utcnow)
    is_active = db.Column(db.Boolean, default=True)
    
    # Relationships
    complaints = db.relationship('Complaint', backref='user', lazy=True)
    
    def __init__(self, user_id, password, name, email=None, phone=None):
        self.user_id = user_id
        self.password_hash = generate_password_hash(password)
        self.name = name
        self.email = email
        self.phone = phone
    
    def check_password(self, password):
        """Verify password against stored hash."""
        return check_password_hash(self.password_hash, password)
    
    def to_dict(self):
        """Convert user object to dictionary."""
        return {
            'id': self.id,
            'user_id': self.user_id,
            'name': self.name,
            'email': self.email,
            'phone': self.phone,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'is_active': self.is_active
        }
    
    @staticmethod
    def generate_user_id():
        """Generate a unique user ID."""
        return 'USER-' + str(uuid.uuid4())[:8]
