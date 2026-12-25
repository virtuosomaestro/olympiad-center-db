-- Olympiad Preparation Center, PostgreSQL 14+
CREATE TABLE branches (
    branch_id  SERIAL PRIMARY KEY,
    name       VARCHAR(60)  NOT NULL UNIQUE,
    city       VARCHAR(60)  NOT NULL,
    address    VARCHAR(120) NOT NULL,
    phone      VARCHAR(20)  NOT NULL
);

CREATE TABLE subjects (
    subject_id SERIAL PRIMARY KEY,
    name       VARCHAR(40) NOT NULL UNIQUE
);

CREATE TABLE schools (
    school_id  SERIAL PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    city       VARCHAR(60)  NOT NULL,
    UNIQUE (name, city)
);

CREATE TABLE students (
    student_id   SERIAL PRIMARY KEY,
    first_name   VARCHAR(40) NOT NULL,
    last_name    VARCHAR(40) NOT NULL,
    grade        SMALLINT    NOT NULL CHECK (grade BETWEEN 1 AND 11),
    school_id    INT         NOT NULL REFERENCES schools,
    home_city    VARCHAR(60) NOT NULL,
    phone        VARCHAR(20),
    parent_name  VARCHAR(80) NOT NULL,
    parent_phone VARCHAR(20) NOT NULL
);

CREATE TABLE trainers (
    trainer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(40) NOT NULL,
    last_name  VARCHAR(40) NOT NULL,
    phone      VARCHAR(20) NOT NULL UNIQUE
);

-- which subjects a trainer can teach (M:N)
CREATE TABLE trainer_subjects (
    trainer_id INT NOT NULL REFERENCES trainers ON DELETE CASCADE,
    subject_id INT NOT NULL REFERENCES subjects,
    PRIMARY KEY (trainer_id, subject_id)
);

CREATE TABLE study_groups (
    group_id   SERIAL PRIMARY KEY,
    name       VARCHAR(30) NOT NULL UNIQUE,
    subject_id INT NOT NULL REFERENCES subjects,
    branch_id  INT NOT NULL REFERENCES branches,
    level      VARCHAR(12) NOT NULL CHECK (level IN ('beginner','middle','advanced')),
    capacity   SMALLINT NOT NULL DEFAULT 15 CHECK (capacity > 0)
);

CREATE TABLE group_trainers (
    group_id   INT NOT NULL REFERENCES study_groups ON DELETE CASCADE,
    trainer_id INT NOT NULL REFERENCES trainers,
    PRIMARY KEY (group_id, trainer_id)
);

CREATE TABLE lessons_schedule (
    schedule_id SERIAL PRIMARY KEY,
    group_id    INT NOT NULL REFERENCES study_groups ON DELETE CASCADE,
    weekday     SMALLINT NOT NULL CHECK (weekday BETWEEN 1 AND 7),
    start_time  TIME NOT NULL,
    end_time    TIME NOT NULL,
    room        VARCHAR(10) NOT NULL,
    CHECK (end_time > start_time),
    UNIQUE (group_id, weekday, start_time)
);

CREATE TABLE enrollments (
    enrollment_id SERIAL PRIMARY KEY,
    student_id    INT  NOT NULL REFERENCES students ON DELETE CASCADE,
    group_id      INT  NOT NULL REFERENCES study_groups,
    enrolled_on   DATE NOT NULL DEFAULT CURRENT_DATE,
    left_on       DATE CHECK (left_on >= enrolled_on),
    UNIQUE (student_id, group_id, enrolled_on)
);
CREATE UNIQUE INDEX one_active_enrollment
    ON enrollments (student_id, group_id) WHERE left_on IS NULL;
CREATE INDEX idx_enrollments_group ON enrollments (group_id);

-- level assessment exams (not school-style grades)
CREATE TABLE exams (
    exam_id    SERIAL PRIMARY KEY,
    subject_id INT NOT NULL REFERENCES subjects,
    title      VARCHAR(80) NOT NULL,
    exam_date  DATE NOT NULL,
    max_score  SMALLINT NOT NULL CHECK (max_score > 0),
    UNIQUE (subject_id, exam_date, title)
);

CREATE TABLE exam_results (
    exam_id    INT NOT NULL REFERENCES exams ON DELETE CASCADE,
    student_id INT NOT NULL REFERENCES students ON DELETE CASCADE,
    score      SMALLINT NOT NULL CHECK (score >= 0),
    PRIMARY KEY (exam_id, student_id)
);

-- Business rules enforced by triggers
CREATE FUNCTION check_group_trainer() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM study_groups g
                   JOIN trainer_subjects ts ON ts.subject_id = g.subject_id
                   WHERE g.group_id = NEW.group_id AND ts.trainer_id = NEW.trainer_id) THEN
        RAISE EXCEPTION 'Trainer % does not teach the subject of group %', NEW.trainer_id, NEW.group_id;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_group_trainer BEFORE INSERT OR UPDATE ON group_trainers
    FOR EACH ROW EXECUTE FUNCTION check_group_trainer();

CREATE FUNCTION check_capacity() RETURNS trigger LANGUAGE plpgsql AS $$
DECLARE cap INT;
BEGIN
    IF NEW.left_on IS NOT NULL THEN RETURN NEW; END IF;
    -- lock the group so two parallel enrollments cannot take the last seat
    SELECT capacity INTO cap FROM study_groups WHERE group_id = NEW.group_id FOR UPDATE;
    IF (SELECT COUNT(*) FROM enrollments
        WHERE group_id = NEW.group_id AND left_on IS NULL
          AND enrollment_id <> NEW.enrollment_id) >= cap THEN
        RAISE EXCEPTION 'Group % is full', NEW.group_id;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_capacity BEFORE INSERT OR UPDATE ON enrollments
    FOR EACH ROW EXECUTE FUNCTION check_capacity();

CREATE FUNCTION check_score() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.score > (SELECT max_score FROM exams WHERE exam_id = NEW.exam_id) THEN
        RAISE EXCEPTION 'Score % exceeds max score of exam %', NEW.score, NEW.exam_id;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER trg_score BEFORE INSERT OR UPDATE ON exam_results
    FOR EACH ROW EXECUTE FUNCTION check_score();

CREATE VIEW v_student_levels AS
SELECT s.student_id, s.first_name, s.last_name, sub.name AS subject,
       e.title, e.exam_date,
       ROUND(100.0 * r.score / e.max_score, 1) AS percent,
       CASE WHEN r.score >= 0.75 * e.max_score THEN 'advanced'
            WHEN r.score >= 0.45 * e.max_score THEN 'middle'
            ELSE 'beginner' END AS level
FROM exam_results r
JOIN students s   ON s.student_id = r.student_id
JOIN exams e      ON e.exam_id = r.exam_id
JOIN subjects sub ON sub.subject_id = e.subject_id;
