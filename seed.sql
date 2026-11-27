INSERT INTO app_user (user_id,given_name,surname,email,affiliation,country,phone_number) VALUES
(1,'Arman','Armanov','arman.armanov@example.com','Nazarbayev University','Kazakhstan','+77001112233'),
(2,'Amina','Aminova','amina.aminova@example.com','KBTU','Kazakhstan','+77002223344'),
(3,'Daniyar','Sadykov','daniyar.sadykov@example.com','Nazarbayev University','Kazakhstan','+77003334455'),
(4,'Aigerim','Nurlanova','aigerim.nurlanova@example.com','Astana IT University','Kazakhstan','+77004445566'),
(5,'Timur','Bekov','timur.bekov@example.com','KBTU','Kazakhstan','+77005556677'),
(6,'Laura','Smith','laura.smith@example.com','University of Oxford','United Kingdom','+447700900001'),
(7,'John','Keller','john.keller@example.com','TU Berlin','Germany','+4915100000001'),
(8,'Sofia','Rossi','sofia.rossi@example.com','Politecnico di Milano','Italy','+393300000001'),
(9,'Yerlan','Omarov','yerlan.omarov@example.com','Al-Farabi KazNU','Kazakhstan','+77006667788'),
(10,'Mei','Tanaka','mei.tanaka@example.com','University of Tokyo','Japan','+81900000001'),
(11,'Nurzhan','Kaliev','nurzhan.kaliev@example.com','Satbayev University','Kazakhstan','+77007778899'),
(12,'Olga','Petrova','olga.petrova@example.com','ITMO University','Russia','+79000000001');

INSERT INTO author (author_id,orcid) VALUES
(1,'0000-0001-1111-0001'),(2,'0000-0002-2222-0002'),(5,NULL),(6,'0000-0003-3333-0003'),(8,NULL),(9,'0000-0004-4444-0004'),(11,NULL);
INSERT INTO author_research_area VALUES
(1,'Databases'),(2,'Databases'),(2,'Blockchain'),(5,'Databases'),(5,'Query Optimization'),
(6,'Machine Learning'),(8,'Query Processing'),(9,'Data Science'),(11,'Machine Learning'),(11,'Data Science');

INSERT INTO reviewer (reviewer_id,years_experience) VALUES (1,6),(3,4),(4,1),(6,8),(7,3),(9,2),(10,6),(12,5);
INSERT INTO reviewer_expertise VALUES
(1,'Databases'),(1,'Data Mining'),(3,'Databases'),(3,'Query Optimization'),(4,'Machine Learning'),
(6,'Machine Learning'),(6,'Databases'),(7,'Databases'),(7,'Query Processing'),(9,'Data Science'),
(10,'Education Technology'),(12,'Databases'),(12,'Security');

INSERT INTO conference (conference_id,name,acronym,description,city,country,start_date,end_date,submission_deadline,review_deadline) VALUES
(1,'International Conference on Data Systems 2026','ICDS 2026','Data systems research','Astana','Kazakhstan','2026-09-14','2026-09-16','2026-05-01','2026-06-15'),
(2,'European Symposium on Query Processing 2026','ESQP 2026','Query processing research','Berlin','Germany','2026-10-05','2026-10-07','2026-06-01','2026-07-20'),
(3,'Workshop on Educational Technology 2026','WET 2026','Technology for education','Vienna','Austria','2026-11-10','2026-11-11','2026-07-15','2026-08-30');
INSERT INTO conference_host VALUES
(1,'Nazarbayev University'),(1,'Astana IT University'),(2,'TU Berlin'),(3,'University of Vienna');
INSERT INTO conference_reviewer VALUES
(1,3),(1,4),(1,6),(1,10),(1,12),
(2,1),(2,6),(2,7),(2,9),(2,12),
(3,3),(3,10);

