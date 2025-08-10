"""
Models import file to prevent circular imports.
"""

# Import models here to ensure they are registered with SQLAlchemy
from app.models.user import User
from app.models.admin import Admin
from app.models.complaint_update import ComplaintUpdate
from app.models.complaint import Complaint
