-- =============================================================================
-- ClassHive Database Schema — Fresh Install (Optimized for Multi-Tenant ERP)
-- =============================================================================
-- Run this on a NEW empty database.
-- Correct table order: no forward FK references.
-- =============================================================================


-- ---------------------------------------------------------------------------
-- EXTENSIONS
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "pgcrypto";


-- ---------------------------------------------------------------------------
-- Table: modules
-- ---------------------------------------------------------------------------
CREATE TABLE modules (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL
);

INSERT INTO modules (name) VALUES
    ('Institute Management'),
    ('Role Management'),
    ('Academic Year'),
    ('School Course'),
    ('Section'),
    ('Subject');


-- ---------------------------------------------------------------------------
-- Table: sub_modules
-- ---------------------------------------------------------------------------
CREATE TABLE sub_modules (
    id        SERIAL PRIMARY KEY,
    module_id INTEGER NOT NULL REFERENCES modules(id) ON DELETE CASCADE,
    name      VARCHAR(100) UNIQUE NOT NULL
);

CREATE INDEX idx_sub_modules_module_id ON sub_modules(module_id);

INSERT INTO sub_modules (module_id, name) VALUES
    (1, 'Add Institute'),
    (1, 'View Institute'),
    (1, 'Edit Institute'),
    (1, 'Delete Institute'),
    (2, 'Add Role'),
    (2, 'View Role'),
    (2, 'Edit Role'),
    (2, 'Delete Role'),
    (3, 'Add Academic Year'),
    (3, 'View Academic Year'),
    (3, 'Edit Academic Year'),
    (3, 'Delete Academic Year'),
    (3, 'Set Current Academic Year'),
    (4, 'Add Course'),
    (4, 'View Course'),
    (4, 'Edit Course'),
    (4, 'Delete Course'),
    (5, 'Add Section'),
    (5, 'View Section'),
    (5, 'Edit Section'),
    (5, 'Delete Section'),
    (6, 'Add Subject'),
    (6, 'View Subject'),
    (6, 'Edit Subject'),
    (6, 'Delete Subject');