INSERT INTO track (track_id,conference_id,name,description,research_area,coordinator_id) VALUES
(1,1,'Data Management','Databases and storage','Databases',3),
(2,1,'Machine Learning Applications','Applied ML','Machine Learning',6),
(3,1,'Security and Privacy','Security of data systems','Security',12),
(4,2,'Query Processing','Query engines','Query Processing',7),
(5,2,'Data Science','Data science methods','Data Science',9),
(6,3,'Education Technology','EdTech','Education Technology',10);

INSERT INTO conference_session (session_id,conference_id,title,session_date,start_time,end_time,room_label,chair_id) VALUES
(1,1,'Databases I','2026-09-15','09:00','10:30','Room A',3),
(2,1,'ML Applications','2026-09-15','11:00','12:30','Room B',6),
(3,2,'Query Processing','2026-10-05','10:00','11:30','Hall 1',7),
(4,2,'Open Session','2026-10-05','13:00','14:00','Hall 2',9);

INSERT INTO paper (paper_id,track_id,title,abstract,submission_date,status,session_id) VALUES
(1,1,'Indexing Strategies for Relational Databases','We compare B-tree and hash index designs for OLTP workloads.','2026-03-01','accepted',1),
(2,1,'Adaptive Query Optimization','An adaptive optimizer that re-plans queries at runtime.','2026-03-03','accepted',1),
(3,2,'Anomaly Detection in Sensor Streams','We apply Machine Learning methods to detect anomalies in sensor data.','2026-03-05','accepted',NULL),
(4,2,'Neural Ranking Models','This paper evaluates machine learning approaches to document ranking.','2026-03-10','under review',NULL),
(5,4,'Join Ordering with Learned Cost Models','Learned cost models improve join ordering in query engines.','2026-04-02','accepted',3),
(6,4,'A Survey of Storage Engines','A survey of modern storage engine designs.','2026-04-04','rejected',NULL),
(7,5,'Data Cleaning at Scale','Techniques for large scale data cleaning pipelines.','2026-04-10','submitted',NULL),
(8,5,'Streaming Analytics Benchmarks','A benchmark suite for stream processing systems.','2026-04-12','under review',NULL),
(9,1,'Blockchain Indexes for Auditable Storage','Indexing structures for blockchain based ledgers.','2026-03-07','withdrawn',NULL),
(10,2,'Pitfalls of Federated Learning','Common pitfalls of federated MACHINE LEARNING deployments.','2026-03-08','withdrawn',NULL),
(11,5,'Graph Database Workloads','Characterizing real world graph database workloads.','2026-04-15','rejected',NULL),
(12,1,'Normalization Revisited','Revisiting normal forms in modern schemas.','2026-03-12','rejected',NULL),
(13,5,'Caching Draft','A draft on adaptive caching.','2026-04-20','withdrawn',NULL);

INSERT INTO paper_keyword VALUES
(1,'indexing'),(1,'databases'),(2,'query optimization'),(3,'anomaly detection'),(3,'machine learning'),
(4,'ranking'),(5,'join ordering'),(5,'cost models'),(6,'storage engines'),(7,'data cleaning'),
(8,'benchmarks'),(8,'streaming'),(9,'blockchain'),(9,'indexing'),(10,'federated learning'),
(11,'graph databases'),(12,'normalization'),(13,'caching');

INSERT INTO paper_author (paper_id,author_id,author_position,is_corresponding) VALUES
(1,2,1,TRUE),(1,5,2,FALSE),(2,5,1,TRUE),(2,8,2,FALSE),(3,6,1,TRUE),(3,11,2,FALSE),
(4,11,1,TRUE),(5,8,1,TRUE),(5,9,2,FALSE),(6,9,1,TRUE),(7,1,1,TRUE),(7,6,2,FALSE),
(8,5,1,TRUE),(8,11,2,FALSE),(9,2,1,TRUE),(9,8,2,FALSE),(10,2,1,TRUE),(10,6,2,FALSE),
(11,1,1,TRUE),(12,8,1,TRUE),(13,11,1,TRUE),(13,5,2,FALSE);

