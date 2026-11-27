--
-- PostgreSQL database dump
--

\restrict dsmyiyxqE3bdgsE3tsnDoWQArDVpS69ayjJjpDhabWHfk4YSqNvQZ1zE9QIHEsb

-- Dumped from database version 18.7 (3190d2f)
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: app_user; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.app_user (
    user_id integer NOT NULL,
    given_name text NOT NULL,
    surname text NOT NULL,
    email text NOT NULL,
    affiliation text NOT NULL,
    country text NOT NULL,
    phone_number text NOT NULL
);
ALTER TABLE ONLY public.app_user ALTER COLUMN user_id SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN given_name SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN surname SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN email SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN affiliation SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN country SET (pg_attver=31500568);
ALTER TABLE ONLY public.app_user ALTER COLUMN phone_number SET (pg_attver=31500568);


--
-- Name: conference; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference (
    conference_id integer NOT NULL,
    name text NOT NULL,
    acronym text NOT NULL,
    description text NOT NULL,
    city text NOT NULL,
    country text NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    submission_deadline date NOT NULL,
    review_deadline date NOT NULL,
    CONSTRAINT conference_check CHECK ((end_date >= start_date))
);
ALTER TABLE ONLY public.conference ALTER COLUMN conference_id SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN name SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN acronym SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN description SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN city SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN country SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN start_date SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN end_date SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN submission_deadline SET (pg_attver=31601176);
ALTER TABLE ONLY public.conference ALTER COLUMN review_deadline SET (pg_attver=31601176);


--
-- Name: conference_session; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_session (
    session_id integer NOT NULL,
    conference_id integer NOT NULL,
    title text NOT NULL,
    session_date date NOT NULL,
    start_time time without time zone NOT NULL,
    end_time time without time zone NOT NULL,
    room_label text NOT NULL,
    chair_id integer NOT NULL,
    CONSTRAINT conference_session_check CHECK ((end_time > start_time))
);
ALTER TABLE ONLY public.conference_session ALTER COLUMN session_id SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN conference_id SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN title SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN session_date SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN start_time SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN end_time SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN room_label SET (pg_attver=31709008);
ALTER TABLE ONLY public.conference_session ALTER COLUMN chair_id SET (pg_attver=31709008);


--
-- Name: paper; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paper (
    paper_id integer NOT NULL,
    track_id integer NOT NULL,
    title text NOT NULL,
    abstract text NOT NULL,
    submission_date date NOT NULL,
    status text NOT NULL,
    session_id integer,
    CONSTRAINT paper_status_check CHECK ((status = ANY (ARRAY['submitted'::text, 'under review'::text, 'accepted'::text, 'rejected'::text, 'withdrawn'::text])))
);
ALTER TABLE ONLY public.paper ALTER COLUMN paper_id SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN track_id SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN title SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN abstract SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN submission_date SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN status SET (pg_attver=31750880);
ALTER TABLE ONLY public.paper ALTER COLUMN session_id SET (pg_attver=31750880);


--
-- Name: paper_author; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paper_author (
    paper_id integer NOT NULL,
    author_id integer NOT NULL,
    author_position integer NOT NULL,
    is_corresponding boolean DEFAULT false NOT NULL,
    CONSTRAINT paper_author_author_position_check CHECK ((author_position > 0))
);
ALTER TABLE ONLY public.paper_author ALTER COLUMN paper_id SET (pg_attver=31805144);
ALTER TABLE ONLY public.paper_author ALTER COLUMN author_id SET (pg_attver=31805144);
ALTER TABLE ONLY public.paper_author ALTER COLUMN author_position SET (pg_attver=31805144);
ALTER TABLE ONLY public.paper_author ALTER COLUMN is_corresponding SET (pg_attver=31805144);


