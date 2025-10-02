-- Create Database
CREATE DATABASE IF NOT EXISTS AdvancedLearningManagementSystem;
USE AdvancedLearningManagementSystem;

-- User Table with Enhanced Attributes
CREATE TABLE User (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    date_of_birth DATE,
    gender ENUM('Male', 'Female', 'Other', 'Prefer Not to Say'),
    profile_image VARCHAR(255),
    bio TEXT,
    phone_number VARCHAR(20),
    address TEXT,
    city VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    registration_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login DATETIME,
    account_status ENUM('Active', 'Suspended', 'Banned', 'Pending') DEFAULT 'Pending',
    email_verified BOOLEAN DEFAULT FALSE,
    two_factor_auth BOOLEAN DEFAULT FALSE,
    preferred_language VARCHAR(10) DEFAULT 'en',
    timezone VARCHAR(50) DEFAULT 'UTC',
    last_password_change DATETIME,
    failed_login_attempts INT DEFAULT 0,
    account_locked_until DATETIME,
    social_media_links JSON,
    notification_preferences JSON
);

-- User Role Table
CREATE TABLE UserRole (
    role_id INT PRIMARY KEY AUTO_INCREMENT,
    role_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    permissions JSON NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP
);

-- User Role Assignment
CREATE TABLE UserRoleAssignment (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    assigned_by INT,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (role_id) REFERENCES UserRole(role_id) ON DELETE CASCADE,
    FOREIGN KEY (assigned_by) REFERENCES User(user_id) ON DELETE SET NULL,
    UNIQUE KEY (user_id, role_id)
);

-- Course Category Table
CREATE TABLE CourseCategory (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    parent_category_id INT,
    image_url VARCHAR(255),
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES CourseCategory(category_id) ON DELETE SET NULL
);

-- Course Table with Enhanced Attributes
CREATE TABLE Course (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    slug VARCHAR(255) UNIQUE NOT NULL,
    description TEXT NOT NULL,
    short_description VARCHAR(255),
    instructor_id INT NOT NULL,
    category_id INT,
    language VARCHAR(50) DEFAULT 'English',
    level ENUM('Beginner', 'Intermediate', 'Advanced', 'All Levels') DEFAULT 'All Levels',
    duration_hours DECIMAL(5,1) DEFAULT 0,
    total_lectures INT DEFAULT 0,
    total_students INT DEFAULT 0,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_price DECIMAL(10,2),
    currency VARCHAR(3) DEFAULT 'USD',
    thumbnail_url VARCHAR(255),
    promo_video_url VARCHAR(255),
    is_published BOOLEAN DEFAULT FALSE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_bestseller BOOLEAN DEFAULT FALSE,
    approval_status ENUM('Pending', 'Approved', 'Rejected') DEFAULT 'Pending',
    rejection_reason TEXT,
    requirements JSON,
    what_you_will_learn JSON,
    target_audience JSON,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    published_at DATETIME,
    FOREIGN KEY (instructor_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES CourseCategory(category_id) ON DELETE SET NULL
);

-- Course Enrollment Table
CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completion_status ENUM('Not Started', 'In Progress', 'Completed', 'Dropped') DEFAULT 'Not Started',
    completion_percentage DECIMAL(5,2) DEFAULT 0.00,
    last_accessed DATETIME,
    enrollment_source ENUM('Web', 'Mobile', 'Admin', 'API') DEFAULT 'Web',
    payment_status ENUM('Free', 'Paid', 'Refunded', 'Pending') DEFAULT 'Free',
    payment_amount DECIMAL(10,2) DEFAULT 0.00,
    certificate_issued BOOLEAN DEFAULT FALSE,
    certificate_issued_date DATETIME,
    certificate_id VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE,
    UNIQUE KEY (user_id, course_id)
);

-- Section/Module Table
CREATE TABLE CourseSection (
    section_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    position INT NOT NULL,
    is_published BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE
);

-- Lesson/Content Table
CREATE TABLE Lesson (
    lesson_id INT PRIMARY KEY AUTO_INCREMENT,
    section_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    content_type ENUM('Video', 'Article', 'Quiz', 'Assignment', 'Download', 'Live Session') NOT NULL,
    duration_minutes INT DEFAULT 0,
    position INT NOT NULL,
    is_published BOOLEAN DEFAULT TRUE,
    is_preview BOOLEAN DEFAULT FALSE,
    video_url VARCHAR(255),
    video_source ENUM('Embedded', 'YouTube', 'Vimeo', 'Custom', 'Other'),
    article_content LONGTEXT,
    attachment_url VARCHAR(255),
    quiz_id INT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (section_id) REFERENCES CourseSection(section_id) ON DELETE CASCADE
);

-- Quiz Table
CREATE TABLE Quiz (
    quiz_id INT PRIMARY KEY AUTO_INCREMENT,
    lesson_id INT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    passing_score INT DEFAULT 70,
    time_limit_minutes INT,
    max_attempts INT DEFAULT 1,
    shuffle_questions BOOLEAN DEFAULT TRUE,
    shuffle_answers BOOLEAN DEFAULT TRUE,
    show_correct_answers BOOLEAN DEFAULT FALSE,
    show_results BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (lesson_id) REFERENCES Lesson(lesson_id) ON DELETE CASCADE
);

-- Question Table
CREATE TABLE Question (
    question_id INT PRIMARY KEY AUTO_INCREMENT,
    quiz_id INT NOT NULL,
    question_type ENUM('Multiple Choice', 'True/False', 'Short Answer', 'Essay', 'Matching', 'Fill in the Blank') NOT NULL,
    question_text TEXT NOT NULL,
    points INT DEFAULT 1,
    position INT NOT NULL,
    explanation TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (quiz_id) REFERENCES Quiz(quiz_id) ON DELETE CASCADE
);

-- Answer Table
CREATE TABLE Answer (
    answer_id INT PRIMARY KEY AUTO_INCREMENT,
    question_id INT NOT NULL,
    answer_text TEXT NOT NULL,
    is_correct BOOLEAN DEFAULT FALSE,
    position INT NOT NULL,
    feedback TEXT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES Question(question_id) ON DELETE CASCADE
);

