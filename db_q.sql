-- Table: modules
CREATE TABLE modules (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);
INSERT INTO modules (name) VALUES ('Institute Management');
INSERT INTO modules (name) VALUES ('Role Management');
INSERT INTO modules (name) VALUES ('Academic Year');
INSERT INTO modules (name) VALUES ('School Course');
INSERT INTO modules (name) VALUES ('Section');
INSERT INTO modules (name) VALUES ('Subject');

-- Table: sub_modules
CREATE TABLE sub_modules (
    id SERIAL PRIMARY KEY,
    module_id INTEGER NOT NULL,
    name VARCHAR(100) UNIQUE NOT NULL
);
INSERT INTO sub_modules (module_id, name) VALUES (1, 'Add Institute');
INSERT INTO sub_modules (module_id, name) VALUES (1, 'View Institute');
INSERT INTO sub_modules (module_id, name) VALUES (1, 'Edit Institute');
INSERT INTO sub_modules (module_id, name) VALUES (1, 'Delete Institute');
INSERT INTO sub_modules (module_id, name) VALUES (2, 'Add Role');
INSERT INTO sub_modules (module_id, name) VALUES (2, 'View Role');
INSERT INTO sub_modules (module_id, name) VALUES (2, 'Edit Role');
INSERT INTO sub_modules (module_id, name) VALUES (2, 'Delete Role');
INSERT INTO sub_modules (module_id, name) VALUES (3, 'Add Academic Year');
INSERT INTO sub_modules (module_id, name) VALUES (3, 'View Academic Year');
INSERT INTO sub_modules (module_id, name) VALUES (3, 'Edit Academic Year');
INSERT INTO sub_modules (module_id, name) VALUES (3, 'Delete Academic Year');
INSERT INTO sub_modules (module_id, name) VALUES (3, 'Set Current Academic Year');
INSERT INTO sub_modules (module_id, name) VALUES (4, 'Add Course');
INSERT INTO sub_modules (module_id, name) VALUES (4, 'View Course');
INSERT INTO sub_modules (module_id, name) VALUES (4, 'Edit Course');
INSERT INTO sub_modules (module_id, name) VALUES (4, 'Delete Course');
INSERT INTO sub_modules (module_id, name) VALUES (5, 'Add Section');
INSERT INTO sub_modules (module_id, name) VALUES (5, 'View Section');
INSERT INTO sub_modules (module_id, name) VALUES (5, 'Edit Section');
INSERT INTO sub_modules (module_id, name) VALUES (5, 'Delete Section');
INSERT INTO sub_modules (module_id, name) VALUES (6, 'Add Subject');
INSERT INTO sub_modules (module_id, name) VALUES (6, 'View Subject');
INSERT INTO sub_modules (module_id, name) VALUES (6, 'Edit Subject');
INSERT INTO sub_modules (module_id, name) VALUES (6, 'Delete Subject');


-- Table: roles
CREATE TABLE roles (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    description VARCHAR(255),
    institute_id INTEGER NOT NULL DEFAULT 0,
    status INTEGER DEFAULT 1
);
INSERT INTO roles (name, institute_id, status) VALUES ('Super Admin', 0, 1);
INSERT INTO roles (name, institute_id, status) VALUES ('Admin', 0, 1);
INSERT INTO roles (name, institute_id, status) VALUES ('Student', 0, 1);
INSERT INTO roles (name, institute_id, status) VALUES ('Parent', 0, 1);
-- Table: role_permission
CREATE TABLE role_permission (
    id SERIAL PRIMARY KEY,
    role_id INTEGER NOT NULL,
    module_ids VARCHAR(255) NOT NULL,
    sub_module_ids VARCHAR(255) NOT NULL,
    institute_id INTEGER NOT NULL,
    status INTEGER DEFAULT 1,
    created_by INTEGER NOT NULL,
    updated_by INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    UNIQUE(role_id, module_ids, sub_module_ids, institute_id,status)
);
INSERT INTO role_permission (role_id, module_ids, sub_module_ids, institute_id, status, created_by, updated_by) VALUES
(1, '1,2', '1,2,3,4,5,6,7,8', 0, 1, 0, 0);

