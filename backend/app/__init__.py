"""
Application initialization module for the Sachet Flask application.
"""

from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from flask_jwt_extended import JWTManager
from flask_cors import CORS
from flask_migrate import Migrate

from config import get_config
import os

# Initialize extensions
db = SQLAlchemy()
jwt = JWTManager()
migrate = Migrate()

def create_app():
    """Factory pattern to create the Flask application."""
    # Create Flask app instance
    app = Flask(__name__)
    
    # Load configuration
    app.config.from_object(get_config())
    
    # Ensure upload folder exists
    os.makedirs(app.config['UPLOAD_FOLDER'], exist_ok=True)
    
    # Initialize extensions with app
    db.init_app(app)
    jwt.init_app(app)
    migrate.init_app(app, db)
    
    # Configure CORS
    CORS(app, origins=app.config['CORS_ORIGINS'], supports_credentials=True)
    
    # Import models to ensure they are registered with SQLAlchemy
    from app.models import User, Admin, Complaint, ComplaintUpdate
    
    # Register blueprints
    from app.routes.auth import auth_bp
    from app.routes.complaints import complaints_bp
    from app.routes.admin import admin_bp
    from app.routes.uploads import uploads_bp
    
    app.register_blueprint(auth_bp)
    app.register_blueprint(complaints_bp)
    app.register_blueprint(admin_bp)
    app.register_blueprint(uploads_bp)
    
    # Create custom error handlers
    register_error_handlers(app)
    
    return app

def register_error_handlers(app):
    """Register custom error handlers for the application."""
    
    @app.errorhandler(404)
    def not_found(error):
        return {'error': 'Not Found'}, 404
    
    @app.errorhandler(400)
    def bad_request(error):
        return {'error': 'Bad Request'}, 400
    
    @app.errorhandler(500)
    def server_error(error):
        return {'error': 'Internal Server Error'}, 500
