"""Part 3 - Flask admin app. CRUD for users, papers, reviews, sessions. SQLAlchemy Core + PostgreSQL."""
import os
from flask import Flask, request, redirect, flash, render_template_string
from markupsafe import escape as esc
from sqlalchemy import text
from sqlalchemy.exc import SQLAlchemyError
from db import engine

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY", "dev-secret")


class Rejected(Exception):
    """Application-level validation failure."""


BASE = """<!doctype html><meta charset="utf-8"><title>{{title}}</title>
<style>body{font-family:sans-serif;margin:2em}table{border-collapse:collapse}td,th{border:1px solid #999;padding:4px 8px;vertical-align:top}
.err{background:#fdd;padding:8px;margin:6px 0}.ok{background:#dfd;padding:8px;margin:6px 0}label{display:block;margin:6px 0}</style>
<nav><a href="/">Home</a> | <a href="/users">Users</a> | <a href="/papers">Papers</a> | <a href="/reviews">Reviews</a> | <a href="/sessions">Sessions</a></nav>
{% for cat, m in get_flashed_messages(with_categories=true) %}<div class="{{cat}}">{{m}}</div>{% endfor %}
<h2>{{title}}</h2>{{body|safe}}"""


def page(title, body):
    return render_template_string(BASE, title=title, body=body)


def err_text(e):
    if isinstance(e, Rejected):
        return "REJECTED: " + str(e)
    if isinstance(e, ValueError):
        return "Invalid input: " + str(e)
    return "REJECTED by database: " + str(getattr(e, "orig", e)).strip().splitlines()[0]


def fetch(sql, **p):
    with engine.connect() as c:
        return c.execute(text(sql), p).fetchall()


def options(sql, optional=False):
    return ([("", "-- none --")] if optional else []) + [(r[0], r[1]) for r in fetch(sql)]


def csv(s):
    out = []
    for x in (s or "").split(","):
        x = x.strip()
        if x and x not in out:
            out.append(x)
    return out


def table(cols, rows, base):
    h = "<table><tr>" + "".join(f"<th>{esc(c)}</th>" for c in cols) + "<th>Actions</th></tr>"
    for r in rows:
        h += "<tr>" + "".join(f"<td>{esc('' if v is None else v)}</td>" for v in r)
        h += (f'<td><a href="{base}/{r[0]}">edit</a> <form method="post" action="{base}/{r[0]}/delete" '
              f'style="display:inline" onsubmit="return confirm(\'Delete?\')"><button>delete</button></form></td></tr>')
    return h + "</table>"


def form(fields, vals, action):
    h = f'<form method="post" action="{esc(action)}">'
    for f in fields:
        n, l, k = f[0], f[1], f[2]
        v = vals.get(n, "")
        v = "" if v is None else v
        if k == "select":
            o = "".join(f'<option value="{esc(a)}"{" selected" if str(a) == str(v) else ""}>{esc(b)}</option>' for a, b in f[3])
            inp = f'<select name="{n}">{o}</select>'
        elif k == "textarea":
            inp = f'<textarea name="{n}" rows="3" cols="50">{esc(v)}</textarea>'
        elif k == "checkbox":
            inp = f'<input type="checkbox" name="{n}"{" checked" if v else ""}>'
        else:
            inp = f'<input type="{k}" name="{n}" value="{esc(v)}">'
        h += f"<label>{esc(l)}: {inp}</label>"
    return h + "<button>Save</button></form>"


