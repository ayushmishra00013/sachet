"""
Sachet Application Entry Point

This is the main entry point for the Sachet complaint management system.
"""

import os
from dotenv import load_dotenv
from pathlib import Path

# Load environment variables from .env file
env_path = Path('.') / '.env'
load_dotenv(dotenv_path=env_path)

# Debug: Print environment variables
print(f"DATABASE_URL from env: {os.environ.get('DATABASE_URL')}")
print(f"Current directory: {os.getcwd()}")

from app import create_app
from app import db

app = create_app()

# Print the app config for debugging
print(f"Database URI from config: {app.config['SQLALCHEMY_DATABASE_URI']}")

# Create tables if they don't exist
with app.app_context():
    db.create_all()

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