--
-- Name: track; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.track (
    track_id integer NOT NULL,
    conference_id integer NOT NULL,
    name text NOT NULL,
    description text NOT NULL,
    research_area text NOT NULL,
    coordinator_id integer NOT NULL
);
ALTER TABLE ONLY public.track ALTER COLUMN track_id SET (pg_attver=31673312);
ALTER TABLE ONLY public.track ALTER COLUMN conference_id SET (pg_attver=31673312);
ALTER TABLE ONLY public.track ALTER COLUMN name SET (pg_attver=31673312);
ALTER TABLE ONLY public.track ALTER COLUMN description SET (pg_attver=31673312);
ALTER TABLE ONLY public.track ALTER COLUMN research_area SET (pg_attver=31673312);
ALTER TABLE ONLY public.track ALTER COLUMN coordinator_id SET (pg_attver=31673312);


--
-- Name: accepted_paper_schedule; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.accepted_paper_schedule AS
 SELECT p.paper_id,
    p.title AS paper_title,
    c.conference_id,
    c.acronym,
    t.name AS track_name,
    s.session_id,
    s.title AS session_title,
    s.session_date,
    s.start_time,
    s.end_time,
    s.room_label,
    ((ch.given_name || ' '::text) || ch.surname) AS chair_name,
    ((ca.given_name || ' '::text) || ca.surname) AS corresponding_author_name,
    ca.email AS corresponding_author_email
   FROM ((((((public.paper p
     JOIN public.conference_session s ON ((s.session_id = p.session_id)))
     JOIN public.conference c ON ((c.conference_id = s.conference_id)))
     JOIN public.track t ON ((t.track_id = p.track_id)))
     JOIN public.app_user ch ON ((ch.user_id = s.chair_id)))
     LEFT JOIN public.paper_author pa ON (((pa.paper_id = p.paper_id) AND pa.is_corresponding)))
     LEFT JOIN public.app_user ca ON ((ca.user_id = pa.author_id)));


--
-- Name: app_user_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.app_user ALTER COLUMN user_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.app_user_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: author; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.author (
    author_id integer NOT NULL,
    orcid text
);
ALTER TABLE ONLY public.author ALTER COLUMN author_id SET (pg_attver=31523936);
ALTER TABLE ONLY public.author ALTER COLUMN orcid SET (pg_attver=31523936);


--
-- Name: author_research_area; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.author_research_area (
    author_id integer NOT NULL,
    area_label text NOT NULL
);
ALTER TABLE ONLY public.author_research_area ALTER COLUMN author_id SET (pg_attver=31542104);
ALTER TABLE ONLY public.author_research_area ALTER COLUMN area_label SET (pg_attver=31542104);


--
-- Name: conference_conference_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.conference ALTER COLUMN conference_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.conference_conference_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: conference_host; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_host (
    conference_id integer NOT NULL,
    host_name text NOT NULL
);
ALTER TABLE ONLY public.conference_host ALTER COLUMN conference_id SET (pg_attver=31627616);
ALTER TABLE ONLY public.conference_host ALTER COLUMN host_name SET (pg_attver=31627616);


--
-- Name: conference_reviewer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_reviewer (
    conference_id integer NOT NULL,
    reviewer_id integer NOT NULL
);
ALTER TABLE ONLY public.conference_reviewer ALTER COLUMN conference_id SET (pg_attver=31647992);
ALTER TABLE ONLY public.conference_reviewer ALTER COLUMN reviewer_id SET (pg_attver=31647992);


--
-- Name: conference_session_session_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.conference_session ALTER COLUMN session_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.conference_session_session_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: paper_keyword; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paper_keyword (
    paper_id integer NOT NULL,
    keyword text NOT NULL
);
ALTER TABLE ONLY public.paper_keyword ALTER COLUMN paper_id SET (pg_attver=31781816);
ALTER TABLE ONLY public.paper_keyword ALTER COLUMN keyword SET (pg_attver=31781816);


