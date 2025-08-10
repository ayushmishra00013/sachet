-- Sample data for Sachet application
-- This script inserts test data for development and testing purposes

USE sachet_db;

-- Insert sample admin users
INSERT INTO admins (username, password_hash, name, email, role, department, is_active)
VALUES
-- Super admin (password: admin123)
('superadmin', '$2b$12$8NJQk5S2a12uVGKpbkPZpe6oAPK97pRmTTGcZoLEIHKfU59w9xI4W', 'Super Admin', 'superadmin@sachet.gov', 'super_admin', 'Administration', TRUE),
-- Regular admin (password: admin123)
('admin', '$2b$12$8NJQk5S2a12uVGKpbkPZpe6oAPK97pRmTTGcZoLEIHKfU59w9xI4W', 'Regular Admin', 'admin@sachet.gov', 'admin', 'Complaints', TRUE),
-- Operator (password: admin123)
('operator', '$2b$12$8NJQk5S2a12uVGKpbkPZpe6oAPK97pRmTTGcZoLEIHKfU59w9xI4W', 'Complaint Operator', 'operator@sachet.gov', 'operator', 'Field Services', TRUE);

-- Insert sample users
INSERT INTO users (user_id, password_hash, name, email, phone, is_active)
VALUES
-- User 1 (password: user123)
('user123', '$2b$12$cRNv.zRBkLHG7aL0Fn2M0e1CmqT9rHnQFkYzMnB4N8OAKwm5ZeL.C', 'John Doe', 'john@example.com', '9876543210', TRUE),
-- User 2 (password: user123)
('user456', '$2b$12$cRNv.zRBkLHG7aL0Fn2M0e1CmqT9rHnQFkYzMnB4N8OAKwm5ZeL.C', 'Jane Smith', 'jane@example.com', '8765432109', TRUE),
-- User 3 (password: user123)
('user789', '$2b$12$cRNv.zRBkLHG7aL0Fn2M0e1CmqT9rHnQFkYzMnB4N8OAKwm5ZeL.C', 'Robert Brown', 'robert@example.com', '7654321098', TRUE);

-- Insert sample complaints
INSERT INTO complaints (complaint_id, user_id, title, description, category, status, priority, latitude, longitude, address, image_path, admin_notes)
VALUES
-- Complaint 1
('COMP-2025-001', 1, 'Garbage not collected for a week', 'The garbage has not been collected for over a week and is causing health hazards.', 'garbage', 'pending', 'high', 28.6139, 77.2090, '123 Main St, Delhi', 'uploads/garbage_1.jpg', NULL),
-- Complaint 2
('COMP-2025-002', 1, 'Street light not working', 'The street light on the corner of Main St and Park Ave has been out for 3 days.', 'street_light', 'in_progress', 'medium', 28.6129, 77.2295, 'Corner of Main St and Park Ave, Delhi', 'uploads/streetlight_1.jpg', 'Assigned to electrician team'),
-- Complaint 3
('COMP-2025-003', 2, 'Pothole on Main Road', 'There is a large pothole on Main Road near the market that is causing traffic issues.', 'road', 'resolved', 'high', 28.6219, 77.2190, 'Main Road near Central Market, Delhi', 'uploads/pothole_1.jpg', 'Fixed on August 5, 2025'),
-- Complaint 4
('COMP-2025-004', 3, 'Water supply interrupted', 'No water supply in our area for the past 2 days.', 'water', 'pending', 'high', 28.6339, 77.2290, 'Sector 7, Block B, Delhi', NULL, NULL),
-- Complaint 5
('COMP-2025-005', 2, 'Electricity fluctuation', 'We are experiencing regular power fluctuations in the evening hours.', 'electricity', 'in_progress', 'medium', 28.6129, 77.2195, 'Apartment Complex, Tower 3, Delhi', NULL, 'Investigation scheduled'),
-- Complaint 6
('COMP-2025-006', 3, 'Broken park bench', 'The bench in the central park is broken and poses safety risk for children.', 'other', 'pending', 'low', 28.6339, 77.2390, 'Central Park, Delhi', 'uploads/bench_1.jpg', NULL);

-- Insert sample complaint updates
INSERT INTO complaint_updates (complaint_id, admin_id, old_status, new_status, update_message)
VALUES
-- Updates for Complaint 2
(2, 2, 'pending', 'in_progress', 'Complaint assigned to electrician team for inspection'),
-- Updates for Complaint 3
(3, 1, 'pending', 'in_progress', 'Road maintenance team has been dispatched'),
(3, 1, 'in_progress', 'resolved', 'Pothole has been filled and road repaired'),
-- Updates for Complaint 5
(5, 3, 'pending', 'in_progress', 'Power company has been notified and investigation scheduled');
