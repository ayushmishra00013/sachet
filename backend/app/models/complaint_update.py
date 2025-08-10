"""
ComplaintUpdate model for the Sachet application.
"""

from app import db
from datetime import datetime

class ComplaintUpdate(db.Model):
    """ComplaintUpdate model representing status change history for complaints."""
    
    __tablename__ = 'complaint_updates'
    
    id = db.Column(db.Integer, primary_key=True)
    complaint_id = db.Column(db.Integer, db.ForeignKey('complaints.id'), nullable=False)
    admin_id = db.Column(db.Integer, db.ForeignKey('admins.id'))
    old_status = db.Column(db.String(50))
    new_status = db.Column(db.String(50))
    update_message = db.Column(db.Text)
    created_at = db.Column(db.TIMESTAMP, default=datetime.utcnow)
    
    def __init__(self, complaint_id, admin_id, old_status, new_status, update_message=None):
        self.complaint_id = complaint_id
        self.admin_id = admin_id
        self.old_status = old_status
        self.new_status = new_status
        self.update_message = update_message
    
    def to_dict(self):
        """Convert complaint update object to dictionary."""
        return {
            'id': self.id,
            'complaint_id': self.complaint_id,
            'admin_id': self.admin_id,
            'admin_name': self.admin.name if self.admin else None,
            'old_status': self.old_status,
            'new_status': self.new_status,
            'update_message': self.update_message,
            'created_at': self.created_at.isoformat() if self.created_at else None
        }