--
-- Name: paper_paper_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.paper ALTER COLUMN paper_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.paper_paper_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: paper_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paper_version (
    paper_id integer NOT NULL,
    version_no integer NOT NULL,
    file_location text NOT NULL,
    uploaded_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    change_note text,
    CONSTRAINT paper_version_version_no_check CHECK ((version_no > 0))
);
ALTER TABLE ONLY public.paper_version ALTER COLUMN paper_id SET (pg_attver=31832544);
ALTER TABLE ONLY public.paper_version ALTER COLUMN version_no SET (pg_attver=31832544);
ALTER TABLE ONLY public.paper_version ALTER COLUMN file_location SET (pg_attver=31832544);
ALTER TABLE ONLY public.paper_version ALTER COLUMN uploaded_at SET (pg_attver=31832544);
ALTER TABLE ONLY public.paper_version ALTER COLUMN change_note SET (pg_attver=31832544);


--
-- Name: review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review (
    review_id integer NOT NULL,
    paper_id integer NOT NULL,
    reviewer_id integer NOT NULL,
    overall_score integer NOT NULL,
    recommendation text NOT NULL,
    comments_for_authors text NOT NULL,
    confidential_comments text,
    review_submission_date date NOT NULL,
    CONSTRAINT review_overall_score_check CHECK (((overall_score >= 1) AND (overall_score <= 5))),
    CONSTRAINT review_recommendation_check CHECK ((recommendation = ANY (ARRAY['accept'::text, 'reject'::text])))
);
ALTER TABLE ONLY public.review ALTER COLUMN review_id SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN paper_id SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN reviewer_id SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN overall_score SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN recommendation SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN comments_for_authors SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN confidential_comments SET (pg_attver=31862360);
ALTER TABLE ONLY public.review ALTER COLUMN review_submission_date SET (pg_attver=31862360);


--
-- Name: review_review_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.review ALTER COLUMN review_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.review_review_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: reviewer; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviewer (
    reviewer_id integer NOT NULL,
    years_experience integer NOT NULL,
    CONSTRAINT reviewer_years_experience_check CHECK ((years_experience >= 0))
);
ALTER TABLE ONLY public.reviewer ALTER COLUMN reviewer_id SET (pg_attver=31562368);
ALTER TABLE ONLY public.reviewer ALTER COLUMN years_experience SET (pg_attver=31562368);


--
-- Name: reviewer_expertise; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reviewer_expertise (
    reviewer_id integer NOT NULL,
    area_label text NOT NULL
);
ALTER TABLE ONLY public.reviewer_expertise ALTER COLUMN reviewer_id SET (pg_attver=31577192);
ALTER TABLE ONLY public.reviewer_expertise ALTER COLUMN area_label SET (pg_attver=31577192);


--
-- Name: track_track_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.track ALTER COLUMN track_id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.track_track_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Data for Name: app_user; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.app_user (user_id, given_name, surname, email, affiliation, country, phone_number) FROM stdin;
1	Arman	Armanov	arman.armanov@example.com	Nazarbayev University	Kazakhstan	+77001112233
2	Amina	Aminova	amina.aminova@example.com	KBTU	Kazakhstan	+77002223344
3	Daniyar	Sadykov	daniyar.sadykov@example.com	Nazarbayev University	Kazakhstan	+77003334455
4	Aigerim	Nurlanova	aigerim.nurlanova@example.com	Astana IT University	Kazakhstan	+77004445566
5	Timur	Bekov	timur.bekov@example.com	KBTU	Kazakhstan	+77005556677
6	Laura	Smith	laura.smith@example.com	University of Oxford	United Kingdom	+447700900001
7	John	Keller	john.keller@example.com	TU Berlin	Germany	+4915100000001
8	Sofia	Rossi	sofia.rossi@example.com	Politecnico di Milano	Italy	+393300000001
9	Yerlan	Omarov	yerlan.omarov@example.com	Al-Farabi KazNU	Kazakhstan	+77006667788
10	Mei	Tanaka	mei.tanaka@example.com	University of Tokyo	Japan	+81900000001
11	Nurzhan	Kaliev	nurzhan.kaliev@example.com	Satbayev University	Kazakhstan	+77007778899
12	Olga	Petrova	olga.petrova@example.com	ITMO University	Russia	+79000000001
\.


