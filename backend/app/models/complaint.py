"""
Complaint model for the Sachet application.
"""

from app import db
from datetime import datetime
import uuid

class Complaint(db.Model):
    """Complaint model representing citizen complaints."""
    
    __tablename__ = 'complaints'
    
    id = db.Column(db.Integer, primary_key=True)
    complaint_id = db.Column(db.String(50), unique=True, nullable=False)
    user_id = db.Column(db.Integer, db.ForeignKey('users.id'), nullable=False)
    title = db.Column(db.String(200), nullable=False)
    description = db.Column(db.Text, nullable=False)
    category = db.Column(db.Enum('garbage', 'street_light', 'road', 'water', 'electricity', 'other'), nullable=False)
    status = db.Column(db.Enum('pending', 'in_progress', 'resolved', 'rejected'), default='pending')
    priority = db.Column(db.Enum('low', 'medium', 'high'), default='medium')
    latitude = db.Column(db.DECIMAL(10, 8))
    longitude = db.Column(db.DECIMAL(11, 8))
    address = db.Column(db.Text)
    image_path = db.Column(db.String(255))
    admin_notes = db.Column(db.Text)
    assigned_to = db.Column(db.Integer, db.ForeignKey('admins.id'))
    created_at = db.Column(db.TIMESTAMP, default=datetime.utcnow)
    updated_at = db.Column(db.TIMESTAMP, default=datetime.utcnow, onupdate=datetime.utcnow)
    resolved_at = db.Column(db.TIMESTAMP, nullable=True)
    
    # Relationships
    updates = db.relationship('ComplaintUpdate', backref='complaint', lazy=True, cascade='all, delete-orphan')
    
    def __init__(self, user_id, title, description, category, latitude=None, 
                 longitude=None, address=None, image_path=None, priority='medium'):
        self.complaint_id = self.generate_complaint_id()
        self.user_id = user_id
        self.title = title
        self.description = description
        self.category = category
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.image_path = image_path
        self.priority = priority
    
    def to_dict(self):
        """Convert complaint object to dictionary."""
        return {
            'id': self.id,
            'complaint_id': self.complaint_id,
            'user_id': self.user_id,
            'title': self.title,
            'description': self.description,
            'category': self.category,
            'status': self.status,
            'priority': self.priority,
            'latitude': float(self.latitude) if self.latitude else None,
            'longitude': float(self.longitude) if self.longitude else None,
            'address': self.address,
            'image_path': self.image_path,
            'admin_notes': self.admin_notes,
            'assigned_to': self.assigned_to,
            'created_at': self.created_at.isoformat() if self.created_at else None,
            'updated_at': self.updated_at.isoformat() if self.updated_at else None,
            'resolved_at': self.resolved_at.isoformat() if self.resolved_at else None
        }
    
    @staticmethod
    def generate_complaint_id():
        """Generate a unique complaint ID."""
        year = datetime.now().year
        return f'COMP-{year}-{str(uuid.uuid4())[:8]}'
    
    def update_status(self, new_status, admin_id, update_message=None):
        """Update complaint status and create history record."""
        old_status = self.status
        self.status = new_status
        
        # Set resolved_at if status changed to resolved
        if new_status == 'resolved' and old_status != 'resolved':
            self.resolved_at = datetime.utcnow()
        
        # Create update record
        from app.models.complaint_update import ComplaintUpdate
        update = ComplaintUpdate(
            complaint_id=self.id,
            admin_id=admin_id,
            old_status=old_status,
            new_status=new_status,
            update_message=update_message
        )
        db.session.add(update)
        return update