INSERT INTO paper_version (paper_id,version_no,file_location,uploaded_at,change_note) VALUES
(1,1,'/files/p1_v1.pdf','2026-03-01 10:00:00',NULL),
(1,2,'/files/p1_v2.pdf','2026-03-20 11:30:00','Added experiments'),
(1,4,'/files/p1_v4.pdf','2026-04-10 09:15:00','Camera ready'),
(2,1,'/files/p2_v1.pdf','2026-03-03 12:00:00',NULL),
(2,2,'/files/p2_v2.pdf','2026-04-01 14:00:00','Fixed proofs'),
(3,1,'/files/p3_v1.pdf','2026-03-05 09:00:00',NULL),
(4,1,'/files/p4_v1.pdf','2026-03-10 09:00:00',NULL),
(5,1,'/files/p5_v1.pdf','2026-04-02 08:00:00',NULL),
(5,2,'/files/p5_v2.pdf','2026-05-02 08:00:00','Addressed reviews'),
(6,1,'/files/p6_v1.pdf','2026-04-04 08:00:00',NULL),
(7,1,'/files/p7_v1.pdf','2026-04-10 08:00:00',NULL),
(8,1,'/files/p8_v1.pdf','2026-04-12 08:00:00',NULL),
(9,1,'/files/p9_v1.pdf','2026-03-07 08:00:00',NULL),
(10,1,'/files/p10_v1.pdf','2026-03-08 08:00:00',NULL),
(10,2,'/files/p10_v2.pdf','2026-03-25 08:00:00','Rewrote intro'),
(11,1,'/files/p11_v1.pdf','2026-04-15 08:00:00',NULL),
(12,1,'/files/p12_v1.pdf','2026-03-12 08:00:00',NULL),
(13,1,'/files/p13_v1.pdf','2026-04-20 08:00:00',NULL);

INSERT INTO review (review_id,paper_id,reviewer_id,overall_score,recommendation,comments_for_authors,confidential_comments,review_submission_date) VALUES
(1,1,3,4,'accept','Solid evaluation.',NULL,'2026-04-20'),
(2,1,12,5,'accept','Excellent paper.','Strong accept','2026-04-21'),
(3,2,12,4,'accept','Good idea.',NULL,'2026-04-22'),
(4,2,6,3,'accept','Needs clearer proofs.',NULL,'2026-04-23'),
(5,3,12,5,'accept','Great results.',NULL,'2026-04-24'),
(6,4,3,2,'reject','Weak baselines.','Not convincing','2026-04-25'),
(7,5,7,4,'accept','Nice approach.',NULL,'2026-05-10'),
(8,5,1,5,'accept','Very strong.',NULL,'2026-05-11'),
(9,6,7,2,'reject','Too shallow.',NULL,'2026-05-12'),
(10,6,1,1,'reject','No contribution.',NULL,'2026-05-13'),
(11,10,3,3,'reject','Incomplete.',NULL,'2026-04-26'),
(12,12,6,2,'reject','Outdated.',NULL,'2026-04-27'),
(13,11,9,2,'reject','Unclear workloads.',NULL,'2026-05-14');

SELECT setval(pg_get_serial_sequence('app_user','user_id'), (SELECT MAX(user_id) FROM app_user));
SELECT setval(pg_get_serial_sequence('conference','conference_id'), (SELECT MAX(conference_id) FROM conference));
SELECT setval(pg_get_serial_sequence('track','track_id'), (SELECT MAX(track_id) FROM track));
SELECT setval(pg_get_serial_sequence('conference_session','session_id'), (SELECT MAX(session_id) FROM conference_session));
SELECT setval(pg_get_serial_sequence('paper','paper_id'), (SELECT MAX(paper_id) FROM paper));
SELECT setval(pg_get_serial_sequence('review','review_id'), (SELECT MAX(review_id) FROM review));