--
-- Data for Name: author; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.author (author_id, orcid) FROM stdin;
1	0000-0001-1111-0001
2	0000-0002-2222-0002
5	\N
6	0000-0003-3333-0003
8	\N
9	0000-0004-4444-0004
11	\N
\.


--
-- Data for Name: author_research_area; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.author_research_area (author_id, area_label) FROM stdin;
1	Databases
2	Databases
2	Blockchain
5	Databases
5	Query Optimization
6	Machine Learning
8	Query Processing
9	Data Science
11	Machine Learning
11	Data Science
\.


--
-- Data for Name: conference; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conference (conference_id, name, acronym, description, city, country, start_date, end_date, submission_deadline, review_deadline) FROM stdin;
1	International Conference on Data Systems 2026	ICDS 2026	Data systems research	Astana	Kazakhstan	2026-09-14	2026-09-16	2026-05-01	2026-06-15
2	European Symposium on Query Processing 2026	ESQP 2026	Query processing research	Berlin	Germany	2026-10-05	2026-10-07	2026-06-01	2026-07-20
3	Workshop on Educational Technology 2026	WET 2026	Technology for education	Vienna	Austria	2026-11-10	2026-11-11	2026-07-15	2026-08-30
\.


--
-- Data for Name: conference_host; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conference_host (conference_id, host_name) FROM stdin;
1	Nazarbayev University
1	Astana IT University
2	TU Berlin
3	University of Vienna
\.


--
-- Data for Name: conference_reviewer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conference_reviewer (conference_id, reviewer_id) FROM stdin;
1	3
1	4
1	6
1	10
1	12
2	1
2	6
2	7
2	9
2	12
3	3
3	10
\.


--
-- Data for Name: conference_session; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.conference_session (session_id, conference_id, title, session_date, start_time, end_time, room_label, chair_id) FROM stdin;
1	1	Databases I	2026-09-15	09:00:00	10:30:00	Room A	3
2	1	ML Applications	2026-09-15	11:00:00	12:30:00	Room B	6
3	2	Query Processing	2026-10-05	10:00:00	11:30:00	Hall 1	7
4	2	Open Session	2026-10-05	13:00:00	14:00:00	Hall 2	9
\.


--
-- Data for Name: paper; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.paper (paper_id, track_id, title, abstract, submission_date, status, session_id) FROM stdin;
1	1	Indexing Strategies for Relational Databases	We compare B-tree and hash index designs for OLTP workloads.	2026-03-01	accepted	1
2	1	Adaptive Query Optimization	An adaptive optimizer that re-plans queries at runtime.	2026-03-03	accepted	1
3	2	Anomaly Detection in Sensor Streams	We apply Machine Learning methods to detect anomalies in sensor data.	2026-03-05	accepted	\N
4	2	Neural Ranking Models	This paper evaluates machine learning approaches to document ranking.	2026-03-10	under review	\N
5	4	Join Ordering with Learned Cost Models	Learned cost models improve join ordering in query engines.	2026-04-02	accepted	3
6	4	A Survey of Storage Engines	A survey of modern storage engine designs.	2026-04-04	rejected	\N
7	5	Data Cleaning at Scale	Techniques for large scale data cleaning pipelines.	2026-04-10	submitted	\N
8	5	Streaming Analytics Benchmarks	A benchmark suite for stream processing systems.	2026-04-12	under review	\N
9	1	Blockchain Indexes for Auditable Storage	Indexing structures for blockchain based ledgers.	2026-03-07	withdrawn	\N
10	2	Pitfalls of Federated Learning	Common pitfalls of federated MACHINE LEARNING deployments.	2026-03-08	withdrawn	\N
11	5	Graph Database Workloads	Characterizing real world graph database workloads.	2026-04-15	rejected	\N
12	1	Normalization Revisited	Revisiting normal forms in modern schemas.	2026-03-12	rejected	\N
13	5	Caching Draft	A draft on adaptive caching.	2026-04-20	withdrawn	\N
\.