-- ---------------------------------------------------------------------------
-- Table: roles
-- institute_id = 0 → system/global roles (Super Admin, Admin, etc.)
-- ---------------------------------------------------------------------------
CREATE TABLE roles (
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    description  VARCHAR(255),
    institute_id INTEGER      NOT NULL DEFAULT 0,
    status       SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by   INTEGER      NOT NULL DEFAULT 0,
    updated_by   INTEGER      NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_roles_institute_status ON roles(institute_id, status);

INSERT INTO roles (name, institute_id, status, created_by, updated_by) VALUES
    ('Super Admin', 0, 1, 0, 0),
    ('Admin',       0, 1, 0, 0),
    ('Student',     0, 1, 0, 0),
    ('Parent',      0, 1, 0, 0);


-- ---------------------------------------------------------------------------
-- Table: institutes
-- id=0 is the reserved System institute for Super Admin users.
-- ---------------------------------------------------------------------------
CREATE TABLE institutes (
    id               SERIAL PRIMARY KEY,
    name             VARCHAR(255) UNIQUE NOT NULL,
    address          VARCHAR(255),
    phone_number     VARCHAR(20),
    email            VARCHAR(255),
    type             SMALLINT     NOT NULL DEFAULT 0 CHECK (type IN (0, 1)),
    prefix           VARCHAR(10),
    logo             VARCHAR(255),
    website          VARCHAR(255),
    established_year INTEGER,
    status           SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by       INTEGER      NOT NULL DEFAULT 0,
    updated_by       INTEGER      NOT NULL DEFAULT 0,
    created_at       TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_institutes_status ON institutes(status);

-- Reserved system institute (id=0) — required for FK from users (Super Admin)
INSERT INTO institutes (id, name, status, created_by, updated_by)
VALUES (0, 'System', 1, 0, 0);

-- Reset the sequence so the next real institute starts at 1
SELECT setval('institutes_id_seq', 1, false);


-- ---------------------------------------------------------------------------
-- Table: institute_modules  (replaces comma-string institute.module_ids)
-- ---------------------------------------------------------------------------
CREATE TABLE institute_modules (
    institute_id INTEGER NOT NULL REFERENCES institutes(id) ON DELETE CASCADE,
    module_id    INTEGER NOT NULL REFERENCES modules(id)    ON DELETE CASCADE,
    PRIMARY KEY (institute_id, module_id)
);

CREATE INDEX idx_institute_modules_institute ON institute_modules(institute_id);
CREATE INDEX idx_institute_modules_module    ON institute_modules(module_id);


-- ---------------------------------------------------------------------------
-- Table: role_sub_module_permission
-- ---------------------------------------------------------------------------
CREATE TABLE role_sub_module_permission (
    id            SERIAL PRIMARY KEY,
    role_id       INTEGER  NOT NULL REFERENCES roles(id)       ON DELETE CASCADE,
    sub_module_id INTEGER  NOT NULL REFERENCES sub_modules(id) ON DELETE CASCADE,
    institute_id  INTEGER  NOT NULL,
    created_by    INTEGER  NOT NULL DEFAULT 0,
    updated_by    INTEGER  NOT NULL DEFAULT 0,
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    UNIQUE (role_id, sub_module_id, institute_id)
);

CREATE INDEX idx_role_perm_role_institute ON role_sub_module_permission(role_id, institute_id);
CREATE INDEX idx_role_perm_sub_module     ON role_sub_module_permission(sub_module_id);

-- Super Admin (role_id=1) gets all sub-modules at system level (institute_id=0)
INSERT INTO role_sub_module_permission (role_id, sub_module_id, institute_id, created_by, updated_by)
SELECT 1, id, 0, 0, 0 FROM sub_modules;


-- ---------------------------------------------------------------------------
-- Table: users
-- Email unique PER institute (not globally).
-- institute_id=0 → system users (Super Admin).
-- ---------------------------------------------------------------------------
CREATE TABLE users (
    id              SERIAL PRIMARY KEY,
    username        VARCHAR(255) NOT NULL,
    email           VARCHAR(255) NOT NULL,
    password        VARCHAR(255) NOT NULL,
    first_name      VARCHAR(30),
    middle_name     VARCHAR(30),
    last_name       VARCHAR(30),
    role            INTEGER      NOT NULL REFERENCES roles(id),
    last_login      TIMESTAMPTZ,
    address         TEXT,
    phone_number    VARCHAR(20),
    profile_picture VARCHAR(255),
    city            INTEGER,
    state           INTEGER,
    country         INTEGER,
    pincode         INTEGER,
    aadhaar_number  VARCHAR(12),
    pan_number      VARCHAR(10),
    dob             DATE,
    gender          VARCHAR(10)  CHECK (gender IN ('male', 'female', 'other', NULL)),
    blood_group     VARCHAR(5),
    caste           VARCHAR(50),
    religion        VARCHAR(50),
    login_flag      SMALLINT     NOT NULL DEFAULT 0 CHECK (login_flag IN (0, 1)),
    academic_year   INTEGER      NOT NULL DEFAULT 0,
    institute_id    INTEGER      NOT NULL REFERENCES institutes(id),
    status          SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by      INTEGER      NOT NULL DEFAULT 0,
    updated_by      INTEGER      NOT NULL DEFAULT 0,
    created_at      TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMPTZ,
    UNIQUE (email, institute_id),
    UNIQUE (username, institute_id)
);

CREATE INDEX idx_users_institute_status ON users(institute_id, status);
CREATE INDEX idx_users_role             ON users(role, institute_id);
CREATE INDEX idx_users_academic_year    ON users(academic_year, institute_id);
CREATE INDEX idx_users_active           ON users(institute_id) WHERE status = 1;

-- Seed Super Admin (institute_id=0 → System institute)
-- ⚠️  Replace the password hash below before going live.
--    Generate with: python3 -c "from passlib.hash import bcrypt; print(bcrypt.hash('YourPassword'))"
INSERT INTO users (username, email, password, first_name, last_name, role, institute_id, academic_year, status, login_flag, created_by, updated_by)
VALUES ('superadmin', 'superadmin@classhive.com', '$2b$12$kQ5SIufEpkBvaqPsSGoK6ee/HRwXccDG0Gmy9ki4TghFvkYWmf7Xi', 'Super', 'Admin', 1, 0, 0, 1, 1, 0, 0);


-- ---------------------------------------------------------------------------
-- Table: login_info
-- ---------------------------------------------------------------------------
CREATE TABLE login_info (
    id         SERIAL PRIMARY KEY,
    user_id    INTEGER   NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    ipaddress  VARCHAR(50),
    browser    VARCHAR(100),
    device     VARCHAR(100),
    token      VARCHAR(500),
    is_active  SMALLINT  NOT NULL DEFAULT 1 CHECK (is_active IN (0, 1)),
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_login_info_user_active ON login_info(user_id, is_active);


-- ---------------------------------------------------------------------------
-- Table: academic_year
-- ---------------------------------------------------------------------------
CREATE TABLE academic_year (
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(20)  NOT NULL,
    start_date   DATE         NOT NULL,
    end_date     DATE         NOT NULL,
    institute_id INTEGER      NOT NULL REFERENCES institutes(id) ON DELETE CASCADE,
    status       SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1, 2)),
    created_by   INTEGER      NOT NULL DEFAULT 0,
    updated_by   INTEGER      NOT NULL DEFAULT 0,
    created_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at   TIMESTAMP    NOT NULL DEFAULT NOW(),
    UNIQUE (name, institute_id),
    CHECK (end_date > start_date)
);

CREATE INDEX idx_academic_year_institute_status ON academic_year(institute_id, status);
CREATE INDEX idx_academic_year_active           ON academic_year(institute_id) WHERE status = 1;


-- ---------------------------------------------------------------------------
-- Table: course  (a class/grade, e.g. "Class 10")
-- MUST come before section and students.
-- ---------------------------------------------------------------------------
CREATE TABLE course (
    id            SERIAL  PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    institute_id  INTEGER      NOT NULL REFERENCES institutes(id)    ON DELETE CASCADE,
    academic_year INTEGER      NOT NULL REFERENCES academic_year(id) ON DELETE CASCADE,
    status        SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by    INTEGER      NOT NULL DEFAULT 0,
    updated_by    INTEGER      NOT NULL DEFAULT 0,
    created_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    UNIQUE (name, institute_id, academic_year)
);

CREATE INDEX idx_course_institute_ay_status ON course(institute_id, academic_year, status);
CREATE INDEX idx_course_active              ON course(institute_id, academic_year) WHERE status = 1;


-- ---------------------------------------------------------------------------
-- Table: section  (a division within a course, e.g. "Section A")
-- MUST come before students.
-- ---------------------------------------------------------------------------
CREATE TABLE section (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(50)  NOT NULL,
    course_id     INTEGER      NOT NULL REFERENCES course(id)        ON DELETE CASCADE,
    capacity      INTEGER      NOT NULL CHECK (capacity > 0),
    institute_id  INTEGER      NOT NULL REFERENCES institutes(id)    ON DELETE CASCADE,
    academic_year INTEGER      NOT NULL REFERENCES academic_year(id) ON DELETE CASCADE,
    status        SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1, 2)),
    created_by    INTEGER      NOT NULL DEFAULT 0,
    updated_by    INTEGER      NOT NULL DEFAULT 0,
    created_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    UNIQUE (name, course_id, academic_year)
);

