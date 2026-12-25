-- Fictional test data
INSERT INTO branches (name, city, address, phone) VALUES
('Central','Bishkek','Chui Ave 100','+996312000001'),
('South','Bishkek','Akhunbaev St 25','+996312000002'),
('Osh','Osh','Lenin St 210','+996322000003');

INSERT INTO subjects (name) VALUES
('Mathematics'),('Informatics'),('Artificial Intelligence'),('Biology'),('Chemistry'),('Physics');

INSERT INTO schools (name, city) VALUES
('School-Lyceum 61','Bishkek'),('School-Gymnasium 29','Bishkek'),
('School 1','Tokmok'),('School 2','Kant'),('School-Gymnasium 4','Osh');

INSERT INTO students (first_name,last_name,grade,school_id,home_city,phone,parent_name,parent_phone) VALUES
('Aibek','Asanov',9,1,'Bishkek','+996555000101','Nurlan Asanov','+996700000101'),
('Aigerim','Toktosunova',10,2,'Bishkek','+996555000102','Gulnara Toktosunova','+996700000102'),
('Daniyar','Sadykov',11,3,'Tokmok','+996555000103','Marat Sadykov','+996700000103'),
('Alina','Kim',8,4,'Kant',NULL,'Elena Kim','+996700000104'),
('Timur','Ibraimov',9,1,'Bishkek','+996555000105','Aida Ibraimova','+996700000105'),
('Nursultan','Bekov',10,5,'Osh','+996555000106','Azamat Bekov','+996700000106'),
('Sofia','Ivanova',11,2,'Bishkek','+996555000107','Olga Ivanova','+996700000107'),
('Bermet','Osmonova',7,5,'Osh',NULL,'Jyldyz Osmonova','+996700000108'),
('Arsen','Mamytov',8,3,'Tokmok','+996555000109','Kanat Mamytov','+996700000109'),
('Diana','Lee',10,1,'Bishkek','+996555000110','Viktor Lee','+996700000110'),
('Ermek','Usupov',11,5,'Osh','+996555000111','Cholpon Usupova','+996700000111'),
('Kamila','Akmatova',9,4,'Kant','+996555000112','Bakyt Akmatov','+996700000112');

INSERT INTO trainers (first_name,last_name,phone) VALUES
('Azat','Kadyrov','+996770000201'),('Meerim','Jumabekova','+996770000202'),
('Ruslan','Petrov','+996770000203'),('Nazgul','Ermekova','+996770000204'),
('Ilya','Sokolov','+996770000205'),('Aizada','Turgunova','+996770000206'),
('Bektur','Alymbekov','+996770000207'),('Anna','Tsoi','+996770000208'),
('Ulan','Sydykov','+996770000209');

INSERT INTO trainer_subjects VALUES
(1,1),(2,1),(3,2),(3,3),(4,4),(5,6),(6,5),(7,2),(8,3),(9,6),(9,1);

INSERT INTO study_groups (name,subject_id,branch_id,level,capacity) VALUES
('MATH-A',1,1,'advanced',12),('MATH-B',1,3,'beginner',15),
('INF-A',2,1,'advanced',12),('INF-B',2,2,'beginner',15),
('AI-A',3,1,'middle',10),('AI-B',3,2,'beginner',10),
('BIO-A',4,2,'middle',15),('BIO-B',4,3,'beginner',15),
('CHEM-A',5,1,'middle',12),('CHEM-B',5,3,'beginner',12),
('PHYS-A',6,2,'advanced',12),('PHYS-B',6,3,'middle',12);

INSERT INTO group_trainers VALUES
(1,1),(1,9),(2,2),(3,3),(3,7),(4,7),(5,8),(5,3),(6,8),(7,4),(8,4),(9,6),(10,6),(11,5),(12,9);

INSERT INTO lessons_schedule (group_id,weekday,start_time,end_time,room) VALUES
(1,1,'15:00','17:00','101'),(1,4,'15:00','17:00','101'),(2,2,'14:00','16:00','1'),
(3,2,'16:00','18:00','102'),(4,3,'15:00','17:00','A'),(5,5,'16:00','18:00','102'),
(6,6,'10:00','12:00','A'),(7,3,'15:00','17:00','B'),(8,4,'14:00','16:00','2'),
(9,6,'10:00','12:00','103'),(10,5,'14:00','16:00','3'),(11,2,'16:00','18:00','B'),
(12,6,'11:00','13:00','1');

INSERT INTO enrollments (student_id,group_id,enrolled_on) VALUES
(1,1,'2026-09-01'),(1,3,'2026-09-01'),(2,3,'2026-09-01'),(2,5,'2026-09-05'),
(3,1,'2026-09-02'),(3,11,'2026-09-02'),(4,7,'2026-09-03'),(4,9,'2026-09-03'),
(5,4,'2026-09-04'),(5,6,'2026-09-04'),(6,2,'2026-09-01'),(6,12,'2026-09-01'),
(7,9,'2026-09-06'),(7,1,'2026-09-06'),(8,2,'2026-09-07'),(8,8,'2026-09-07'),
(9,4,'2026-09-08'),(10,5,'2026-09-08'),(10,3,'2026-09-08'),(11,12,'2026-09-09'),
(11,10,'2026-09-09'),(12,7,'2026-09-10');

INSERT INTO exams (subject_id,title,exam_date,max_score) VALUES
(1,'Autumn level test','2026-10-15',100),(2,'Autumn level test','2026-10-16',100),
(3,'Entry level test','2026-10-20',50),(1,'Winter level test','2026-12-15',100),
(6,'Autumn level test','2026-10-22',60),(4,'Autumn level test','2026-10-23',80);

INSERT INTO exam_results (exam_id,student_id,score) VALUES
(1,1,72),(1,3,88),(1,6,40),(1,7,91),(1,8,35),
(2,1,65),(2,2,80),(2,5,42),(2,9,30),(2,10,77),
(3,2,41),(3,5,20),(3,10,38),
(4,1,84),(4,3,90),(4,6,58),(4,7,89),(4,8,51),
(5,3,50),(5,6,33),(5,11,45),
(6,4,61),(6,8,29),(6,12,70);