--
-- Data for Name: paper_author; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.paper_author (paper_id, author_id, author_position, is_corresponding) FROM stdin;
1	2	1	t
1	5	2	f
2	5	1	t
2	8	2	f
3	6	1	t
3	11	2	f
4	11	1	t
5	8	1	t
5	9	2	f
6	9	1	t
7	1	1	t
7	6	2	f
8	5	1	t
8	11	2	f
9	2	1	t
9	8	2	f
10	2	1	t
10	6	2	f
11	1	1	t
12	8	1	t
13	11	1	t
13	5	2	f
\.


--
-- Data for Name: paper_keyword; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.paper_keyword (paper_id, keyword) FROM stdin;
1	indexing
1	databases
2	query optimization
3	anomaly detection
3	machine learning
4	ranking
5	join ordering
5	cost models
6	storage engines
7	data cleaning
8	benchmarks
8	streaming
9	blockchain
9	indexing
10	federated learning
11	graph databases
12	normalization
13	caching
\.


--
-- Data for Name: paper_version; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.paper_version (paper_id, version_no, file_location, uploaded_at, change_note) FROM stdin;
1	1	/files/p1_v1.pdf	2026-03-01 10:00:00	\N
1	2	/files/p1_v2.pdf	2026-03-20 11:30:00	Added experiments
1	4	/files/p1_v4.pdf	2026-04-10 09:15:00	Camera ready
2	1	/files/p2_v1.pdf	2026-03-03 12:00:00	\N
2	2	/files/p2_v2.pdf	2026-04-01 14:00:00	Fixed proofs
3	1	/files/p3_v1.pdf	2026-03-05 09:00:00	\N
4	1	/files/p4_v1.pdf	2026-03-10 09:00:00	\N
5	1	/files/p5_v1.pdf	2026-04-02 08:00:00	\N
5	2	/files/p5_v2.pdf	2026-05-02 08:00:00	Addressed reviews
6	1	/files/p6_v1.pdf	2026-04-04 08:00:00	\N
7	1	/files/p7_v1.pdf	2026-04-10 08:00:00	\N
8	1	/files/p8_v1.pdf	2026-04-12 08:00:00	\N
9	1	/files/p9_v1.pdf	2026-03-07 08:00:00	\N
10	1	/files/p10_v1.pdf	2026-03-08 08:00:00	\N
10	2	/files/p10_v2.pdf	2026-03-25 08:00:00	Rewrote intro
11	1	/files/p11_v1.pdf	2026-04-15 08:00:00	\N
12	1	/files/p12_v1.pdf	2026-03-12 08:00:00	\N
13	1	/files/p13_v1.pdf	2026-04-20 08:00:00	\N
\.


--
-- Data for Name: review; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.review (review_id, paper_id, reviewer_id, overall_score, recommendation, comments_for_authors, confidential_comments, review_submission_date) FROM stdin;
1	1	3	4	accept	Solid evaluation.	\N	2026-04-20
2	1	12	5	accept	Excellent paper.	Strong accept	2026-04-21
3	2	12	4	accept	Good idea.	\N	2026-04-22
4	2	6	3	accept	Needs clearer proofs.	\N	2026-04-23
5	3	12	5	accept	Great results.	\N	2026-04-24
6	4	3	2	reject	Weak baselines.	Not convincing	2026-04-25
7	5	7	4	accept	Nice approach.	\N	2026-05-10
8	5	1	5	accept	Very strong.	\N	2026-05-11
9	6	7	2	reject	Too shallow.	\N	2026-05-12
10	6	1	1	reject	No contribution.	\N	2026-05-13
11	10	3	3	reject	Incomplete.	\N	2026-04-26
12	12	6	2	reject	Outdated.	\N	2026-04-27
13	11	9	2	reject	Unclear workloads.	\N	2026-05-14
\.