CREATE INDEX idx_section_course_ay    ON section(course_id, academic_year, status);
CREATE INDEX idx_section_institute_ay ON section(institute_id, academic_year, status);
CREATE INDEX idx_section_active       ON section(course_id, academic_year) WHERE status = 1;


-- ---------------------------------------------------------------------------
-- Table: students
-- Now comes AFTER course and section — FK references resolve correctly.
-- ---------------------------------------------------------------------------
CREATE TABLE students (
    id                    SERIAL PRIMARY KEY,
    user_id               INTEGER NOT NULL REFERENCES users(id)    ON DELETE CASCADE,
    admission_no          VARCHAR(50) NOT NULL,
    class_id              INTEGER     REFERENCES course(id)        ON DELETE SET NULL,
    section_id            INTEGER     REFERENCES section(id)       ON DELETE SET NULL,
    father_name           VARCHAR(100),
    father_phone_number   VARCHAR(20),
    father_email          VARCHAR(255),
    mother_name           VARCHAR(100),
    mother_phone_number   VARCHAR(20),
    mother_email          VARCHAR(255),
    guardian_name         VARCHAR(100),
    guardian_phone_number VARCHAR(20),
    guardian_email        VARCHAR(255),
    guardian_address      TEXT,
    guardian_relation     VARCHAR(50),
    rte                   SMALLINT    NOT NULL DEFAULT 0 CHECK (rte IN (0, 1)),
    institute_id          INTEGER     NOT NULL REFERENCES institutes(id),
    status                SMALLINT    NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by            INTEGER     NOT NULL DEFAULT 0,
    updated_by            INTEGER     NOT NULL DEFAULT 0,
    created_at            TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at            TIMESTAMP,
    UNIQUE (admission_no, institute_id)
);

