import os
from pathlib import Path

import psycopg
from psycopg.rows import dict_row
from fastapi import FastAPI, Request
from fastapi.responses import FileResponse, JSONResponse
from pydantic import BaseModel, Field

DB_URL = os.getenv("DATABASE_URL", "postgresql://postgres:postgres@localhost:5432/olympiad_center")
app = FastAPI(title="Olympiad Center")


def query(sql, params=()):
    with psycopg.connect(DB_URL, row_factory=dict_row) as con:
        cur = con.execute(sql, params)
        return cur.fetchall() if cur.description else {"changed": cur.rowcount}


@app.exception_handler(psycopg.Error)
def db_error(request: Request, exc: psycopg.Error):
    return JSONResponse({"detail": exc.diag.message_primary or str(exc)}, status_code=400)


class Student(BaseModel):
    first_name: str = Field(min_length=1)
    last_name: str = Field(min_length=1)
    grade: int
    school_id: int
    home_city: str = Field(min_length=1)
    phone: str | None = None
    parent_name: str = Field(min_length=1)
    parent_phone: str = Field(min_length=5)


class Enrollment(BaseModel):
    student_id: int
    group_id: int


class Result(BaseModel):
    exam_id: int
    student_id: int
    score: int


LISTS = {
    "students": """SELECT s.student_id, s.first_name, s.last_name, s.grade, sc.name AS school,
                   s.home_city, s.parent_name, s.parent_phone
                   FROM students s JOIN schools sc USING (school_id) ORDER BY s.last_name""",
    "schools": "SELECT school_id, name, city FROM schools ORDER BY name",
    "groups": """SELECT g.group_id, g.name, sub.name AS subject, b.name AS branch, g.level,
                 g.capacity - COUNT(e.enrollment_id) AS free_seats
                 FROM study_groups g JOIN subjects sub USING (subject_id)
                 JOIN branches b USING (branch_id)
                 LEFT JOIN enrollments e ON e.group_id = g.group_id AND e.left_on IS NULL
                 GROUP BY g.group_id, sub.name, b.name ORDER BY g.name""",
    "enrollments": """SELECT e.enrollment_id, s.first_name, s.last_name, g.name AS group_name,
                      e.enrolled_on FROM enrollments e JOIN students s USING (student_id)
                      JOIN study_groups g USING (group_id) WHERE e.left_on IS NULL
                      ORDER BY g.name, s.last_name""",
    "schedule": """SELECT ls.weekday, to_char(ls.start_time,'HH24:MI') AS start,
                   to_char(ls.end_time,'HH24:MI') AS finish, g.name AS group_name,
                   b.name AS branch, ls.room FROM lessons_schedule ls
                   JOIN study_groups g USING (group_id) JOIN branches b USING (branch_id)
                   ORDER BY ls.weekday, ls.start_time""",
    "exams": """SELECT e.exam_id, sub.name AS subject, e.title, e.exam_date, e.max_score
                FROM exams e JOIN subjects sub USING (subject_id) ORDER BY e.exam_date DESC""",
    "results": "SELECT * FROM v_student_levels ORDER BY exam_date DESC, subject, percent DESC",
}


@app.get("/api/{name}")
def get_list(name: str):
    if name not in LISTS:
        return JSONResponse({"detail": "Not found"}, status_code=404)
    return query(LISTS[name])


@app.post("/api/students")
def add_student(s: Student):
    d = s.model_dump()
    cols = ", ".join(d)
    marks = ", ".join(["%s"] * len(d))
    return query(f"INSERT INTO students ({cols}) VALUES ({marks})", list(d.values()))


@app.post("/api/enrollments")
def enroll(e: Enrollment):
    return query("INSERT INTO enrollments (student_id, group_id) VALUES (%s, %s)",
                 (e.student_id, e.group_id))


@app.post("/api/enrollments/{enrollment_id}/leave")
def leave(enrollment_id: int):
    return query("UPDATE enrollments SET left_on = GREATEST(CURRENT_DATE, enrolled_on) "
                 "WHERE enrollment_id = %s AND left_on IS NULL", (enrollment_id,))


@app.post("/api/results")
def add_result(r: Result):
    return query("""INSERT INTO exam_results (exam_id, student_id, score) VALUES (%s, %s, %s)
                    ON CONFLICT (exam_id, student_id) DO UPDATE SET score = EXCLUDED.score""",
                 (r.exam_id, r.student_id, r.score))


@app.get("/")
def index():
    return FileResponse(Path(__file__).parent.parent / "frontend" / "index.html")