--
-- Data for Name: reviewer; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reviewer (reviewer_id, years_experience) FROM stdin;
1	6
3	4
4	1
6	8
7	3
9	2
10	6
12	5
\.


--
-- Data for Name: reviewer_expertise; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.reviewer_expertise (reviewer_id, area_label) FROM stdin;
1	Databases
1	Data Mining
3	Databases
3	Query Optimization
4	Machine Learning
6	Machine Learning
6	Databases
7	Databases
7	Query Processing
9	Data Science
10	Education Technology
12	Databases
12	Security
\.


--
-- Data for Name: track; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.track (track_id, conference_id, name, description, research_area, coordinator_id) FROM stdin;
1	1	Data Management	Databases and storage	Databases	3
2	1	Machine Learning Applications	Applied ML	Machine Learning	6
3	1	Security and Privacy	Security of data systems	Security	12
4	2	Query Processing	Query engines	Query Processing	7
5	2	Data Science	Data science methods	Data Science	9
6	3	Education Technology	EdTech	Education Technology	10
\.


--
-- Name: app_user_user_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.app_user_user_id_seq', 12, true);


--
-- Name: conference_conference_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.conference_conference_id_seq', 3, true);


--
-- Name: conference_session_session_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.conference_session_session_id_seq', 4, true);


--
-- Name: paper_paper_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.paper_paper_id_seq', 13, true);


--
-- Name: review_review_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.review_review_id_seq', 13, true);


--
-- Name: track_track_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.track_track_id_seq', 6, true);


--
-- Name: app_user app_user_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_email_key UNIQUE (email);


--
-- Name: app_user app_user_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.app_user
    ADD CONSTRAINT app_user_pkey PRIMARY KEY (user_id);


--
-- Name: author author_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.author
    ADD CONSTRAINT author_pkey PRIMARY KEY (author_id);


--
-- Name: author_research_area author_research_area_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.author_research_area
    ADD CONSTRAINT author_research_area_pkey PRIMARY KEY (author_id, area_label);


--
-- Name: conference_host conference_host_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_host
    ADD CONSTRAINT conference_host_pkey PRIMARY KEY (conference_id, host_name);


--
-- Name: conference conference_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference
    ADD CONSTRAINT conference_pkey PRIMARY KEY (conference_id);


--
-- Name: conference_reviewer conference_reviewer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_reviewer
    ADD CONSTRAINT conference_reviewer_pkey PRIMARY KEY (conference_id, reviewer_id);


--
-- Name: conference_session conference_session_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_session
    ADD CONSTRAINT conference_session_pkey PRIMARY KEY (session_id);


--
-- Name: paper_author paper_author_paper_id_author_position_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_author
    ADD CONSTRAINT paper_author_paper_id_author_position_key UNIQUE (paper_id, author_position);


--
-- Name: paper_author paper_author_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_author
    ADD CONSTRAINT paper_author_pkey PRIMARY KEY (paper_id, author_id);


--
-- Name: paper_keyword paper_keyword_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_keyword
    ADD CONSTRAINT paper_keyword_pkey PRIMARY KEY (paper_id, keyword);


--
-- Name: paper paper_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper
    ADD CONSTRAINT paper_pkey PRIMARY KEY (paper_id);


--
-- Name: paper_version paper_version_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_version
    ADD CONSTRAINT paper_version_pkey PRIMARY KEY (paper_id, version_no);


--
-- Name: review review_paper_id_reviewer_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_paper_id_reviewer_id_key UNIQUE (paper_id, reviewer_id);


--
-- Name: review review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_pkey PRIMARY KEY (review_id);


--
-- Name: reviewer_expertise reviewer_expertise_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviewer_expertise
    ADD CONSTRAINT reviewer_expertise_pkey PRIMARY KEY (reviewer_id, area_label);


--
-- Name: reviewer reviewer_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviewer
    ADD CONSTRAINT reviewer_pkey PRIMARY KEY (reviewer_id);


--
-- Name: track track_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.track
    ADD CONSTRAINT track_pkey PRIMARY KEY (track_id);