-- Table: institutes
CREATE TABLE institutes (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) UNIQUE NOT NULL,
    address VARCHAR(255),
    phone_number VARCHAR(20),
    email VARCHAR(255),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    created_by INTEGER,
    updated_by INTEGER,
    module_ids VARCHAR(255),
    type INTEGER DEFAULT 0,
    status INTEGER DEFAULT 1,
    prefix VARCHAR(10),
    logo VARCHAR(255),
    website VARCHAR(255),
    established_year INTEGER

);

--Table: Users
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(255) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    first_name VARCHAR(30),
    middle_name VARCHAR(30),
    last_name VARCHAR(30),
    status SMALLINT DEFAULT 1,
    role INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ,
    last_login TIMESTAMPTZ,
    address TEXT,
    phone_number VARCHAR(20),
    profile_picture VARCHAR(255),
    city INTEGER,
    state INTEGER,
    country INTEGER,
    pincode INTEGER,
    created_by INTEGER,
    updated_by INTEGER,
    aadhaar_number VARCHAR(12),
    pan_number VARCHAR(10),
    institute_id INTEGER NOT NULL,
    dob DATE,
    gender VARCHAR(10),
    blood_group VARCHAR(5),
    caste VARCHAR(50),
    religion VARCHAR(50),
    login_flag SMALLINT DEFAULT 0,
    academic_year INTEGER NOT NULL
);
CREATE TABLE students (
    id SERIAL PRIMARY KEY,
    user_id INT REFERENCES users(id) ON DELETE CASCADE,
    admission_no VARCHAR(50) UNIQUE NOT NULL,
    class_id INT,
    section_id INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    father_name VARCHAR(100),
    father_phone_number VARCHAR(20),
    father_email VARCHAR(255),
    mother_name VARCHAR(100),
    mother_phone_number VARCHAR(20),
    mother_email VARCHAR(255),
    guardian_name VARCHAR(100),
    guardian_phone_number VARCHAR(20),
    guardian_email VARCHAR(255),
    guardian_address TEXT,
    guardian_relation VARCHAR(50),
    rte SMALLINT DEFAULT 0,
    institute_id INT NOT NULL,
    status SMALLINT DEFAULT 1
);
CREATE TABLE parents (
    id SERIAL PRIMARY KEY,
    parent_user_id INT REFERENCES users(id) ON DELETE CASCADE,
    student_user_id INT REFERENCES users(id) ON DELETE CASCADE,
    relation VARCHAR(50) CHECK (relation IN ('father', 'mother', 'guardian')),
    phone VARCHAR(15),
    occupation VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status SMALLINT DEFAULT 1,
    institute_id INT NOT NULL,
    UNIQUE(student_user_id, parent_user_id, status) 
);


-- Table: login_info
CREATE TABLE login_info (
    id SERIAL PRIMARY KEY,
    user_id INTEGER,
    ipaddress VARCHAR(50),
    browser VARCHAR(100),
    device VARCHAR(100),
    token VARCHAR(500),
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    is_active INTEGER DEFAULT 1
);

CREATE TABLE academic_year (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status INTEGER DEFAULT 1,
    institute_id INTEGER NOT NULL,
    created_by INTEGER NOT NULL,
    updated_by INTEGER NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE course (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    created_by INTEGER NOT NULL,
    updated_by INTEGER NOT NULL,
    institute_id INTEGER NOT NULL,
    academic_year INTEGER NOT NULL,
    status INTEGER DEFAULT 1
);

CREATE TABLE section (
    id SERIAL PRIMARY KEY,
    name VARCHAR NOT NULL,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),
    created_by INTEGER NOT NULL,
    updated_by INTEGER NOT NULL,
    institute_id INTEGER NOT NULL,
    academic_year INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    status INTEGER DEFAULT 1,
    capacity INTEGER NOT NULL
);

CREATE TABLE subjects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255),
    subject_type INTEGER NOT NULL,
    institute_id INTEGER NOT NULL,
    academic_year INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    section_id INTEGER NOT NULL,
    created_by INTEGER NOT NULL,
    updated_by INTEGER NOT NULL,
    status INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW()
);

--token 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