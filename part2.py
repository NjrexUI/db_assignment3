"""Part 2 - SQL operations via Python + SQLAlchemy (text() with bound parameters).
Run:  python part2.py | tee part2_output.txt
Items 1-2 recreate schema and seed. Every mutation runs in a transaction that is rolled back,
so every task starts from the original seed data."""
from sqlalchemy import text
from db import engine, run_script

TABLES = ["app_user", "author", "author_research_area", "reviewer", "reviewer_expertise", "conference",
          "conference_host", "conference_reviewer", "track", "conference_session", "paper", "paper_keyword",
          "paper_author", "paper_version", "review"]


def show(label, conn, sql, **params):
    print(f"\n--- {label} ---\nSQL: {' '.join(sql.split())}\nPARAMS: {params}")
    res = conn.execute(text(sql), params)
    if res.returns_rows:
        cols = list(res.keys()); rows = res.fetchall()
        print(" | ".join(cols))
        for r in rows:
            print(" | ".join(str(x) for x in r))
        print(f"({len(rows)} rows)")
        return rows
    print(f"rows affected: {res.rowcount}")
    return res.rowcount


def mutation(task, checks, stmt, params):
    """checks: list of (sql, params). Shown before and after, then rolled back."""
    with engine.connect() as conn:
        for i, (s, p) in enumerate(checks):
            show(f"{task} BEFORE #{i+1}", conn, s, **p)
        show(f"{task} STATEMENT", conn, stmt, **params)
        for i, (s, p) in enumerate(checks):
            show(f"{task} AFTER #{i+1}", conn, s, **p)
        conn.rollback()
    print(f"[{task}] rolled back - seed data restored")


def query(task, sql, **params):
    with engine.connect() as conn:
        show(task, conn, sql, **params)


