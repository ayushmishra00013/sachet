"""
Helper utilities for the Sachet application.
"""

import os
import uuid
from datetime import datetime
from PIL import Image

def save_image(file, folder):
    """Save uploaded image and create a thumbnail.
    
    Args:
        file: File object from request
        folder: Destination folder
        
    Returns:
        str: Path of saved image
    """
    # Generate unique filename
    ext = file.filename.rsplit('.', 1)[1].lower()
    filename = f"{str(uuid.uuid4())}_{int(datetime.now().timestamp())}.{ext}"
    
    # Ensure folder exists
    os.makedirs(folder, exist_ok=True)
    
    file_path = os.path.join(folder, filename)
    
    # Save file
    file.save(file_path)
    
    # Compress image
    compress_image(file_path)
    
    return filename

def compress_image(file_path, max_size=(1200, 1200), quality=85):
    """Compress image to reduce file size.
    
    Args:
        file_path: Path to the image file
        max_size: Maximum dimensions (width, height)
        quality: JPEG compression quality (1-100)
    """
    try:
        img = Image.open(file_path)
        
        # Convert to RGB if needed (for PNG with transparency)
        if img.mode in ('RGBA', 'LA'):
            background = Image.new('RGB', img.size, (255, 255, 255))
            background.paste(img, mask=img.split()[3])  # 3 is the alpha channel
            img = background
        
        # Resize if larger than max_size
        if img.width > max_size[0] or img.height > max_size[1]:
            img.thumbnail(max_size, Image.LANCZOS)
        
        # Save with compression
        img.save(file_path, 'JPEG', quality=quality, optimize=True)
        
    except Exception as e:
        print(f"Error compressing image: {e}")

def generate_pagination(page, limit, total_items):
    """Generate pagination information.
    
    Args:
        page: Current page number
        limit: Items per page
        total_items: Total number of items
        
    Returns:
        dict: Pagination information
    """
    # Ensure page and limit are integers
    page = int(page)
    limit = int(limit)
    
    # Calculate total pages
    total_pages = (total_items + limit - 1) // limit if limit > 0 else 1
    
    # Ensure page is within valid range
    page = max(1, min(page, total_pages))
    
    # Calculate start and end item indices
    start_item = (page - 1) * limit + 1 if total_items > 0 else 0
    end_item = min(page * limit, total_items)
    
    return {
        'page': page,
        'limit': limit,
        'total_items': total_items,
        'total_pages': total_pages,
        'start_item': start_item,
        'end_item': end_item,
        'has_previous': page > 1,
        'has_next': page < total_pages
    }

def format_date_range(start_date_str, end_date_str):
    """Convert date strings to datetime objects for database queries.
    
    Args:
        start_date_str: Start date string (YYYY-MM-DD)
        end_date_str: End date string (YYYY-MM-DD)
        
    Returns:
        tuple: (start_date, end_date) as datetime objects
    """
    try:
        start_date = datetime.strptime(start_date_str, '%Y-%m-%d') if start_date_str else None
        
        # Set end_date to end of day
        end_date = None
        if end_date_str:
            end_date = datetime.strptime(end_date_str, '%Y-%m-%d')
            end_date = end_date.replace(hour=23, minute=59, second=59)
        
        return start_date, end_date
    
    except ValueError:
        return None, None

def get_monthly_stats(complaints, num_months=12):
    """Get monthly complaint statistics.
    
    Args:
        complaints: List of complaints
        num_months: Number of months to include
        
    Returns:
        list: Monthly statistics
    """
    # Get the current date
    current_date = datetime.utcnow()
    
    # Initialize results
    monthly_stats = []
    
    # Generate statistics for each month
    for i in range(num_months):
        # Calculate month and year (going backwards from current month)
        month = current_date.month - i
        year = current_date.year
        
        # Adjust year if month is negative
        while month <= 0:
            month += 12
            year -= 1
        
        # Count complaints for this month
        month_count = sum(1 for c in complaints if c.created_at.month == month and c.created_at.year == year)
        
        # Add to results
        monthly_stats.insert(0, {
            'month': month,
            'year': year,
            'month_name': datetime(year, month, 1).strftime('%b'),
            'count': month_count
        })
    
    return monthly_stats
