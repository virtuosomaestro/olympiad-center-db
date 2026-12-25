# Database for Educational Center of Preparation for Olympiads

Database course project (PostgreSQL).

## About
The center prepares school students for olympiads in six subjects: Mathematics, Informatics,
Artificial Intelligence, Biology, Chemistry and Physics. It has several branches, and students
come from different schools and cities.

## Business rules
- Each subject has several groups; each group belongs to one branch.
- A group can have several trainers, and a trainer can lead several groups.
- A trainer can only be assigned to a group of a subject they teach (trigger).
- A student can attend several subjects and groups.
- A group cannot exceed its capacity (trigger).
- A parent's name and phone are required for every student.
- There are no lesson grades. Periodic exams only assess the student's level.
- An exam score cannot exceed the maximum score (trigger).

## ER diagram
```mermaid
erDiagram
    branches ||--o{ study_groups : hosts
    subjects ||--o{ study_groups : has
    subjects ||--o{ exams : has
    subjects ||--o{ trainer_subjects : "taught by"
    trainers ||--o{ trainer_subjects : teaches
    trainers ||--o{ group_trainers : leads
    study_groups ||--o{ group_trainers : "led by"
    study_groups ||--o{ lessons_schedule : scheduled
    study_groups ||--o{ enrollments : includes
    students ||--o{ enrollments : makes
    schools ||--o{ students : sends
    students ||--o{ exam_results : receives
    exams ||--o{ exam_results : produces
```

## Tables
| Table | Purpose |
|---|---|
| branches | Center branches |
| subjects | The six subjects |
| schools | Schools students come from |
| students | Students and parent contacts |
| trainers | Trainers |
| trainer_subjects | Which subjects each trainer teaches |
| study_groups | Groups: subject, branch, level, capacity |
| group_trainers | Trainers of each group |
| lessons_schedule | Weekly timetable |
| enrollments | Membership history (`left_on` is empty while active) |
| exams | Level assessment exams |
| exam_results | Scores per student and exam |

The view `v_student_levels` turns scores into levels: 75% and above is advanced,
45% and above is middle, otherwise beginner.

## Normalization
The schema is in 3NF: every attribute is atomic, non-key attributes depend on the whole key,
and there are no transitive dependencies. Many-to-many relations use junction tables.
Levels and free seats are calculated, not stored.

## Run
```
createdb olympiad_center
psql -d olympiad_center -v ON_ERROR_STOP=1 -f database/schema.sql
psql -d olympiad_center -v ON_ERROR_STOP=1 -f database/seed.sql
psql -d olympiad_center -f database/queries.sql
```
All people and phone numbers in the test data are fictional.

## Web application
FastAPI backend and an HTML/JavaScript frontend: students, groups with free seats,
enrollment, weekly schedule, exams and results. It has no login, so run it only on your own computer.

Create the database first (see Run), then on Windows PowerShell:
```
pip install -r backend/requirements.txt
$env:DATABASE_URL="postgresql://postgres:YOUR_PASSWORD@localhost:5432/olympiad_center"
python -m uvicorn app:app --app-dir backend --reload
```
On macOS/Linux use `export DATABASE_URL="..."`. Open http://127.0.0.1:8000