def main():
    print("##### TASK 1: CREATE STATEMENTS (schema.sql) #####")
    with engine.begin() as c:
        run_script(c, "schema.sql")
    print("Schema, constraints and view created from schema.sql")

    print("\n##### TASK 2: INSERT STATEMENTS (seed.sql) #####")
    with engine.begin() as c:
        run_script(c, "seed.sql")
        for t in TABLES:
            show(f"2 row count {t}", c, f"SELECT COUNT(*) AS row_count FROM {t}")

    # ---------------- 3 UPDATE ----------------
    mutation("3.1", [("SELECT user_id, email, phone_number FROM app_user WHERE email = :e", {"e": "arman.armanov@example.com"})],
             "UPDATE app_user SET phone_number = :ph WHERE email = :e",
             {"ph": "+77773414141", "e": "arman.armanov@example.com"})
    mutation("3.2", [("SELECT conference_id, city, review_deadline FROM conference ORDER BY conference_id", {})],
             "UPDATE conference SET review_deadline = review_deadline + CASE WHEN city = :city THEN 7 ELSE 3 END",
             {"city": "Astana"})

    # ---------------- 4 DELETE ----------------
    paper_state = """SELECT p.paper_id, p.status,
        (SELECT COUNT(*) FROM paper_author x WHERE x.paper_id = p.paper_id) AS authors,
        (SELECT COUNT(*) FROM paper_keyword x WHERE x.paper_id = p.paper_id) AS keywords,
        (SELECT COUNT(*) FROM paper_version x WHERE x.paper_id = p.paper_id) AS versions,
        (SELECT COUNT(*) FROM review x WHERE x.paper_id = p.paper_id) AS reviews
        FROM paper p WHERE p.status = 'withdrawn' ORDER BY p.paper_id"""
    kept = """SELECT (SELECT COUNT(*) FROM app_user) AS users, (SELECT COUNT(*) FROM track) AS tracks,
        (SELECT COUNT(*) FROM conference) AS conferences, (SELECT COUNT(*) FROM paper) AS papers"""
    mutation("4.1", [(paper_state, {}), (kept, {})],
             """DELETE FROM paper WHERE status = :st AND paper_id IN (
                  SELECT pa.paper_id FROM paper_author pa JOIN app_user u ON u.user_id = pa.author_id
                  WHERE pa.is_corresponding AND u.email = :e)""",
             {"st": "withdrawn", "e": "amina.aminova@example.com"})
    sess_state = """SELECT s.session_id, s.title, c.city, (SELECT COUNT(*) FROM paper p WHERE p.session_id = s.session_id) AS papers
        FROM conference_session s JOIN conference c ON c.conference_id = s.conference_id ORDER BY s.session_id"""
    mutation("4.2", [(sess_state, {}), ("SELECT COUNT(*) AS conferences FROM conference", {})],
             """DELETE FROM conference_session
                WHERE conference_id IN (SELECT conference_id FROM conference WHERE city = :city)
                  AND NOT EXISTS (SELECT 1 FROM paper p WHERE p.session_id = conference_session.session_id)""",
             {"city": "Astana"})

    # ---------------- 5 SIMPLE QUERIES ----------------
    query("5.1", """SELECT p.paper_id, p.title, u.given_name || ' ' || u.surname AS corresponding_author, u.email,
                   t.name AS track_name, c.conference_id, c.acronym
                FROM paper p
                JOIN track t ON t.track_id = p.track_id
                JOIN conference c ON c.conference_id = t.conference_id
                JOIN paper_author pa ON pa.paper_id = p.paper_id AND pa.is_corresponding
                JOIN app_user u ON u.user_id = pa.author_id
                WHERE p.status = :st ORDER BY p.paper_id""", st="accepted")
    query("5.2", "SELECT paper_id, title FROM paper WHERE abstract ILIKE '%' || :phrase || '%' ORDER BY paper_id",
          phrase="machine learning")
    query("5.3", """SELECT version_no, file_location, uploaded_at FROM paper_version
                WHERE paper_id = :pid ORDER BY version_no DESC""", pid=1)
    query("5.4", """SELECT DISTINCT u.user_id, u.given_name || ' ' || u.surname AS full_name, u.email
                FROM conference_reviewer cr
                JOIN reviewer r ON r.reviewer_id = cr.reviewer_id
                JOIN app_user u ON u.user_id = r.reviewer_id
                JOIN reviewer_expertise e ON e.reviewer_id = r.reviewer_id AND e.area_label = :area
                WHERE cr.conference_id = :cid AND r.years_experience >= :minyears
                ORDER BY u.user_id""", cid=1, area="Databases", minyears=3)

    # ---------------- 6 COMPLEX QUERIES ----------------
    query("6.1", """SELECT t.track_id, t.name, t.conference_id,
                   COUNT(DISTINCT p.paper_id) AS papers, COUNT(DISTINCT pa.author_id) AS authors
                FROM track t
                LEFT JOIN paper p ON p.track_id = t.track_id
                LEFT JOIN paper_author pa ON pa.paper_id = p.paper_id
                GROUP BY t.track_id, t.name, t.conference_id ORDER BY t.track_id""")
    query("6.2", """SELECT r.reviewer_id, u.given_name || ' ' || u.surname AS full_name,
                   COUNT(rv.review_id) AS reviews, ROUND(AVG(rv.overall_score), 2) AS avg_score
                FROM reviewer r JOIN app_user u ON u.user_id = r.reviewer_id
                LEFT JOIN review rv ON rv.reviewer_id = r.reviewer_id
                GROUP BY r.reviewer_id, u.given_name, u.surname ORDER BY r.reviewer_id""")
    query("6.3", """SELECT c.conference_id, c.acronym,
                   COUNT(DISTINCT p.paper_id) AS total_papers,
                   COUNT(DISTINCT p.paper_id) FILTER (WHERE p.status = 'accepted') AS accepted_papers,
                   ROUND(AVG(rv.overall_score), 2) AS avg_score
                FROM conference c
                LEFT JOIN track t ON t.conference_id = c.conference_id
                LEFT JOIN paper p ON p.track_id = t.track_id
                LEFT JOIN review rv ON rv.paper_id = p.paper_id
                GROUP BY c.conference_id, c.acronym ORDER BY c.conference_id""")
    query("6.4", """WITH counts AS (
                  SELECT r.reviewer_id, COUNT(rv.review_id) AS n
                  FROM reviewer r LEFT JOIN review rv ON rv.reviewer_id = r.reviewer_id
                  GROUP BY r.reviewer_id)
                SELECT c.reviewer_id, u.given_name || ' ' || u.surname AS full_name, c.n AS review_count,
                       (SELECT ROUND(AVG(n), 2) FROM counts) AS overall_avg
                FROM counts c JOIN app_user u ON u.user_id = c.reviewer_id
                WHERE c.n > (SELECT AVG(n) FROM counts) ORDER BY c.reviewer_id""")

    # ---------------- 7 DERIVED ATTRIBUTE ----------------
    query("7", """SELECT c.conference_id, c.acronym,
                   COUNT(*) FILTER (WHERE p.status = 'accepted') AS accepted,
                   COUNT(*) FILTER (WHERE p.status = 'rejected') AS rejected,
                   ROUND(100.0 * COUNT(*) FILTER (WHERE p.status = 'accepted') /
                     NULLIF(COUNT(*) FILTER (WHERE p.status IN ('accepted','rejected')), 0), 2) AS acceptance_rate
                FROM conference c
                LEFT JOIN track t ON t.conference_id = c.conference_id
                LEFT JOIN paper p ON p.track_id = t.track_id
                GROUP BY c.conference_id, c.acronym ORDER BY c.conference_id""")

    # ---------------- 8 VIEW ----------------
    with engine.connect() as conn:
        show("8 view definition", conn, "SELECT pg_get_viewdef('accepted_paper_schedule'::regclass, true) AS definition")
    query("8", """SELECT * FROM accepted_paper_schedule
                ORDER BY conference_id, session_date, start_time, session_id, paper_id""")


if __name__ == "__main__":
    main()
