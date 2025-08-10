"""
Upload routes for the Sachet application.
"""

import os
from flask import Blueprint, request, jsonify, current_app, send_from_directory
from flask_jwt_extended import jwt_required
from werkzeug.utils import secure_filename
from app.utils.helpers import save_image

uploads_bp = Blueprint('uploads', __name__, url_prefix='/api/upload')

@uploads_bp.route('/image', methods=['POST'])
@jwt_required()
def upload_image():
    """Upload an image file."""
    # Check if file is in request
    if 'file' not in request.files:
        return jsonify({'error': 'No file part in the request'}), 400
    
    file = request.files['file']
    
    # Check if file is selected
    if file.filename == '':
        return jsonify({'error': 'No file selected'}), 400
    
    try:
        # Check file extension
        allowed_extensions = current_app.config['ALLOWED_EXTENSIONS']
        if not ('.' in file.filename and file.filename.rsplit('.', 1)[1].lower() in allowed_extensions):
            return jsonify({'error': f'File type not allowed. Supported formats: {", ".join(allowed_extensions)}'}), 400
        
        # Check file size
        max_size = current_app.config['MAX_CONTENT_LENGTH']
        if request.content_length > max_size:
            return jsonify({'error': f'File too large. Maximum size: {max_size / (1024 * 1024)}MB'}), 400
        
        # Save image
        upload_folder = current_app.config['UPLOAD_FOLDER']
        filename = save_image(file, upload_folder)
        
        # Generate image URL
        image_url = f"/api/uploads/{filename}"
        image_path = f"uploads/{filename}"
        
        return jsonify({
            'message': 'Image uploaded successfully',
            'image_path': image_path,
            'image_url': image_url
        }), 201
        
    except Exception as e:
        return jsonify({'error': f'Image upload failed: {str(e)}'}), 500

@uploads_bp.route('/<filename>', methods=['GET'])
def get_uploaded_file(filename):
    """Get an uploaded file by filename."""
    upload_folder = current_app.config['UPLOAD_FOLDER']
    return send_from_directory(upload_folder, filename)