def register(name, title, list_sql, cols, fields, loader, saver, del_sql, extra=lambda i: ""):
    def lst():
        return page(title, f'<a href="/{name}/new">+ New</a>' + table(cols, fetch(list_sql), f"/{name}"))

    def edit(i=None):
        vals = {}
        if request.method == "POST":
            try:
                with engine.begin() as c:   # one transaction for all related changes
                    saver(c, i, request.form)
                flash("Saved.", "ok")
                return redirect(f"/{name}")
            except (Rejected, SQLAlchemyError, ValueError) as e:
                flash(err_text(e), "err")
                vals = request.form
        elif i is not None:
            with engine.connect() as c:
                vals = loader(c, i)
            if vals is None:
                flash("Record not found.", "err")
                return redirect(f"/{name}")
        return page(f"{title}: " + (f"edit #{i}" if i else "new"), form(fields(), vals, request.path) + extra(i))

    def delete(i):
        try:
            with engine.begin() as c:
                n = c.execute(text(del_sql), {"i": i}).rowcount
            flash("Deleted." if n else "Nothing deleted.", "ok" if n else "err")
        except SQLAlchemyError as e:
            flash(err_text(e), "err")
        return redirect(f"/{name}")

    app.add_url_rule(f"/{name}", f"{name}_list", lst)
    app.add_url_rule(f"/{name}/new", f"{name}_new", edit, methods=["GET", "POST"])
    app.add_url_rule(f"/{name}/<int:i>", f"{name}_edit", edit, methods=["GET", "POST"])
    app.add_url_rule(f"/{name}/<int:i>/delete", f"{name}_del", delete, methods=["POST"])


@app.route("/")
def home():
    return page("Conference & Paper Review Admin",
                "<p>CRUD for users, papers (authors, keywords, versions), reviews and sessions. "
                "Conferences, tracks and reviewer pools are read-only seed data.</p>"
                "<p>Rules enforced: no self-review; session assignment must be an accepted paper whose track and "
                "session belong to the same conference; DB constraints (unique email, unique positions, one review "
                "per reviewer/paper, CHECKs, FKs).</p>"
                "<h3>Conferences (read-only)</h3><ul>" + "".join(
                    f"<li>{r[0]}: {esc(r[1])} - {esc(r[2])}, {r[3]} to {r[4]}</li>"
                    for r in fetch("SELECT conference_id, acronym, city, start_date, end_date FROM conference ORDER BY 1")) + "</ul>")


# ---------------------------------------------------------------- USERS
def load_user(c, i):
    r = c.execute(text("""SELECT u.*, (a.author_id IS NOT NULL) AS is_author, a.orcid,
        (rv.reviewer_id IS NOT NULL) AS is_reviewer, rv.years_experience
        FROM app_user u LEFT JOIN author a ON a.author_id = u.user_id
        LEFT JOIN reviewer rv ON rv.reviewer_id = u.user_id WHERE u.user_id = :i"""), {"i": i}).mappings().first()
    if not r:
        return None
    d = dict(r)
    d["research_areas"] = ", ".join(x[0] for x in c.execute(text("SELECT area_label FROM author_research_area WHERE author_id=:i ORDER BY 1"), {"i": i}))
    d["expertise"] = ", ".join(x[0] for x in c.execute(text("SELECT area_label FROM reviewer_expertise WHERE reviewer_id=:i ORDER BY 1"), {"i": i}))
    return d


def save_user(c, uid, f):
    isa, isr = "is_author" in f, "is_reviewer" in f
    if not (isa or isr):
        raise Rejected("A user must be an author, a reviewer, or both.")
    p = {k: f.get(k, "").strip() for k in ("given_name", "surname", "email", "affiliation", "country", "phone_number")}
    if uid is None:
        uid = c.execute(text("""INSERT INTO app_user(given_name,surname,email,affiliation,country,phone_number)
            VALUES(:given_name,:surname,:email,:affiliation,:country,:phone_number) RETURNING user_id"""), p).scalar()
    else:
        p["i"] = uid
        if not c.execute(text("""UPDATE app_user SET given_name=:given_name, surname=:surname, email=:email,
            affiliation=:affiliation, country=:country, phone_number=:phone_number WHERE user_id=:i"""), p).rowcount:
            raise Rejected("User not found.")
    if isa:
        c.execute(text("""INSERT INTO author(author_id, orcid) VALUES(:i,:o)
            ON CONFLICT (author_id) DO UPDATE SET orcid = EXCLUDED.orcid"""), {"i": uid, "o": f.get("orcid", "").strip() or None})
        c.execute(text("DELETE FROM author_research_area WHERE author_id=:i"), {"i": uid})
        for a in csv(f.get("research_areas")):
            c.execute(text("INSERT INTO author_research_area VALUES(:i,:a)"), {"i": uid, "a": a})
    else:
        c.execute(text("DELETE FROM author WHERE author_id=:i"), {"i": uid})   # FK blocks if user authored papers
    if isr:
        c.execute(text("""INSERT INTO reviewer(reviewer_id, years_experience) VALUES(:i,:y)
            ON CONFLICT (reviewer_id) DO UPDATE SET years_experience = EXCLUDED.years_experience"""),
                  {"i": uid, "y": int(f.get("years_experience") or 0)})
        c.execute(text("DELETE FROM reviewer_expertise WHERE reviewer_id=:i"), {"i": uid})
        for a in csv(f.get("expertise")):
            c.execute(text("INSERT INTO reviewer_expertise VALUES(:i,:a)"), {"i": uid, "a": a})
    else:
        c.execute(text("DELETE FROM reviewer WHERE reviewer_id=:i"), {"i": uid})  # FK blocks if reviews/coordinator/chair


