-- 1. Active students of one group with parent phones
SELECT s.first_name, s.last_name, s.parent_name, s.parent_phone
FROM enrollments en
JOIN students s ON s.student_id = en.student_id
JOIN study_groups g ON g.group_id = en.group_id
WHERE g.name = 'MATH-A' AND en.left_on IS NULL
ORDER BY s.last_name;

-- 2. Number of students per subject
SELECT sub.name, COUNT(DISTINCT en.student_id) AS students
FROM subjects sub
LEFT JOIN study_groups g ON g.subject_id = sub.subject_id
LEFT JOIN enrollments en ON en.group_id = g.group_id AND en.left_on IS NULL
GROUP BY sub.name ORDER BY students DESC, sub.name;

-- 3. Students attending more than one subject
SELECT s.first_name, s.last_name, STRING_AGG(sub.name, ', ' ORDER BY sub.name) AS subjects
FROM students s
JOIN enrollments en ON en.student_id = s.student_id AND en.left_on IS NULL
JOIN study_groups g ON g.group_id = en.group_id
JOIN subjects sub ON sub.subject_id = g.subject_id
GROUP BY s.student_id
HAVING COUNT(DISTINCT sub.subject_id) > 1
ORDER BY s.last_name;

-- 4. Students from other cities than the branch they attend
SELECT DISTINCT s.first_name, s.last_name, s.home_city, b.name AS branch, b.city
FROM students s
JOIN enrollments en ON en.student_id = s.student_id AND en.left_on IS NULL
JOIN study_groups g ON g.group_id = en.group_id
JOIN branches b ON b.branch_id = g.branch_id
WHERE s.home_city <> b.city
ORDER BY s.last_name;

-- 5. Free seats in every group
SELECT g.name, b.name AS branch, g.capacity - COUNT(en.enrollment_id) AS free_seats
FROM study_groups g
JOIN branches b ON b.branch_id = g.branch_id
LEFT JOIN enrollments en ON en.group_id = g.group_id AND en.left_on IS NULL
GROUP BY g.group_id, b.name ORDER BY g.name;

-- 6. Trainer workload
SELECT t.first_name, t.last_name, COUNT(gt.group_id) AS group_count
FROM trainers t
LEFT JOIN group_trainers gt ON gt.trainer_id = t.trainer_id
GROUP BY t.trainer_id ORDER BY group_count DESC, t.last_name;

-- 7. Weekly timetable of a branch
SELECT ls.weekday, ls.start_time, ls.end_time, ls.room, g.name
FROM lessons_schedule ls
JOIN study_groups g ON g.group_id = ls.group_id
JOIN branches b ON b.branch_id = g.branch_id
WHERE b.name = 'Central'
ORDER BY ls.weekday, ls.start_time;

-- 8. Ranking in each exam (window function)
SELECT subject, title, first_name, last_name, percent,
       RANK() OVER (PARTITION BY subject, title ORDER BY percent DESC) AS place
FROM v_student_levels
ORDER BY subject, title, place;

-- 9. Latest level of each student in each subject
SELECT DISTINCT ON (student_id, subject)
       first_name, last_name, subject, level, percent, exam_date
FROM v_student_levels
ORDER BY student_id, subject, exam_date DESC;

-- 10. Progress compared with the previous exam (CTE + LAG)
WITH progress AS (
    SELECT first_name, last_name, subject, exam_date,
           percent - LAG(percent) OVER (PARTITION BY student_id, subject ORDER BY exam_date) AS change
    FROM v_student_levels
)
SELECT * FROM progress WHERE change IS NOT NULL ORDER BY change DESC;

-- 11. Students above the average of their exam (correlated subquery)
SELECT v.first_name, v.last_name, v.subject, v.title, v.percent
FROM v_student_levels v
WHERE v.percent > (SELECT AVG(a.percent) FROM v_student_levels a
                   WHERE a.subject = v.subject AND a.exam_date = v.exam_date
                     AND a.title = v.title)
ORDER BY v.subject, v.percent DESC;

-- 12. Schools that send the most students
SELECT sc.name, sc.city, COUNT(*) AS students
FROM schools sc JOIN students s ON s.school_id = sc.school_id
GROUP BY sc.school_id ORDER BY students DESC, sc.name;