CREATE INDEX idx_students_institute_status ON students(institute_id, status);
CREATE INDEX idx_students_class_section    ON students(class_id, section_id, institute_id);
CREATE INDEX idx_students_active           ON students(institute_id, class_id) WHERE status = 1;


-- ---------------------------------------------------------------------------
-- Table: parents
-- ---------------------------------------------------------------------------
CREATE TABLE parents (
    id               SERIAL PRIMARY KEY,
    parent_user_id   INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    student_user_id  INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    relation         VARCHAR(50) NOT NULL CHECK (relation IN ('father', 'mother', 'guardian')),
    phone            VARCHAR(15),
    occupation       VARCHAR(100),
    institute_id     INTEGER NOT NULL REFERENCES institutes(id),
    status           SMALLINT NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by       INTEGER NOT NULL DEFAULT 0,
    updated_by       INTEGER NOT NULL DEFAULT 0,
    created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at       TIMESTAMP,
    UNIQUE (student_user_id, parent_user_id)
);

CREATE INDEX idx_parents_student_institute ON parents(student_user_id, institute_id);
CREATE INDEX idx_parents_parent_institute  ON parents(parent_user_id, institute_id);


-- ---------------------------------------------------------------------------
-- Table: subjects
-- section_id=0 → course-wide (all sections within the course)
-- ---------------------------------------------------------------------------
CREATE TABLE subjects (
    id            SERIAL PRIMARY KEY,
    name          VARCHAR(255) NOT NULL,
    code          VARCHAR(50),
    subject_type  SMALLINT     NOT NULL CHECK (subject_type IN (0, 1, 2, 3)),
    course_id     INTEGER      NOT NULL REFERENCES course(id)        ON DELETE CASCADE,
    section_id    INTEGER      NOT NULL DEFAULT 0,
    institute_id  INTEGER      NOT NULL REFERENCES institutes(id)    ON DELETE CASCADE,
    academic_year INTEGER      NOT NULL REFERENCES academic_year(id) ON DELETE CASCADE,
    status        SMALLINT     NOT NULL DEFAULT 1 CHECK (status IN (0, 1)),
    created_by    INTEGER      NOT NULL DEFAULT 0,
    updated_by    INTEGER      NOT NULL DEFAULT 0,
    created_at    TIMESTAMP    NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_subjects_course_section ON subjects(course_id, section_id, academic_year);
CREATE INDEX idx_subjects_institute_ay   ON subjects(institute_id, academic_year, status);
CREATE INDEX idx_subjects_active         ON subjects(course_id, academic_year) WHERE status = 1;


-- =============================================================================
-- SETUP COMPLETE.
-- What to do next:
--   1. Generate a bcrypt hash for the superadmin password and UPDATE users
--      where username = 'superadmin'.
--      Example: UPDATE users SET password = '$2b$12$...' WHERE username = 'superadmin';
--   2. Set DATABASE_URL, SECRET_KEY in your .env file.
--   3. Run: uvicorn main:app --reload
-- =============================================================================