register("users", "Users",
         """SELECT u.user_id, u.given_name || ' ' || u.surname, u.email, u.country,
            concat_ws(' + ', CASE WHEN a.author_id IS NOT NULL THEN 'author' END, CASE WHEN r.reviewer_id IS NOT NULL THEN 'reviewer' END)
            FROM app_user u LEFT JOIN author a ON a.author_id=u.user_id LEFT JOIN reviewer r ON r.reviewer_id=u.user_id ORDER BY 1""",
         ["ID", "Name", "Email", "Country", "Roles"],
         lambda: [("given_name", "Given name", "text"), ("surname", "Surname", "text"), ("email", "Email", "email"),
                  ("affiliation", "Affiliation", "text"), ("country", "Country", "text"), ("phone_number", "Phone", "text"),
                  ("is_author", "Author role", "checkbox"), ("orcid", "ORCID (optional)", "text"),
                  ("research_areas", "Research areas (comma separated)", "text"),
                  ("is_reviewer", "Reviewer role", "checkbox"), ("years_experience", "Years of reviewing", "number"),
                  ("expertise", "Expertise areas (comma separated)", "text")],
         load_user, save_user, "DELETE FROM app_user WHERE user_id = :i")


# ---------------------------------------------------------------- PAPERS
STATUSES = [(s, s) for s in ("submitted", "under review", "accepted", "rejected", "withdrawn")]


def check_session(c, status, track, sid):
    """Application check 2: scheduled paper must be accepted and track/session in the same conference."""
    if sid is None:
        return
    if status != "accepted":
        raise Rejected("Only accepted papers can be assigned to a session.")
    ok = c.execute(text("""SELECT (SELECT conference_id FROM track WHERE track_id=:t) =
                                  (SELECT conference_id FROM conference_session WHERE session_id=:s)"""),
                   {"t": track, "s": sid}).scalar()
    if not ok:
        raise Rejected("Invalid session assignment: the paper's track and the session belong to different conferences.")


