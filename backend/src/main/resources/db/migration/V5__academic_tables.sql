-- 1. Academic years
CREATE TABLE academic_years (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    year_name VARCHAR(20) NOT NULL UNIQUE,

    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_academic_year_dates
        CHECK (end_date > start_date),

    CONSTRAINT chk_academic_year_current
        CHECK (NOT is_current OR is_active)
);


-- Allow only one current academic year
CREATE UNIQUE INDEX uq_current_academic_year
    ON academic_years(is_current)
    WHERE is_current = TRUE;


-- 2. Student batches
CREATE TABLE batches (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    department_id UUID NOT NULL,

    batch_name VARCHAR(50) NOT NULL,
    admission_year SMALLINT NOT NULL,
    graduation_year SMALLINT NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_batch_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_department_batch
        UNIQUE (department_id, batch_name),

    CONSTRAINT uq_batch_department_identity
        UNIQUE (id, department_id),

    CONSTRAINT chk_batch_years
        CHECK (graduation_year > admission_year)
);


-- 3. Semesters
CREATE TABLE semesters (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    academic_year_id UUID NOT NULL,
    batch_id UUID NOT NULL,

    semester_number SMALLINT NOT NULL,

    start_date DATE NOT NULL,
    end_date DATE NOT NULL,

    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_semester_academic_year
        FOREIGN KEY (academic_year_id)
        REFERENCES academic_years(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_semester_batch
        FOREIGN KEY (batch_id)
        REFERENCES batches(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_batch_semester
        UNIQUE (batch_id, semester_number),

    CONSTRAINT uq_semester_batch_identity
        UNIQUE (id, batch_id),

    CONSTRAINT chk_semester_number
        CHECK (semester_number BETWEEN 1 AND 8),

    CONSTRAINT chk_semester_dates
        CHECK (end_date > start_date),

    CONSTRAINT chk_semester_current
        CHECK (NOT is_current OR is_active)
);


-- Allow one current semester per batch
CREATE UNIQUE INDEX uq_current_batch_semester
    ON semesters(batch_id)
    WHERE is_current = TRUE;


-- 4. Sections
CREATE TABLE sections (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    batch_id UUID NOT NULL,

    section_name VARCHAR(30) NOT NULL,
    maximum_capacity INTEGER,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_section_batch
        FOREIGN KEY (batch_id)
        REFERENCES batches(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_batch_section
        UNIQUE (batch_id, section_name),

    CONSTRAINT uq_section_batch_identity
        UNIQUE (id, batch_id),

    CONSTRAINT chk_section_name
        CHECK (LENGTH(TRIM(section_name)) > 0),

    CONSTRAINT chk_section_capacity
        CHECK (
            maximum_capacity IS NULL
            OR maximum_capacity > 0
        )
);


-- 5. Subjects
CREATE TABLE subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    department_id UUID NOT NULL,

    subject_code VARCHAR(30) NOT NULL,
    subject_name VARCHAR(150) NOT NULL,

    subject_type VARCHAR(20) NOT NULL,
    credits NUMERIC(4,2) NOT NULL DEFAULT 0,

    description TEXT,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_subject_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_department_subject_code
        UNIQUE (department_id, subject_code),

    CONSTRAINT chk_subject_type
        CHECK (
            subject_type IN (
                'THEORY',
                'LAB',
                'PROJECT',
                'SEMINAR',
                'OTHER'
            )
        ),

    CONSTRAINT chk_subject_credits
        CHECK (credits >= 0),

    CONSTRAINT chk_subject_code
        CHECK (LENGTH(TRIM(subject_code)) > 0),

    CONSTRAINT chk_subject_name
        CHECK (LENGTH(TRIM(subject_name)) > 0)
);


-- 6. Classrooms
CREATE TABLE classrooms (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    department_id UUID,

    room_code VARCHAR(30) NOT NULL UNIQUE,
    room_name VARCHAR(100),

    building_name VARCHAR(100),
    floor_number SMALLINT,

    capacity INTEGER NOT NULL,

    room_type VARCHAR(20) NOT NULL DEFAULT 'CLASSROOM',

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_classroom_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_classroom_capacity
        CHECK (capacity > 0),

    CONSTRAINT chk_classroom_code
        CHECK (LENGTH(TRIM(room_code)) > 0),

    CONSTRAINT chk_classroom_type
        CHECK (
            room_type IN (
                'CLASSROOM',
                'LAB',
                'SEMINAR_HALL',
                'AUDITORIUM',
                'OTHER'
            )
        )
);


-- 7. Semester subject allocation
CREATE TABLE semester_subjects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    semester_id UUID NOT NULL,
    subject_id UUID NOT NULL,

    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_semester_subject_semester
        FOREIGN KEY (semester_id)
        REFERENCES semesters(id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_semester_subject_subject
        FOREIGN KEY (subject_id)
        REFERENCES subjects(id)
        ON DELETE RESTRICT,

    CONSTRAINT uq_semester_subject
        UNIQUE (semester_id, subject_id)
);


-- 8. Timetables
CREATE TABLE timetables (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),

    batch_id UUID NOT NULL,
    semester_id UUID NOT NULL,
    section_id UUID NOT NULL,
    subject_id UUID NOT NULL,
    classroom_id UUID NOT NULL,

    day_of_week SMALLINT NOT NULL,

    period_number SMALLINT NOT NULL,

    start_time TIME NOT NULL,
    end_time TIME NOT NULL,

    effective_from DATE NOT NULL,
    effective_until DATE,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_timetable_semester_batch
        FOREIGN KEY (semester_id, batch_id)
        REFERENCES semesters(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_timetable_section_batch
        FOREIGN KEY (section_id, batch_id)
        REFERENCES sections(id, batch_id)
        ON DELETE RESTRICT,

    CONSTRAINT fk_timetable_semester_subject
        FOREIGN KEY (semester_id, subject_id)
        REFERENCES semester_subjects(
            semester_id,
            subject_id
        )
        ON DELETE RESTRICT,

    CONSTRAINT fk_timetable_classroom
        FOREIGN KEY (classroom_id)
        REFERENCES classrooms(id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_timetable_day
        CHECK (day_of_week BETWEEN 1 AND 7),

    CONSTRAINT chk_timetable_period
        CHECK (period_number > 0),

    CONSTRAINT chk_timetable_time
        CHECK (end_time > start_time),

    CONSTRAINT chk_timetable_effective_dates
        CHECK (
            effective_until IS NULL
            OR effective_until >= effective_from
        )
);


-- Indexes

CREATE INDEX idx_batches_department
    ON batches(department_id);

CREATE INDEX idx_semesters_academic_year
    ON semesters(academic_year_id);

CREATE INDEX idx_sections_batch
    ON sections(batch_id);

CREATE INDEX idx_subjects_department
    ON subjects(department_id);

CREATE INDEX idx_classrooms_department
    ON classrooms(department_id);

CREATE INDEX idx_semester_subjects_subject
    ON semester_subjects(subject_id);

CREATE INDEX idx_timetables_batch
    ON timetables(batch_id);

CREATE INDEX idx_timetables_semester
    ON timetables(semester_id);

CREATE INDEX idx_timetables_section_day
    ON timetables(section_id, day_of_week);

CREATE INDEX idx_timetables_classroom_day
    ON timetables(classroom_id, day_of_week);

CREATE INDEX idx_timetables_subject
    ON timetables(subject_id);

CREATE INDEX idx_timetables_active_schedule
    ON timetables(
        section_id,
        semester_id,
        day_of_week,
        start_time
    )
    WHERE is_active = TRUE;