--
-- Name: one_corresponding_author; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX one_corresponding_author ON public.paper_author USING btree (paper_id) WHERE is_corresponding;


--
-- Name: author author_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.author
    ADD CONSTRAINT author_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.app_user(user_id) ON DELETE CASCADE;


--
-- Name: author_research_area author_research_area_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.author_research_area
    ADD CONSTRAINT author_research_area_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.author(author_id) ON DELETE CASCADE;


--
-- Name: conference_host conference_host_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_host
    ADD CONSTRAINT conference_host_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conference(conference_id) ON DELETE CASCADE;


--
-- Name: conference_reviewer conference_reviewer_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_reviewer
    ADD CONSTRAINT conference_reviewer_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conference(conference_id) ON DELETE CASCADE;


--
-- Name: conference_reviewer conference_reviewer_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_reviewer
    ADD CONSTRAINT conference_reviewer_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.reviewer(reviewer_id) ON DELETE CASCADE;


--
-- Name: conference_session conference_session_chair_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_session
    ADD CONSTRAINT conference_session_chair_id_fkey FOREIGN KEY (chair_id) REFERENCES public.reviewer(reviewer_id);


--
-- Name: conference_session conference_session_conference_id_chair_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_session
    ADD CONSTRAINT conference_session_conference_id_chair_id_fkey FOREIGN KEY (conference_id, chair_id) REFERENCES public.conference_reviewer(conference_id, reviewer_id);


--
-- Name: conference_session conference_session_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_session
    ADD CONSTRAINT conference_session_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conference(conference_id) ON DELETE CASCADE;


--
-- Name: paper_author paper_author_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_author
    ADD CONSTRAINT paper_author_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.author(author_id);


--
-- Name: paper_author paper_author_paper_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_author
    ADD CONSTRAINT paper_author_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES public.paper(paper_id) ON DELETE CASCADE;


--
-- Name: paper_keyword paper_keyword_paper_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_keyword
    ADD CONSTRAINT paper_keyword_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES public.paper(paper_id) ON DELETE CASCADE;


--
-- Name: paper paper_session_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper
    ADD CONSTRAINT paper_session_id_fkey FOREIGN KEY (session_id) REFERENCES public.conference_session(session_id) ON DELETE SET NULL;


--
-- Name: paper paper_track_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper
    ADD CONSTRAINT paper_track_id_fkey FOREIGN KEY (track_id) REFERENCES public.track(track_id);


--
-- Name: paper_version paper_version_paper_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_version
    ADD CONSTRAINT paper_version_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES public.paper(paper_id) ON DELETE CASCADE;


--
-- Name: review review_paper_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES public.paper(paper_id) ON DELETE CASCADE;


--
-- Name: review review_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.reviewer(reviewer_id);


--
-- Name: reviewer_expertise reviewer_expertise_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviewer_expertise
    ADD CONSTRAINT reviewer_expertise_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.reviewer(reviewer_id) ON DELETE CASCADE;


--
-- Name: reviewer reviewer_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reviewer
    ADD CONSTRAINT reviewer_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.app_user(user_id) ON DELETE CASCADE;


--
-- Name: track track_conference_id_coordinator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.track
    ADD CONSTRAINT track_conference_id_coordinator_id_fkey FOREIGN KEY (conference_id, coordinator_id) REFERENCES public.conference_reviewer(conference_id, reviewer_id);


--
-- Name: track track_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.track
    ADD CONSTRAINT track_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conference(conference_id) ON DELETE CASCADE;


--
-- Name: track track_coordinator_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.track
    ADD CONSTRAINT track_coordinator_id_fkey FOREIGN KEY (coordinator_id) REFERENCES public.reviewer(reviewer_id);


--
-- PostgreSQL database dump complete
--

\unrestrict dsmyiyxqE3bdgsE3tsnDoWQArDVpS69ayjJjpDhabWHfk4YSqNvQZ1zE9QIHEsb

