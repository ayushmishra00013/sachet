-- Database setup script
CREATE DATABASE IF NOT EXISTS sachet_db;
USE sachet_db;

-- Import tables
SOURCE ../tables.sql;

-- Import sample data
SOURCE ../sample_data.sql;