def save_paper(c, i, f):
    track = int(f.get("track_id"))
    status = f.get("status")
    sid = int(f["session_id"]) if f.get("session_id") else None
    authors = [int(x) for x in csv(f.get("authors"))]
    corr = int(f["corresponding"]) if f.get("corresponding") else None
    kws = csv(f.get("keywords"))
    if not authors:
        raise Rejected("A paper needs at least one author.")
    if len(set(authors)) != len(authors):
        raise Rejected("Duplicate author in list.")
    if corr not in authors:
        raise Rejected("Exactly one corresponding author is required and must be one of the authors.")
    if not kws:
        raise Rejected("A paper needs at least one keyword.")
    check_session(c, status, track, sid)
    p = {"t": track, "ti": f.get("title", "").strip(), "ab": f.get("abstract", "").strip(),
         "d": f.get("submission_date"), "s": status, "sid": sid}
    if i is None:
        loc = f.get("file_location", "").strip()
        if not loc:
            raise Rejected("A new paper needs a file location for its first version.")
        i = c.execute(text("""INSERT INTO paper(track_id,title,abstract,submission_date,status,session_id)
            VALUES(:t,:ti,:ab,:d,:s,:sid) RETURNING paper_id"""), p).scalar()
        c.execute(text("INSERT INTO paper_version(paper_id,version_no,file_location) VALUES(:i,1,:l)"), {"i": i, "l": loc})
    else:
        # Application check 1 (authors side): no existing reviewer may be an author of this paper
        bad = c.execute(text("""SELECT r.reviewer_id FROM review r WHERE r.paper_id=:i AND r.reviewer_id = ANY(:a)"""),
                        {"i": i, "a": authors}).fetchall()
        if bad:
            raise Rejected("Self-review conflict: reviewer(s) " + ", ".join(str(b[0]) for b in bad) +
                           " already reviewed this paper and cannot be its authors.")
        p["i"] = i
        if not c.execute(text("""UPDATE paper SET track_id=:t, title=:ti, abstract=:ab, submission_date=:d,
                status=:s, session_id=:sid WHERE paper_id=:i"""), p).rowcount:
            raise Rejected("Paper not found.")
    c.execute(text("DELETE FROM paper_author WHERE paper_id=:i"), {"i": i})
    for pos, a in enumerate(authors, 1):
        c.execute(text("INSERT INTO paper_author VALUES(:i,:a,:p,:c)"), {"i": i, "a": a, "p": pos, "c": a == corr})
    c.execute(text("DELETE FROM paper_keyword WHERE paper_id=:i"), {"i": i})
    for k in kws:
        c.execute(text("INSERT INTO paper_keyword VALUES(:i,:k)"), {"i": i, "k": k})


def load_paper(c, i):
    r = c.execute(text("SELECT * FROM paper WHERE paper_id=:i"), {"i": i}).mappings().first()
    if not r:
        return None
    d = dict(r)
    d["keywords"] = ", ".join(x[0] for x in c.execute(text("SELECT keyword FROM paper_keyword WHERE paper_id=:i ORDER BY 1"), {"i": i}))
    a = c.execute(text("SELECT author_id, is_corresponding FROM paper_author WHERE paper_id=:i ORDER BY author_position"), {"i": i}).fetchall()
    d["authors"] = ", ".join(str(x[0]) for x in a)
    d["corresponding"] = next((x[0] for x in a if x[1]), "")
    return d


def paper_extra(i):
    users = fetch("SELECT a.author_id, u.given_name || ' ' || u.surname FROM author a JOIN app_user u ON u.user_id=a.author_id ORDER BY 1")
    h = "<p><b>Author IDs:</b> " + ", ".join(f"{a}={esc(n)}" for a, n in users) + "</p>"
    if i is None:
        return h
    h += "<h3>Versions</h3><table><tr><th>No</th><th>File location</th><th>Uploaded</th><th>Note</th><th></th></tr>"
    for v in fetch("SELECT version_no,file_location,uploaded_at,change_note FROM paper_version WHERE paper_id=:i ORDER BY version_no DESC", i=i):
        h += "<tr>" + "".join(f"<td>{esc('' if x is None else x)}</td>" for x in v)
        h += f'<td><form method="post" action="/papers/{i}/versions/{v[0]}/delete"><button>delete</button></form></td></tr>'
    h += (f'</table><form method="post" action="/papers/{i}/versions"><label>Version no (blank = next): <input name="version_no" type="number"></label>'
          '<label>File location: <input name="file_location"></label><label>Change note: <input name="change_note"></label>'
          '<button>Add / update version</button></form>')
    return h


@app.post("/papers/<int:i>/versions")
def version_save(i):
    f = request.form
    try:
        with engine.begin() as c:
            if not f.get("file_location", "").strip():
                raise Rejected("File location required.")
            vn = int(f["version_no"]) if f.get("version_no") else c.execute(
                text("SELECT COALESCE(MAX(version_no),0)+1 FROM paper_version WHERE paper_id=:i"), {"i": i}).scalar()
            c.execute(text("""INSERT INTO paper_version(paper_id,version_no,file_location,change_note) VALUES(:i,:v,:l,:n)
                ON CONFLICT (paper_id,version_no) DO UPDATE SET file_location=EXCLUDED.file_location,
                change_note=EXCLUDED.change_note, uploaded_at=CURRENT_TIMESTAMP"""),
                      {"i": i, "v": vn, "l": f["file_location"].strip(), "n": f.get("change_note") or None})
        flash("Version saved.", "ok")
    except (Rejected, SQLAlchemyError, ValueError) as e:
        flash(err_text(e), "err")
    return redirect(f"/papers/{i}")