-- User Quiz Attempt Table
CREATE TABLE QuizAttempt (
    attempt_id INT PRIMARY KEY AUTO_INCREMENT,
    quiz_id INT NOT NULL,
    user_id INT NOT NULL,
    start_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_time DATETIME,
    score DECIMAL(5,2),
    status ENUM('In Progress', 'Completed', 'Abandoned') DEFAULT 'In Progress',
    ip_address VARCHAR(45),
    user_agent TEXT,
    FOREIGN KEY (quiz_id) REFERENCES Quiz(quiz_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- User Quiz Response Table
CREATE TABLE QuizResponse (
    response_id INT PRIMARY KEY AUTO_INCREMENT,
    attempt_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_id INT,
    user_answer TEXT,
    is_correct BOOLEAN,
    points_earned DECIMAL(5,2) DEFAULT 0,
    feedback TEXT,
    response_time_seconds INT,
    FOREIGN KEY (attempt_id) REFERENCES QuizAttempt(attempt_id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES Question(question_id) ON DELETE CASCADE,
    FOREIGN KEY (answer_id) REFERENCES Answer(answer_id) ON DELETE SET NULL
);

-- Assignment Table
CREATE TABLE Assignment (
    assignment_id INT PRIMARY KEY AUTO_INCREMENT,
    lesson_id INT,
    title VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    instructions TEXT NOT NULL,
    due_date DATETIME,
    max_points INT DEFAULT 100,
    submission_type ENUM('Text', 'File', 'Both') DEFAULT 'File',
    allowed_file_types VARCHAR(255),
    max_file_size_mb INT DEFAULT 10,
    resubmission_allowed BOOLEAN DEFAULT FALSE,
    max_resubmissions INT,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (lesson_id) REFERENCES Lesson(lesson_id) ON DELETE CASCADE
);

-- Assignment Submission Table
CREATE TABLE AssignmentSubmission (
    submission_id INT PRIMARY KEY AUTO_INCREMENT,
    assignment_id INT NOT NULL,
    user_id INT NOT NULL,
    submission_text TEXT,
    submission_file_path VARCHAR(255),
    submission_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    grade DECIMAL(5,2),
    feedback TEXT,
    grader_id INT,
    graded_date DATETIME,
    resubmission_count INT DEFAULT 0,
    status ENUM('Submitted', 'Graded', 'Resubmitted', 'Late') DEFAULT 'Submitted',
    ip_address VARCHAR(45),
    FOREIGN KEY (assignment_id) REFERENCES Assignment(assignment_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (grader_id) REFERENCES User(user_id) ON DELETE SET NULL
);

-- Discussion Forum Table
CREATE TABLE DiscussionForum (
    forum_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE
);

-- Discussion Thread Table
CREATE TABLE DiscussionThread (
    thread_id INT PRIMARY KEY AUTO_INCREMENT,
    forum_id INT NOT NULL,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    is_pinned BOOLEAN DEFAULT FALSE,
    is_closed BOOLEAN DEFAULT FALSE,
    view_count INT DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (forum_id) REFERENCES DiscussionForum(forum_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- Discussion Reply Table
CREATE TABLE DiscussionReply (
    reply_id INT PRIMARY KEY AUTO_INCREMENT,
    thread_id INT NOT NULL,
    user_id INT NOT NULL,
    parent_reply_id INT,
    content TEXT NOT NULL,
    is_approved BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (thread_id) REFERENCES DiscussionThread(thread_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (parent_reply_id) REFERENCES DiscussionReply(reply_id) ON DELETE SET NULL
);

-- Notification Table
CREATE TABLE Notification (
    notification_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    notification_type ENUM('System', 'Course', 'Discussion', 'Assignment', 'Payment') NOT NULL,
    related_id INT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    read_at DATETIME,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- Payment Table
CREATE TABLE Payment (
    payment_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    payment_method ENUM('Credit Card', 'PayPal', 'Stripe', 'Bank Transfer', 'Other') NOT NULL,
    transaction_id VARCHAR(255),
    payment_status ENUM('Pending', 'Completed', 'Failed', 'Refunded') DEFAULT 'Pending',
    invoice_number VARCHAR(50),
    description TEXT,
    payment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processed_at DATETIME,
    refund_amount DECIMAL(10,2) DEFAULT 0.00,
    refund_date DATETIME,
    billing_info JSON,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE
);

-- Course Payment Table
CREATE TABLE CoursePayment (
    course_payment_id INT PRIMARY KEY AUTO_INCREMENT,
    payment_id INT NOT NULL,
    enrollment_id INT NOT NULL,
    course_id INT NOT NULL,
    amount_paid DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0.00,
    tax_amount DECIMAL(10,2) DEFAULT 0.00,
    FOREIGN KEY (payment_id) REFERENCES Payment(payment_id) ON DELETE CASCADE,
    FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE
);

-- Certificate Table
CREATE TABLE Certificate (
    certificate_id INT PRIMARY KEY AUTO_INCREMENT,
    certificate_uid VARCHAR(50) UNIQUE NOT NULL,
    user_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_id INT NOT NULL,
    issue_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expiration_date DATETIME,
    verification_url VARCHAR(255),
    template_id INT,
    pdf_path VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE,
    FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id) ON DELETE CASCADE
);

-- Badge Table
CREATE TABLE Badge (
    badge_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    image_url VARCHAR(255) NOT NULL,
    criteria TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- User Badge Table
CREATE TABLE UserBadge (
    user_badge_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    badge_id INT NOT NULL,
    awarded_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    awarded_by INT,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (badge_id) REFERENCES Badge(badge_id) ON DELETE CASCADE,
    FOREIGN KEY (awarded_by) REFERENCES User(user_id) ON DELETE SET NULL
);

-- Learning Path Table
CREATE TABLE LearningPath (
    path_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    created_by INT NOT NULL,
    is_public BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    total_courses INT DEFAULT 0,
    total_duration_hours DECIMAL(5,1) DEFAULT 0,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (created_by) REFERENCES User(user_id) ON DELETE CASCADE
);

-- Learning Path Course Table
CREATE TABLE LearningPathCourse (
    path_course_id INT PRIMARY KEY AUTO_INCREMENT,
    path_id INT NOT NULL,
    course_id INT NOT NULL,
    position INT NOT NULL,
    is_required BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (path_id) REFERENCES LearningPath(path_id) ON DELETE CASCADE,
    FOREIGN KEY (course_id) REFERENCES Course(course_id) ON DELETE CASCADE
);

-- User Learning Path Enrollment
CREATE TABLE UserLearningPath (
    user_path_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    path_id INT NOT NULL,
    enrollment_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completion_status ENUM('Not Started', 'In Progress', 'Completed') DEFAULT 'Not Started',
    completion_percentage DECIMAL(5,2) DEFAULT 0.00,
    last_accessed DATETIME,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (path_id) REFERENCES LearningPath(path_id) ON DELETE CASCADE,
    UNIQUE KEY (user_id, path_id)
);

-- Audit Log Table
CREATE TABLE AuditLog (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    action_type ENUM('CREATE', 'UPDATE', 'DELETE', 'LOGIN', 'LOGOUT', 'ACCESS', 'SECURITY') NOT NULL,
    table_name VARCHAR(50),
    record_id INT,
    user_id INT,
    ip_address VARCHAR(45),
    user_agent TEXT,
    old_values JSON,
    new_values JSON,
    action_timestamp DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE SET NULL
);

-- System Settings Table
CREATE TABLE SystemSetting (
    setting_id INT PRIMARY KEY AUTO_INCREMENT,
    setting_key VARCHAR(100) UNIQUE NOT NULL,
    setting_value TEXT NOT NULL,
    data_type ENUM('STRING', 'INTEGER', 'BOOLEAN', 'JSON', 'ARRAY') DEFAULT 'STRING',
    description TEXT,
    is_public BOOLEAN DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME ON UPDATE CURRENT_TIMESTAMP
);

-- Indexes for Performance Optimization
CREATE INDEX idx_user_email ON User(email);
CREATE INDEX idx_user_status ON User(account_status);
CREATE INDEX idx_course_instructor ON Course(instructor_id);
CREATE INDEX idx_course_status ON Course(approval_status, is_published);
CREATE INDEX idx_enrollment_user_course ON Enrollment(user_id, course_id);
CREATE INDEX idx_enrollment_status ON Enrollment(completion_status);
CREATE INDEX idx_lesson_section ON Lesson(section_id);
CREATE INDEX idx_quiz_lesson ON Quiz(lesson_id);
CREATE INDEX idx_question_quiz ON Question(quiz_id);
CREATE INDEX idx_answer_question ON Answer(question_id);
CREATE INDEX idx_attempt_quiz_user ON QuizAttempt(quiz_id, user_id);
CREATE INDEX idx_assignment_lesson ON Assignment(lesson_id);
CREATE INDEX idx_submission_assignment_user ON AssignmentSubmission(assignment_id, user_id);
CREATE INDEX idx_forum_course ON DiscussionForum(course_id);
CREATE INDEX idx_thread_forum ON DiscussionThread(forum_id);
CREATE INDEX idx_reply_thread ON DiscussionReply(thread_id);
CREATE INDEX idx_notification_user ON Notification(user_id, is_read);
CREATE INDEX idx_payment_user_status ON Payment(user_id, payment_status);
CREATE INDEX idx_certificate_user_course ON Certificate(user_id, course_id);
CREATE INDEX idx_user_badge_user ON UserBadge(user_id);
CREATE INDEX idx_learning_path_creator ON LearningPath(created_by);
CREATE INDEX idx_user_learning_path ON UserLearningPath(user_id, path_id);

-- Full-text Indexes for Search
CREATE FULLTEXT INDEX ft_course_search ON Course(title, description, short_description);
CREATE FULLTEXT INDEX ft_lesson_search ON Lesson(title, description, article_content);
CREATE FULLTEXT INDEX ft_thread_search ON DiscussionThread(title, content);
CREATE FULLTEXT INDEX ft_reply_search ON DiscussionReply(content);

-- Create UserLessonProgress table (missing from original schema)
CREATE TABLE UserLessonProgress (
    progress_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    lesson_id INT NOT NULL,
    completion_status ENUM('Not Started', 'In Progress', 'Completed') DEFAULT 'Not Started',
    progress_percentage INT DEFAULT 0,
    last_accessed DATETIME,
    time_spent_minutes INT DEFAULT 0,
    notes TEXT,
    FOREIGN KEY (user_id) REFERENCES User(user_id) ON DELETE CASCADE,
    FOREIGN KEY (lesson_id) REFERENCES Lesson(lesson_id) ON DELETE CASCADE,
    UNIQUE KEY (user_id, lesson_id)
);

DELIMITER //

-- Procedure for User Registration with Validation
CREATE PROCEDURE RegisterUser(
    IN p_username VARCHAR(50),
    IN p_email VARCHAR(100),
    IN p_password VARCHAR(255),
    IN p_first_name VARCHAR(50),
    IN p_last_name VARCHAR(50),
    IN p_date_of_birth DATE,
    IN p_gender ENUM('Male', 'Female', 'Other', 'Prefer Not to Say')
)
BEGIN
    DECLARE v_email_exists INT DEFAULT 0;
    DECLARE v_username_exists INT DEFAULT 0;
    DECLARE v_user_id INT;
    
    -- Check if email already exists
    SELECT COUNT(*) INTO v_email_exists FROM User WHERE email = p_email;
    IF v_email_exists > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Email address already in use';
    END IF;
    
    -- Check if username already exists
    SELECT COUNT(*) INTO v_username_exists FROM User WHERE username = p_username;
    IF v_username_exists > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Username already taken';
    END IF;
    
    -- Validate password complexity (basic check)
    IF LENGTH(p_password) < 8 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Password must be at least 8 characters long';
    END IF;
    
    -- Insert new user
    INSERT INTO User (
        username,
        email,
        password_hash,
        first_name,
        last_name,
        date_of_birth,
        gender,
        account_status
    ) VALUES (
        p_username,
        p_email,
        -- In a real application, you would hash the password properly
        SHA2(CONCAT(p_password, p_email), 256),
        p_first_name,
        p_last_name,
        p_date_of_birth,
        p_gender,
        'Pending' -- Email verification required
    );
    
    -- Get the new user ID
    SET v_user_id = LAST_INSERT_ID();
    
    -- Assign default role (Student)
    INSERT INTO UserRoleAssignment (user_id, role_id)
    VALUES (v_user_id, 3); -- Assuming role_id 3 is 'Student'
    
    -- Log the registration
    INSERT INTO AuditLog (
        action_type,
        table_name,
        record_id,
        user_id,
        new_values
    ) VALUES (
        'CREATE',
        'User',
        v_user_id,
        v_user_id,
        JSON_OBJECT('username', p_username, 'email', p_email)
    );
    
    -- Return success and user ID
    SELECT 'User registered successfully' AS message, v_user_id AS user_id;
END //

-- Procedure for Course Enrollment with Payment Processing
CREATE PROCEDURE EnrollInCourse(
    IN p_user_id INT,
    IN p_course_id INT,
    IN p_payment_method ENUM('Credit Card', 'PayPal', 'Stripe', 'Bank Transfer', 'Other'),
    IN p_payment_details JSON
)
BEGIN
    DECLARE v_course_price DECIMAL(10,2) DEFAULT 0;
    DECLARE v_discount_price DECIMAL(10,2) DEFAULT 0;
    DECLARE v_final_price DECIMAL(10,2) DEFAULT 0;
    DECLARE v_is_free BOOLEAN DEFAULT FALSE;
    DECLARE v_already_enrolled INT DEFAULT 0;
    DECLARE v_payment_id INT;
    DECLARE v_enrollment_id INT;
    DECLARE v_instructor_id INT;
    
    -- Check if user is already enrolled
    SELECT COUNT(*) INTO v_already_enrolled 
    FROM Enrollment 
    WHERE user_id = p_user_id AND course_id = p_course_id;
    
    IF v_already_enrolled > 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User is already enrolled in this course';
    END IF;
    
    -- Get course pricing information
    SELECT price, discount_price, instructor_id 
    INTO v_course_price, v_discount_price, v_instructor_id
    FROM Course 
    WHERE course_id = p_course_id;
    
    -- Determine final price
    IF v_discount_price IS NOT NULL AND v_discount_price > 0 THEN
        SET v_final_price = v_discount_price;
    ELSE
        SET v_final_price = v_course_price;
    END IF;
    
    -- Check if course is free
    IF v_final_price = 0 THEN
        SET v_is_free = TRUE;
    END IF;
    
    -- Start transaction
    START TRANSACTION;
    
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;
        
        -- Create payment record if not free
        IF NOT v_is_free THEN
            INSERT INTO Payment (
                user_id,
                amount,
                payment_method,
                payment_status,
                billing_info
            ) VALUES (
                p_user_id,
                v_final_price,
                p_payment_method,
                'Completed',
                p_payment_details
            );
            
            SET v_payment_id = LAST_INSERT_ID();
        END IF;
        
        -- Create enrollment record
        INSERT INTO Enrollment (
            user_id,
            course_id,
            payment_status,
            payment_amount
        ) VALUES (
            p_user_id,
            p_course_id,
            IF(v_is_free, 'Free', 'Paid'),
            IF(v_is_free, 0, v_final_price)
        );
        
        SET v_enrollment_id = LAST_INSERT_ID();
        
        -- Link payment to enrollment if not free
        IF NOT v_is_free THEN
            INSERT INTO CoursePayment (
                payment_id,
                enrollment_id,
                course_id,
                amount_paid
            ) VALUES (
                v_payment_id,
                v_enrollment_id,
                p_course_id,
                v_final_price
            );
        END IF;
        
        -- Update course student count
        UPDATE Course 
        SET total_students = total_students + 1 
        WHERE course_id = p_course_id;
        
        -- Log the enrollment
        INSERT INTO AuditLog (
            action_type,
            table_name,
            record_id,
            user_id,
            new_values
        ) VALUES (
            'CREATE',
            'Enrollment',
            v_enrollment_id,
            p_user_id,
            JSON_OBJECT('course_id', p_course_id, 'price', v_final_price)
        );
        
        -- Create notification for instructor
        INSERT INTO Notification (
            user_id,
            title,
            message,
            notification_type,
            related_id
        ) VALUES (
            v_instructor_id,
            'New Enrollment',
            CONCAT('A new student has enrolled in your course: ', (SELECT title FROM Course WHERE course_id = p_course_id)),
            'Course',
            p_course_id
        );
        
        COMMIT;
    END;
    
    SELECT 
        'Enrollment successful' AS message,
        v_enrollment_id AS enrollment_id,
        v_final_price AS amount_paid,
        IF(v_is_free, 'Free Enrollment', 'Paid Enrollment') AS enrollment_type;
END //

-- Procedure for Marking Course as Complete
CREATE PROCEDURE MarkCourseComplete(
    IN p_enrollment_id INT
)
BEGIN
    DECLARE v_user_id INT;
    DECLARE v_course_id INT;
    DECLARE v_certificate_uid VARCHAR(50);
    DECLARE v_certificate_id INT;
    
    -- Get enrollment information
    SELECT user_id, course_id INTO v_user_id, v_course_id
    FROM Enrollment
    WHERE enrollment_id = p_enrollment_id;
    
    IF v_user_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Enrollment not found';
    END IF;
    
    -- Generate certificate UID
    SET v_certificate_uid = CONCAT(
        'CERT-',
        DATE_FORMAT(CURRENT_DATE(), '%Y%m%d'),
        '-',
        LPAD(FLOOR(RAND() * 10000), 4, '0')
    );
    
    -- Start transaction
    START TRANSACTION;
    
    BEGIN
        DECLARE EXIT HANDLER FOR SQLEXCEPTION
        BEGIN
            ROLLBACK;
            RESIGNAL;
        END;
        
        -- Update enrollment status
        UPDATE Enrollment
        SET completion_status = 'Completed',
            completion_percentage = 100,
            certificate_issued = TRUE,
            certificate_issued_date = CURRENT_TIMESTAMP(),
            certificate_id = v_certificate_uid
        WHERE enrollment_id = p_enrollment_id;
        
        -- Create certificate record
        INSERT INTO Certificate (
            certificate_uid,
            user_id,
            course_id,
            enrollment_id,
            verification_url
        ) VALUES (
            v_certificate_uid,
            v_user_id,
            v_course_id,
            p_enrollment_id,
            CONCAT('https://lms.example.com/verify/', v_certificate_uid)
        );
        
        SET v_certificate_id = LAST_INSERT_ID();
        
        -- Create notification for student
        INSERT INTO Notification (
            user_id,
            title,
            message,
            notification_type,
            related_id
        ) VALUES (
            v_user_id,
            'Course Completed!',
            CONCAT('Congratulations! You have completed the course and earned a certificate.'),
            'Course',
            v_course_id
        );
        
        -- Log the completion
        INSERT INTO AuditLog (
            action_type,
            table_name,
            record_id,
            user_id,
            new_values
        ) VALUES (
            'UPDATE',
            'Enrollment',
            p_enrollment_id,
            v_user_id,
            JSON_OBJECT('status', 'Completed', 'certificate_uid', v_certificate_uid)
        );
        
        COMMIT;
    END;
    
    SELECT 
        'Course completed successfully' AS message,
        v_certificate_uid AS certificate_id,
        CONCAT('https://lms.example.com/verify/', v_certificate_uid) AS verification_url;
END //

-- Procedure for Generating Course Recommendations
CREATE PROCEDURE GenerateCourseRecommendations(
    IN p_user_id INT,
    IN p_limit INT
)
BEGIN
    -- Delete old recommendations if they exist
    -- (Assuming you have a CourseRecommendation table)
    
    -- Insert recommendations based on user's enrolled courses
    -- This is a simplified version - in practice you'd have more sophisticated logic
    
    -- Example: Recommend courses in same category as user's completed courses
    SELECT 
        c.course_id,
        c.title,
        c.short_description,
        c.price,
        c.discount_price,
        CONCAT(u.first_name, ' ', u.last_name) AS instructor,
        cc.name AS category
    FROM 
        Course c
    JOIN 
        User u ON c.instructor_id = u.user_id
    JOIN 
        CourseCategory cc ON c.category_id = cc.category_id
    WHERE 
        c.course_id NOT IN (
            SELECT course_id FROM Enrollment WHERE user_id = p_user_id
        )
        AND c.category_id IN (
            SELECT c2.category_id 
            FROM Course c2
            JOIN Enrollment e ON c2.course_id = e.course_id
            WHERE e.user_id = p_user_id AND e.completion_status = 'Completed'
            GROUP BY c2.category_id
        )
        AND c.is_published = TRUE
        AND c.approval_status = 'Approved'
    ORDER BY 
        c.total_students DESC, c.is_featured DESC
    LIMIT p_limit;
END //
-- Procedure for Bulk Course Import
CREATE PROCEDURE BulkImportCourses(
    IN p_instructor_id INT,
    IN p_course_data JSON
)
BEGIN
    DECLARE i INT DEFAULT 0;
    DECLARE v_course_count INT;
    DECLARE v_course_json JSON;
    DECLARE v_title VARCHAR(255);
    DECLARE v_description TEXT;
    DECLARE v_category_id INT;
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_success_count INT DEFAULT 0;
    DECLARE v_failure_count INT DEFAULT 0;
    DECLARE v_errors TEXT DEFAULT '';
    DECLARE v_error_msg TEXT;
    
    -- Get the number of courses in the JSON array
    SET v_course_count = JSON_LENGTH(p_course_data);
    
    -- Validate instructor exists
    IF NOT EXISTS (SELECT 1 FROM User WHERE user_id = p_instructor_id AND account_status = 'Active') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Instructor not found or not active';
    END IF;
    
    -- Process each course in the JSON array
    WHILE i < v_course_count DO
        BEGIN
            DECLARE CONTINUE HANDLER FOR SQLEXCEPTION 
            BEGIN
                GET DIAGNOSTICS CONDITION 1 v_error_msg = MESSAGE_TEXT;
                SET v_failure_count = v_failure_count + 1;
                SET v_errors = CONCAT(v_errors, 'Course ', i+1, ': ', v_error_msg, '; ');
            END;
            
            SET v_course_json = JSON_EXTRACT(p_course_data, CONCAT('$[', i, ']'));
            SET v_title = JSON_UNQUOTE(JSON_EXTRACT(v_course_json, '$.title'));
            SET v_description = JSON_UNQUOTE(JSON_EXTRACT(v_course_json, '$.description'));
            SET v_category_id = JSON_EXTRACT(v_course_json, '$.category_id');
            SET v_price = JSON_EXTRACT(v_course_json, '$.price');
            
            -- Validate required fields
            IF v_title IS NULL OR v_description IS NULL OR v_price IS NULL THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Missing required fields';
            END IF;
            
            -- Validate category exists if provided
            IF v_category_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM CourseCategory WHERE category_id = v_category_id) THEN
                SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid category ID';
            END IF;
            
            -- Insert the course
            INSERT INTO Course (
                title,
                slug,
                description,
                instructor_id,
                category_id,
                price,
                approval_status
            ) VALUES (
                v_title,
                LOWER(REPLACE(REPLACE(REPLACE(v_title, ' ', '-'), '''', ''), '"', '')),
                v_description,
                p_instructor_id,
                v_category_id,
                v_price,
                'Pending'
            );
            
            SET v_success_count = v_success_count + 1;
        END;
        
        SET i = i + 1;
    END WHILE;
    
    -- Log the bulk import
    INSERT INTO AuditLog (
        action_type,
        table_name,
        record_id,
        user_id,
        new_values
    ) VALUES (
        'CREATE',
        'Course',
        NULL,
        p_instructor_id,
        JSON_OBJECT('total_courses', v_course_count, 'success', v_success_count, 'failures', v_failure_count)
    );
    
    -- Return results
    SELECT 
        v_success_count AS success_count,
        v_failure_count AS failure_count,
        CASE 
            WHEN v_failure_count > 0 THEN CONCAT('Some courses failed to import: ', v_errors)
            ELSE 'All courses imported successfully'
        END AS message;
END //

-- Procedure for User Progress Tracking
CREATE PROCEDURE TrackUserProgress(
    IN p_user_id INT,
    IN p_course_id INT
)
BEGIN
    DECLARE v_total_lessons INT;
    DECLARE v_completed_lessons INT;
    DECLARE v_completion_percentage DECIMAL(5,2);
    DECLARE v_enrollment_id INT;
    
    -- Check if user is enrolled in the course
    SELECT enrollment_id INTO v_enrollment_id
    FROM Enrollment
    WHERE user_id = p_user_id AND course_id = p_course_id;
    
    IF v_enrollment_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User is not enrolled in this course';
    END IF;
    
    -- Get total lessons in the course
    SELECT COUNT(*) INTO v_total_lessons
    FROM Lesson l
    JOIN CourseSection cs ON l.section_id = cs.section_id
    WHERE cs.course_id = p_course_id
    AND l.is_published = TRUE;
    
    -- Get completed lessons
    SELECT COUNT(*) INTO v_completed_lessons
    FROM UserLessonProgress
    WHERE user_id = p_user_id 
    AND lesson_id IN (
        SELECT l.lesson_id
        FROM Lesson l
        JOIN CourseSection cs ON l.section_id = cs.section_id
        WHERE cs.course_id = p_course_id
    )
    AND completion_status = 'Completed';
    
    -- Calculate completion percentage
    IF v_total_lessons > 0 THEN
        SET v_completion_percentage = (v_completed_lessons / v_total_lessons) * 100;
    ELSE
        SET v_completion_percentage = 0;
    END IF;
    
    -- Update enrollment record
    UPDATE Enrollment
    SET completion_percentage = v_completion_percentage,
        last_accessed = CURRENT_TIMESTAMP,
        completion_status = CASE
            WHEN v_completion_percentage >= 100 THEN 'Completed'
            WHEN v_completion_percentage > 0 THEN 'In Progress'
            ELSE 'Not Started'
        END
    WHERE enrollment_id = v_enrollment_id;
    
    -- Return progress information
    SELECT 
        v_total_lessons AS total_lessons,
        v_completed_lessons AS completed_lessons,
        v_completion_percentage AS completion_percentage,
        CASE
            WHEN v_completion_percentage >= 100 THEN 'Course Completed'
            WHEN v_completion_percentage > 0 THEN 'In Progress'
            ELSE 'Not Started'
        END AS status;
END //

-- Procedure for Generating Learning Analytics Report
CREATE PROCEDURE GenerateLearningAnalyticsReport(
    IN p_course_id INT,
    IN p_start_date DATE,
    IN p_end_date DATE
)
BEGIN
    -- Course overview
    SELECT 
        c.title AS course_title,
        c.description,
        CONCAT(u.first_name, ' ', u.last_name) AS instructor,
        c.total_students,
        c.created_at,
        c.updated_at,
        AVG(e.completion_percentage) AS avg_completion,
        COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) AS completed_count,
        COUNT(CASE WHEN e.completion_status = 'In Progress' THEN 1 END) AS in_progress_count,
        COUNT(CASE WHEN e.completion_status = 'Not Started' THEN 1 END) AS not_started_count
    FROM 
        Course c
    JOIN 
        User u ON c.instructor_id = u.user_id
    LEFT JOIN 
        Enrollment e ON c.course_id = e.course_id
    WHERE 
        c.course_id = p_course_id
    GROUP BY 
        c.course_id;
    
    -- Enrollment trends
    SELECT 
        DATE_FORMAT(enrollment_date, '%Y-%m-%d') AS enrollment_day,
        COUNT(*) AS enrollments
    FROM 
        Enrollment
    WHERE 
        course_id = p_course_id
        AND enrollment_date BETWEEN p_start_date AND p_end_date
    GROUP BY 
        enrollment_day
    ORDER BY 
        enrollment_day;
    
    -- Lesson completion rates
    SELECT 
        l.lesson_id,
        l.title AS lesson_title,
        l.content_type,
        l.duration_minutes,
        COUNT(ulp.user_id) AS total_attempts,
        COUNT(CASE WHEN ulp.completion_status = 'Completed' THEN 1 END) AS completed_attempts,
        ROUND((COUNT(CASE WHEN ulp.completion_status = 'Completed' THEN 1 END) / COUNT(ulp.user_id)) * 100, 2) AS completion_rate
    FROM 
        Lesson l
    JOIN 
        CourseSection cs ON l.section_id = cs.section_id
    LEFT JOIN 
        UserLessonProgress ulp ON l.lesson_id = ulp.lesson_id
    WHERE 
        cs.course_id = p_course_id
        AND l.is_published = TRUE
    GROUP BY 
        l.lesson_id
    ORDER BY 
        completion_rate DESC;
    
    -- Quiz performance
    SELECT 
        q.quiz_id,
        q.title AS quiz_title,
        COUNT(qa.attempt_id) AS total_attempts,
        AVG(qa.score) AS avg_score,
        MIN(qa.score) AS min_score,
        MAX(qa.score) AS max_score,
        COUNT(CASE WHEN qa.score >= q.passing_score THEN 1 END) AS passing_attempts,
        ROUND((COUNT(CASE WHEN qa.score >= q.passing_score THEN 1 END) / COUNT(qa.attempt_id)) * 100, 2) AS pass_rate
    FROM 
        Quiz q
    JOIN 
        Lesson l ON q.lesson_id = l.lesson_id
    JOIN 
        CourseSection cs ON l.section_id = cs.section_id
    LEFT JOIN 
        QuizAttempt qa ON q.quiz_id = qa.quiz_id
    WHERE 
        cs.course_id = p_course_id
    GROUP BY 
        q.quiz_id;
    
    -- Discussion activity
    SELECT 
        df.forum_id,
        df.title AS forum_title,
        COUNT(DISTINCT dt.thread_id) AS total_threads,
        COUNT(DISTINCT dr.reply_id) AS total_replies,
        COUNT(DISTINCT dt.user_id) AS unique_participants
    FROM 
        DiscussionForum df
    LEFT JOIN 
        DiscussionThread dt ON df.forum_id = dt.forum_id
    LEFT JOIN 
        DiscussionReply dr ON dt.thread_id = dr.thread_id
    WHERE 
        df.course_id = p_course_id
    GROUP BY 
        df.forum_id;
END //

-- Procedure for Automated Course Approval
CREATE PROCEDURE AutoApproveCourses()
BEGIN
    DECLARE v_approved_count INT DEFAULT 0;
    DECLARE v_rejected_count INT DEFAULT 0;
    
    -- Approve courses from trusted instructors
    UPDATE Course c
    JOIN User u ON c.instructor_id = u.user_id
    SET c.approval_status = 'Approved',
        c.published_at = CURRENT_TIMESTAMP,
        c.is_published = TRUE
    WHERE c.approval_status = 'Pending'
    AND u.account_status = 'Active'
    AND EXISTS (
        SELECT 1 FROM UserRoleAssignment ura
        JOIN UserRole ur ON ura.role_id = ur.role_id
        WHERE ura.user_id = u.user_id
        AND ur.role_name = 'Verified Instructor'
    )
    AND c.title IS NOT NULL
    AND c.description IS NOT NULL
    AND c.thumbnail_url IS NOT NULL;
    
    SET v_approved_count = ROW_COUNT();
    
    -- Reject incomplete courses older than 30 days
    UPDATE Course
    SET approval_status = 'Rejected',
        rejection_reason = 'Incomplete submission - auto rejected after 30 days'
    WHERE approval_status = 'Pending'
    AND created_at < DATE_SUB(CURRENT_DATE(), INTERVAL 30 DAY)
    AND (title IS NULL OR description IS NULL OR thumbnail_url IS NULL);
    
    SET v_rejected_count = ROW_COUNT();
    
    -- Log the auto-approval results
    INSERT INTO AuditLog (
        action_type,
        table_name,
        record_id,
        user_id,
        new_values
    ) VALUES (
        'UPDATE',
        'Course',
        NULL,
        NULL,
        JSON_OBJECT('auto_approved', v_approved_count, 'auto_rejected', v_rejected_count)
    );
    
    SELECT 
        v_approved_count AS approved_courses,
        v_rejected_count AS rejected_courses;
END //

DELIMITER ;

-- Sample Data Insertion
INSERT INTO UserRole (role_name, description, permissions) VALUES 
('Administrator', 'System administrator with full access', '{"all": true}'),
('Instructor', 'Course instructor with teaching privileges', '{"create_courses": true, "manage_own_courses": true}'),
('Student', 'Regular student user', '{"enroll_in_courses": true, "access_content": true}'),
('Content Moderator', 'Moderates course content', '{"approve_courses": true, "flag_content": true}');

INSERT INTO CourseCategory (name, description, is_active) VALUES 
('Programming', 'Courses about programming and software development', TRUE),
('Business', 'Business, finance, and entrepreneurship courses', TRUE),
('Design', 'Graphic design, UX/UI, and creative courses', TRUE),
('Data Science', 'Data analysis, machine learning, and AI courses', TRUE);

INSERT INTO User (username, email, password_hash, first_name, last_name, account_status, email_verified) VALUES 
('admin', 'admin@lms.edu', SHA2('admin123', 256), 'System', 'Admin', 'Active', TRUE),
('instructor1', 'instructor1@lms.edu', SHA2('teach123', 256), 'John', 'Doe', 'Active', TRUE),
('student1', 'student1@lms.edu', SHA2('learn123', 256), 'Alice', 'Smith', 'Active', TRUE),
('moderator1', 'moderator1@lms.edu', SHA2('mod123', 256), 'Bob', 'Johnson', 'Active', TRUE);

INSERT INTO UserRoleAssignment (user_id, role_id) VALUES 
(1, 1), -- admin as Administrator
(2, 2), -- instructor1 as Instructor
(3, 3), -- student1 as Student
(4, 4); -- moderator1 as Content Moderator

INSERT INTO Course (title, slug, description, instructor_id, category_id, price, is_published, approval_status) VALUES 
('Introduction to Python', 'introduction-to-python', 'Learn Python programming from scratch', 2, 1, 49.99, TRUE, 'Approved'),
('Business Fundamentals', 'business-fundamentals', 'Essential business concepts for entrepreneurs', 2, 2, 39.99, TRUE, 'Approved'),
('Web Design Basics', 'web-design-basics', 'HTML, CSS and design principles', 2, 3, 29.99, TRUE, 'Approved');

INSERT INTO Enrollment (user_id, course_id, completion_status, payment_status) VALUES 
(3, 1, 'In Progress', 'Paid'),
(3, 2, 'Not Started', 'Paid');

INSERT INTO DiscussionForum (course_id, title, description) VALUES 
(1, 'Python General Discussion', 'Discuss anything related to Python'),
(2, 'Business Questions', 'Ask questions about business concepts');

INSERT INTO DiscussionThread (forum_id, user_id, title, content) VALUES
(1, 3, 'Help with variables', 'I am confused about variable scope in Python...'),
(1, 3, 'Python libraries', 'Which libraries should I learn first?');

INSERT INTO DiscussionReply (thread_id, user_id, content) VALUES
(1, 2, 'Variable scope in Python depends on where you define it...'),
(1, 4, 'Look into namespaces to understand scoping better'),
(2, 2, 'Start with the standard library, then maybe numpy and pandas');

INSERT INTO CourseSection (course_id, title, position) VALUES 
(1, 'Getting Started with Python', 1),
(1, 'Python Fundamentals', 2),
(1, 'Advanced Python Concepts', 3);

INSERT INTO Lesson (section_id, title, content_type, position) VALUES 
(1, 'Installing Python', 'Article', 1),
(1, 'Your First Python Program', 'Video', 2),
(2, 'Variables and Data Types', 'Video', 1),
(2, 'Conditional Statements', 'Video', 2),
(3, 'Functions in Python', 'Video', 1),
(3, 'Working with Files', 'Video', 2);

-- Demonstration Queries (for showing functionality to your teacher)

-- 1. Show all users with their roles
SELECT u.user_id, u.username, u.email, ur.role_name 
FROM User u
JOIN UserRoleAssignment ura ON u.user_id = ura.user_id
JOIN UserRole ur ON ura.role_id = ur.role_id;

-- 2. Show all courses with their categories and instructors
SELECT c.course_id, c.title, cc.name AS category, 
       CONCAT(u.first_name, ' ', u.last_name) AS instructor,
       c.price, c.is_published, c.approval_status
FROM Course c
JOIN CourseCategory cc ON c.category_id = cc.category_id
JOIN User u ON c.instructor_id = u.user_id;

-- 3. Show enrollments with user and course information
SELECT e.enrollment_id, 
       CONCAT(u.first_name, ' ', u.last_name) AS student,
       c.title AS course,
       e.enrollment_date,
       e.completion_status,
       e.completion_percentage
FROM Enrollment e
JOIN User u ON e.user_id = u.user_id
JOIN Course c ON e.course_id = c.course_id;

-- 4. Show course content structure
SELECT c.title AS course, cs.title AS section, 
       l.title AS lesson, l.content_type, l.position
FROM Course c
JOIN CourseSection cs ON c.course_id = cs.course_id
JOIN Lesson l ON cs.section_id = l.section_id
ORDER BY c.title, cs.position, l.position;

-- 5. Show student progress in a course (modified version)
SELECT 
    u.username, 
    c.title AS course, 
    IFNULL(COUNT(ulp.lesson_id), 0) AS lessons_completed,
    (SELECT COUNT(*) FROM Lesson l 
     JOIN CourseSection cs ON l.section_id = cs.section_id 
     WHERE cs.course_id = c.course_id) AS total_lessons,
    IFNULL(ROUND(COUNT(ulp.lesson_id) / 
          (SELECT COUNT(*) FROM Lesson l 
           JOIN CourseSection cs ON l.section_id = cs.section_id 
           WHERE cs.course_id = c.course_id) * 100, 2), 0) AS completion_percentage
FROM 
    User u
JOIN 
    Enrollment e ON u.user_id = e.user_id
JOIN 
    Course c ON e.course_id = c.course_id
LEFT JOIN 
    UserLessonProgress ulp ON u.user_id = ulp.user_id AND ulp.completion_status = 'Completed'
LEFT JOIN 
    Lesson l ON ulp.lesson_id = l.lesson_id
LEFT JOIN 
    CourseSection cs ON l.section_id = cs.section_id AND cs.course_id = c.course_id
GROUP BY 
    u.user_id, c.course_id;

-- 6. Show course analytics
SELECT c.title,
       COUNT(e.enrollment_id) AS total_enrollments,
       AVG(e.completion_percentage) AS avg_completion,
       COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) AS completed_count,
       COUNT(CASE WHEN e.completion_status = 'In Progress' THEN 1 END) AS in_progress_count
FROM Course c
LEFT JOIN Enrollment e ON c.course_id = e.course_id
GROUP BY c.course_id;

-- 7. Show discussion activity
SELECT c.title AS course, df.title AS forum,
       COUNT(DISTINCT dt.thread_id) AS threads,
       COUNT(DISTINCT dr.reply_id) AS replies,
       COUNT(DISTINCT dt.user_id) AS participants
FROM Course c
JOIN DiscussionForum df ON c.course_id = df.course_id
LEFT JOIN DiscussionThread dt ON df.forum_id = dt.forum_id
LEFT JOIN DiscussionReply dr ON dt.thread_id = dr.thread_id
GROUP BY df.forum_id;

-- 8. Demonstrate stored procedure for user registration
CALL RegisterUser('newstudent', 'newstudent@example.com', 'securepassword123', 'New', 'Student', '2000-01-01', 'Other');

-- 9. Demonstrate stored procedure for course enrollment
CALL EnrollInCourse(3, 3, 'Credit Card', '{"card_number": "4111111111111111", "expiry": "12/25", "cvv": "123"}');

-- 10. Demonstrate stored procedure for marking course complete
-- First, simulate completing lessons
INSERT INTO UserLessonProgress (user_id, lesson_id, completion_status) VALUES 
(3, 1, 'Completed'),
(3, 2, 'Completed'),
(3, 3, 'Completed'),
(3, 4, 'Completed'),
(3, 5, 'Completed'),
(3, 6, 'Completed');

-- Then mark course complete
CALL MarkCourseComplete(1);

-- 11.Show the resulting certificate
SELECT c.certificate_uid, u.username, co.title AS course, c.issue_date, c.verification_url
FROM Certificate c
JOIN User u ON c.user_id = u.user_id
JOIN Course co ON c.course_id = co.course_id;

-- 12.Course Popularity vs. Completion Rate Analysis
SELECT 
    c.title AS course_name,
    c.total_students AS enrollment_count,
    COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) AS completed_students,
    ROUND((COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) / c.total_students) * 100, 2) AS completion_rate,
    CASE 
        WHEN c.total_students > 100 THEN 'High Enrollment'
        WHEN c.total_students > 50 THEN 'Medium Enrollment'
        ELSE 'Low Enrollment'
    END AS popularity_category,
    CASE 
        WHEN (COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) / c.total_students) * 100 > 75 THEN 'High Completion'
        WHEN (COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) / c.total_students) * 100 > 40 THEN 'Medium Completion'
        ELSE 'Low Completion'
    END AS completion_category
FROM 
    Course c
LEFT JOIN 
    Enrollment e ON c.course_id = e.course_id
WHERE 
    c.total_students > 0
GROUP BY 
    c.course_id
ORDER BY 
    c.total_students DESC, completion_rate DESC;
    

-- 13 instructor revenue and course success rate 
SELECT 
    CONCAT(u.first_name, ' ', u.last_name) AS instructor_name,
    c.title AS course_title,
    c.price,
    c.total_students,
    COUNT(e.enrollment_id) AS verified_enrollments,
    SUM(e.payment_amount) AS total_revenue,
    ROUND(AVG(e.completion_percentage), 2) AS avg_completion_percentage,
    COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) AS students_completed,
    ROUND((COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) / COUNT(e.enrollment_id)) * 100, 2) AS course_success_rate,
    RANK() OVER (PARTITION BY c.instructor_id ORDER BY SUM(e.payment_amount) DESC) AS revenue_rank,
    RANK() OVER (PARTITION BY c.instructor_id ORDER BY (COUNT(CASE WHEN e.completion_status = 'Completed' THEN 1 END) / COUNT(e.enrollment_id)) DESC) AS success_rank
FROM 
    User u
JOIN 
    Course c ON u.user_id = c.instructor_id
LEFT JOIN 
    Enrollment e ON c.course_id = e.course_id
GROUP BY 
    u.user_id, c.course_id
HAVING 
    verified_enrollments > 0
ORDER BY 
    total_revenue DESC, course_success_rate DESC;
    
    -- 14 Student engaement heatmap
    SELECT 
    CONCAT(u.first_name, ' ', u.last_name) AS student_name,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 1 THEN 1 ELSE 0 END) AS Sunday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 2 THEN 1 ELSE 0 END) AS Monday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 3 THEN 1 ELSE 0 END) AS Tuesday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 4 THEN 1 ELSE 0 END) AS Wednesday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 5 THEN 1 ELSE 0 END) AS Thursday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 6 THEN 1 ELSE 0 END) AS Friday,
    SUM(CASE WHEN DAYOFWEEK(ulp.last_accessed) = 7 THEN 1 ELSE 0 END) AS Saturday,
    SUM(CASE WHEN HOUR(ulp.last_accessed) BETWEEN 0 AND 5 THEN 1 ELSE 0 END) AS night_owl,
    SUM(CASE WHEN HOUR(ulp.last_accessed) BETWEEN 6 AND 11 THEN 1 ELSE 0 END) AS morning_person,
    SUM(CASE WHEN HOUR(ulp.last_accessed) BETWEEN 12 AND 17 THEN 1 ELSE 0 END) AS afternoon_learner,
    SUM(CASE WHEN HOUR(ulp.last_accessed) BETWEEN 18 AND 23 THEN 1 ELSE 0 END) AS evening_student,
    COUNT(ulp.progress_id) AS total_activities,
    SUM(ulp.time_spent_minutes) AS total_minutes_spent
FROM 
    User u
JOIN 
    UserLessonProgress ulp ON u.user_id = ulp.user_id
JOIN 
    Enrollment e ON u.user_id = e.user_id
GROUP BY 
    u.user_id
HAVING 
    total_activities > 10
ORDER BY 
    total_minutes_spent DESC;
    
    -- 15 Content effectiveness
    SELECT 
    cs.title AS section_name,
    l.title AS lesson_title,
    l.content_type,
    l.duration_minutes,
    COUNT(DISTINCT ulp.user_id) AS student_views,
    AVG(ulp.time_spent_minutes) AS avg_time_spent,
    (AVG(ulp.time_spent_minutes) / l.duration_minutes) AS engagement_ratio,
    ROUND((COUNT(CASE WHEN ulp.completion_status = 'Completed' THEN 1 END) / COUNT(DISTINCT ulp.user_id)) * 100, 2) AS completion_rate,
    CASE WHEN l.content_type = 'Quiz' THEN
        (SELECT AVG(qa.score) FROM QuizAttempt qa 
         JOIN Quiz q ON qa.quiz_id = q.quiz_id
         WHERE q.lesson_id = l.lesson_id)
    ELSE NULL END AS avg_quiz_score,
    (SELECT COUNT(*) FROM DiscussionThread dt 
     JOIN DiscussionForum df ON dt.forum_id = df.forum_id
     WHERE df.course_id = cs.course_id AND dt.title LIKE CONCAT('%', l.title, '%')) AS related_discussions
FROM 
    CourseSection cs
JOIN 
    Lesson l ON cs.section_id = l.section_id
LEFT JOIN 
    UserLessonProgress ulp ON l.lesson_id = ulp.lesson_id
GROUP BY 
    l.lesson_id
HAVING 
    student_views > 0
ORDER BY 
    engagement_ratio DESC, completion_rate DESC;