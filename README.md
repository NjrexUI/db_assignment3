# CSCI 341 Assignment 3 – Research Conference & Paper Review System

## Software
PostgreSQL 18 (Neon cloud for deployment), Python 3.11+, Flask 3.1, SQLAlchemy 2.0, psycopg2-binary 2.9, gunicorn.

## Files
- `schema.sql` – tables, constraints, view `accepted_paper_schedule`
- `seed.sql` – sample data (+ identity sequence resync)
- `db.py` – engine (`DATABASE_URL` env var); `python db.py` drops/recreates/seeds everything
- `part2.py` – Part 2 tasks 1–8 through SQLAlchemy
- `app.py` – Flask web app (Part 3)
- `dump.sql` – pg_dump export of schema + data + view
- `requirements.txt`, `Procfile`

## Database restoration
```
pip install -r requirements.txt
export DATABASE_URL="postgresql://USER:PASS@HOST/DB?sslmode=require"   # Windows: set DATABASE_URL=...
python db.py            # or: psql "$DATABASE_URL" -f dump.sql
```
`python db.py` (or running `part2.py`) always restores the original seed dataset.

## Running
- Queries: `python part2.py | tee part2_output.txt` (tasks labelled 1…8; each mutation runs in a transaction that is **rolled back**, so each task sees the original seed).
- Web app: `python app.py` (local) or `gunicorn app:app` (deployed).

### Query parameter values
3.1 email `arman.armanov@example.com`, phone `+77773414141`; 3.2 city `Astana` (+7 days) else +3;
4.1 email `amina.aminova@example.com`, status `withdrawn`; 4.2 city `Astana`;
5.1 status `accepted`; 5.2 phrase `machine learning`; 5.3 paper_id `1`; 5.4 conference_id `1`, area `Databases`, min years `3`.

## Schema (PK / FK)
APP_USER(**user_id**, given_name, surname, email UNIQUE, affiliation, country, phone_number)
AUTHOR(**author_id**→APP_USER, orcid NULL) · AUTHOR_RESEARCH_AREA(**author_id**→AUTHOR, **area_label**)
REVIEWER(**reviewer_id**→APP_USER, years_experience ≥0) · REVIEWER_EXPERTISE(**reviewer_id**→REVIEWER, **area_label**)
CONFERENCE(**conference_id**, …, CHECK end_date ≥ start_date) · CONFERENCE_HOST(**conference_id**→CONFERENCE, **host_name**)
CONFERENCE_REVIEWER(**conference_id**→CONFERENCE, **reviewer_id**→REVIEWER)
TRACK(**track_id**, conference_id→CONFERENCE, name, description, research_area, coordinator_id→REVIEWER; composite FK (conference_id, coordinator_id)→CONFERENCE_REVIEWER)
CONFERENCE_SESSION(**session_id**, conference_id→CONFERENCE, title, session_date, start_time, end_time CHECK > start_time, room_label, chair_id→REVIEWER; composite FK (conference_id, chair_id)→CONFERENCE_REVIEWER)
PAPER(**paper_id**, track_id→TRACK, title, abstract, submission_date, status CHECK, session_id→CONFERENCE_SESSION NULL)
PAPER_KEYWORD(**paper_id**→PAPER, **keyword**) · PAPER_AUTHOR(**paper_id**→PAPER, **author_id**→AUTHOR, author_position >0, is_corresponding; UNIQUE(paper_id, author_position); partial unique index: one corresponding author per paper)
PAPER_VERSION(**paper_id**→PAPER, **version_no** >0, file_location, uploaded_at, change_note NULL)
REVIEW(**review_id**, paper_id→PAPER, reviewer_id→REVIEWER, overall_score 1..5, recommendation accept/reject, comments_for_authors, confidential_comments NULL, review_submission_date; UNIQUE(paper_id, reviewer_id))

### Deletion actions
paper→versions/keywords/authors/reviews: CASCADE. conference→hosts/pool/tracks/sessions: CASCADE (but a conference with papers cannot be deleted: PAPER.track_id is RESTRICT). Deleting a session sets PAPER.session_id to NULL. Deleting a user cascades to author/reviewer profile rows, but is rejected (RESTRICT) if the person authored papers, wrote reviews, or coordinates/chairs anything. Foreign keys are never disabled. Conference deletion never deletes users or reviewers.

## Required application checks (enforced in `app.py`, reported as REJECTED)
1. **No self-review** – checked when saving a review and when changing a paper's authors.
2. **Session assignment** – paper must be `accepted` and its track's conference must equal the session's conference; checked on paper save (status/track/session changes) and on session save (conference change). Invalid change is rejected.

## Optional business rules
| Rule | Enforced? |
|---|---|
| Coordinator / chair belongs to conference reviewer pool | Yes, DB composite FKs |
| Every user is author and/or reviewer | Yes, app (user form) |
| ≥1 author, ≥1 keyword, ≥1 version per paper | Yes, app (paper form; last version cannot be deleted) |
| Exactly one corresponding author per paper | Yes: app requires one among authors; DB partial unique index forbids two |
| Author positions positive & unique | Yes, DB (app assigns 1..n by list order) |
| Conference has ≥1 host / ≥1 track / ≥1 pool reviewer; track has coordinator | Seed data only (coordinator NOT NULL in DB); conferences are read-only in the app |
| Accepted-only papers in sessions | Yes, app (check 2) |

## Assumptions
- Status `withdrawn` etc. stored as text with CHECK. Submission/review deadlines are DATEs; `review_deadline + 7` uses PostgreSQL date arithmetic.
- Reviewers may be in several pools; reviewer–paper conference-pool membership is not enforced for reviews (not required).
- Authors list in the paper form is a comma-separated list of author IDs; the order defines positions.
- Material changes versus Assignment 1: none; `paper_version` identified by (paper_id, version_no) as specified; session link stored as PAPER.session_id.

## Deployment (summary)
Neon (PostgreSQL) + Render (web service: build `pip install -r requirements.txt`, start `gunicorn app:app`, env `DATABASE_URL`). URL in `links.txt`.