@app.post("/papers/<int:i>/versions/<int:v>/delete")
def version_delete(i, v):
    try:
        with engine.begin() as c:
            if c.execute(text("SELECT COUNT(*) FROM paper_version WHERE paper_id=:i"), {"i": i}).scalar() <= 1:
                raise Rejected("A paper must keep at least one version.")
            c.execute(text("DELETE FROM paper_version WHERE paper_id=:i AND version_no=:v"), {"i": i, "v": v})
        flash("Version deleted.", "ok")
    except (Rejected, SQLAlchemyError) as e:
        flash(err_text(e), "err")
    return redirect(f"/papers/{i}")


register("papers", "Papers",
         """SELECT p.paper_id, p.title, p.status, t.name, c.acronym, p.session_id,
            (SELECT string_agg(CAST(author_id AS TEXT), ',' ORDER BY author_position) FROM paper_author x WHERE x.paper_id=p.paper_id)
            FROM paper p JOIN track t ON t.track_id=p.track_id JOIN conference c ON c.conference_id=t.conference_id ORDER BY 1""",
         ["ID", "Title", "Status", "Track", "Conf", "Session", "Author IDs"],
         lambda: [("track_id", "Track", "select", options("SELECT t.track_id, CONCAT(c.acronym, ' / ', t.name) FROM track t JOIN conference c ON c.conference_id=t.conference_id ORDER BY 1")),
                  ("title", "Title", "text"), ("abstract", "Abstract", "textarea"), ("submission_date", "Submission date", "date"),
                  ("status", "Status", "select", STATUSES),
                  ("session_id", "Session (optional)", "select", options("SELECT session_id, CONCAT(session_id, ' ', title, ' (conf ', conference_id, ')') FROM conference_session ORDER BY 1", True)),
                  ("keywords", "Keywords (comma separated)", "text"),
                  ("authors", "Author IDs in order (comma separated)", "text"),
                  ("corresponding", "Corresponding author ID", "number"),
                  ("file_location", "First version file location (new papers only)", "text")],
         load_paper, save_paper, "DELETE FROM paper WHERE paper_id = :i", paper_extra)


# ---------------------------------------------------------------- REVIEWS
def save_review(c, i, f):
    pid, rid = int(f.get("paper_id")), int(f.get("reviewer_id"))
    # Application check 1: no self-review
    if c.execute(text("SELECT 1 FROM paper_author WHERE paper_id=:p AND author_id=:r"), {"p": pid, "r": rid}).first():
        raise Rejected("Self-review: this reviewer is an author of the paper.")
    p = {"p": pid, "r": rid, "s": int(f.get("overall_score")), "rec": f.get("recommendation"),
         "ca": f.get("comments_for_authors", "").strip(), "cc": f.get("confidential_comments", "").strip() or None,
         "d": f.get("review_submission_date")}
    if i is None:
        c.execute(text("""INSERT INTO review(paper_id,reviewer_id,overall_score,recommendation,comments_for_authors,
            confidential_comments,review_submission_date) VALUES(:p,:r,:s,:rec,:ca,:cc,:d)"""), p)
    else:
        p["i"] = i
        if not c.execute(text("""UPDATE review SET paper_id=:p, reviewer_id=:r, overall_score=:s, recommendation=:rec,
            comments_for_authors=:ca, confidential_comments=:cc, review_submission_date=:d WHERE review_id=:i"""), p).rowcount:
            raise Rejected("Review not found.")


