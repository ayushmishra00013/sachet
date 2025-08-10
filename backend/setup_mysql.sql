-- Create the sachet_db database
CREATE DATABASE IF NOT EXISTS sachet_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

-- Create a new user for the application
CREATE USER IF NOT EXISTS 'sachetapp'@'localhost' IDENTIFIED BY 'sachetapp123';

-- Grant privileges to the user for the sachet_db database
GRANT ALL PRIVILEGES ON sachet_db.* TO 'sachetapp'@'localhost';

-- Apply the changes
FLUSH PRIVILEGES;

-- Use the database for subsequent operations
USE sachet_db;