register("reviews", "Reviews",
         """SELECT r.review_id, r.paper_id, u.given_name || ' ' || u.surname, r.overall_score, r.recommendation, r.review_submission_date
            FROM review r JOIN app_user u ON u.user_id=r.reviewer_id ORDER BY 1""",
         ["ID", "Paper", "Reviewer", "Score", "Recommendation", "Date"],
         lambda: [("paper_id", "Paper", "select", options("SELECT paper_id, CONCAT(paper_id, ' ', title) FROM paper ORDER BY 1")),
                  ("reviewer_id", "Reviewer", "select", options("SELECT r.reviewer_id, CONCAT(r.reviewer_id, ' ', u.given_name, ' ', u.surname) FROM reviewer r JOIN app_user u ON u.user_id=r.reviewer_id ORDER BY 1")),
                  ("overall_score", "Overall score (1-5)", "number"),
                  ("recommendation", "Recommendation", "select", [("accept", "accept"), ("reject", "reject")]),
                  ("comments_for_authors", "Comments for authors", "textarea"),
                  ("confidential_comments", "Confidential comments (optional)", "textarea"),
                  ("review_submission_date", "Submission date", "date")],
         lambda c, i: (lambda r: dict(r) if r else None)(c.execute(text("SELECT * FROM review WHERE review_id=:i"), {"i": i}).mappings().first()),
         save_review, "DELETE FROM review WHERE review_id = :i")


# ---------------------------------------------------------------- SESSIONS
def save_session(c, i, f):
    p = {"c": int(f.get("conference_id")), "ti": f.get("title", "").strip(), "d": f.get("session_date"),
         "st": f.get("start_time"), "en": f.get("end_time"), "room": f.get("room_label", "").strip(),
         "ch": int(f.get("chair_id"))}
    if i is None:
        i = c.execute(text("""INSERT INTO conference_session(conference_id,title,session_date,start_time,end_time,room_label,chair_id)
            VALUES(:c,:ti,:d,:st,:en,:room,:ch) RETURNING session_id"""), p).scalar()
    else:
        p["i"] = i
        if not c.execute(text("""UPDATE conference_session SET conference_id=:c, title=:ti, session_date=:d, start_time=:st,
            end_time=:en, room_label=:room, chair_id=:ch WHERE session_id=:i"""), p).rowcount:
            raise Rejected("Session not found.")
    # Application check 2 (session side): papers already scheduled here must belong to this conference
    bad = c.execute(text("""SELECT p.paper_id FROM paper p JOIN track t ON t.track_id=p.track_id
        WHERE p.session_id=:i AND t.conference_id <> :c"""), {"i": i, "c": p["c"]}).fetchall()
    if bad:
        raise Rejected("Invalid change: scheduled paper(s) " + ", ".join(str(b[0]) for b in bad) +
                       " belong to a different conference than this session.")


register("sessions", "Sessions",
         """SELECT s.session_id, s.title, c.acronym, s.session_date, s.start_time, s.end_time, s.room_label,
            u.given_name || ' ' || u.surname, (SELECT COUNT(*) FROM paper p WHERE p.session_id=s.session_id)
            FROM conference_session s JOIN conference c ON c.conference_id=s.conference_id
            JOIN app_user u ON u.user_id=s.chair_id ORDER BY 1""",
         ["ID", "Title", "Conf", "Date", "Start", "End", "Room", "Chair", "Papers"],
         lambda: [("conference_id", "Conference", "select", options("SELECT conference_id, CONCAT(conference_id, ' ', acronym) FROM conference ORDER BY 1")),
                  ("title", "Title", "text"), ("session_date", "Date", "date"), ("start_time", "Start time", "time"),
                  ("end_time", "End time", "time"), ("room_label", "Room label", "text"),
                  ("chair_id", "Chair (must be in the conference pool)", "select", options("SELECT r.reviewer_id, CONCAT(r.reviewer_id, ' ', u.given_name, ' ', u.surname) FROM reviewer r JOIN app_user u ON u.user_id=r.reviewer_id ORDER BY 1"))],
         lambda c, i: (lambda r: dict(r) if r else None)(c.execute(text("SELECT * FROM conference_session WHERE session_id=:i"), {"i": i}).mappings().first()),
         save_session, "DELETE FROM conference_session WHERE session_id = :i")

if __name__ == "__main__":
    app.run(debug=True)
