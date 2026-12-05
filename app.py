from flask import Flask, render_template, request, redirect, session, flash, abort
import datetime
import mysql.connector
import os
from dotenv import load_dotenv
from functools import wraps

load_dotenv()

app = Flask(__name__)
app.debug = True
app.secret_key = os.getenv("SECRET_KEY", "dev-secret-change-me")

SEMESTERS = ["Fall", "Spring", "Summer", "Winter"]

# Each member will need their own .env file with this stuff in it 
def get_connection():
    return mysql.connector.connect(
        host=os.getenv("DB_HOST"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        database=os.getenv("DB_NAME"),
        port=int(os.getenv("DB_PORT"))
    )


def _rows(cursor):
    names = cursor.column_names
    return [dict(zip(names, row)) for row in cursor.fetchall()]


def call(proc, args=()):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.callproc(proc, list(args))
        result_sets = [_rows(r) for r in cur.stored_results()]
        conn.commit()
        return result_sets
    finally:
        conn.close()


def call1(proc, args=()):
    result_sets = call(proc, args)
    return result_sets[0] if result_sets else []


def query(sql, args=()):
    conn = get_connection()
    try:
        cur = conn.cursor()
        cur.execute(sql, args)
        return _rows(cur)
    finally:
        conn.close()


def do(proc, args, ok_message):
    try:
        call(proc, args)
        flash(ok_message, "success")
        return True
    except mysql.connector.Error as err:
        flash(err.msg, "error")
        return False


def clean(value):
    if value is None:
        return None
    value = value.strip()
    return value if value != "" else None


def pk(*parts):
    return "|".join(str(p) for p in parts)


def split_pk(value, size):
    parts = (value or "").split("|")
    if len(parts) != size:
        abort(400)
    return parts


def back(default):
    return redirect(request.referrer or default)


def get_term():
    today = datetime.date.today()
    default = "Spring" if today.month <= 5 else "Summer" if today.month <= 7 else "Fall"
    semester = request.args.get("semester")
    if semester not in SEMESTERS:
        semester = default
    year = request.args.get("year", type=int) or today.year
    return semester, year


def form_section():
    form = request.form
    year = form.get("year", type=int)
    if not (form.get("course_id") and form.get("sec_id") and form.get("semester") and year):
        abort(400)
    return [form["course_id"], form["sec_id"], form["semester"], year]


def login_required(view):
    @wraps(view)
    def wrapper(*args, **kwargs):
        if "role" not in session:
            return redirect("/login/")
        return view(*args, **kwargs)
    return wrapper


def role_required(role):
    def decorator(view):
        @wraps(view)
        def wrapper(*args, **kwargs):
            if "role" not in session:
                return redirect("/login/")
            if session["role"] != role:
                abort(403)
            return view(*args, **kwargs)
        return wrapper
    return decorator


READ_PROC = {"admin": "read_admin", "instructor": "read_instructor", "student": "read_student"}


def display_name(role, user_id):
    try:
        rows = call1(READ_PROC[role], [user_id])
    except mysql.connector.Error:
        rows = []
    if rows:
        return f"{rows[0]['first_name']} {rows[0]['last_name']}"
    return "Administrator" if role == "admin" else user_id


@app.route('/')
def index():
    if "role" in session:
        return redirect(f"/{session['role']}/")
    return render_template('index.html')


@app.route('/login/', methods=['GET', 'POST'])
def login():
    if request.method == "GET":
        return render_template('login.html')

    role = request.form.get("role")
    username = request.form.get("username", "").strip()
    password = request.form.get("password", "")
    try:
        rows = call1("login_user", [username, password])
    except mysql.connector.Error as err:
        flash(err.msg, "error")
        return render_template('login.html')

    if not rows or rows[0]["role"] != role:
        flash("Wrong username, password or role.", "error")
        return render_template('login.html')

    user_id = rows[0]["user_id"]
    session.clear()
    session["user_id"] = user_id
    session["role"] = role
    session["name"] = display_name(role, user_id)
    return redirect(f"/{role}/")


@app.route("/logout/")
def logout():
    session.clear()
    return redirect("/login/")


@app.route("/admin/")
@role_required("admin")
def admin():
    instructors = [
        dict(id=r["ID"], name=f"{r['first_name']} {r['last_name']}")
        for r in query("SELECT ID, first_name, last_name FROM instructor ORDER BY last_name, first_name")
    ]
    sections = query(
        "SELECT course_id, sec_id, semester, section_year AS year FROM section "
        "ORDER BY course_id, sec_id, section_year, semester")
    for s in sections:
        s["key"] = pk(s["course_id"], s["sec_id"], s["semester"], s["year"])

    assignments = query(
        "SELECT te.ID AS instructor_id, i.first_name, i.last_name, te.course_id, te.sec_id, "
        "te.semester, te.teaches_year AS year "
        "FROM teaches te JOIN instructor i ON i.ID = te.ID "
        "ORDER BY te.course_id, te.sec_id, te.teaches_year, te.semester")
    for a in assignments:
        a["instructor_name"] = f"{a['first_name']} {a['last_name']}"
        a["_pk"] = pk(a["instructor_id"], a["course_id"], a["sec_id"], a["semester"], a["year"])

    return render_template("admin.html", instructors=instructors, sections=sections, assignments=assignments)


@app.post("/admin/teaching/assign")
@role_required("admin")
def teaching_assign():
    course_id, sec_id, semester, year = split_pk(request.form.get("section"), 4)
    do("assign_instructor", [request.form.get("instructor_id"), course_id, sec_id, semester, int(year)],
       "Instructor assigned.")
    return redirect("/admin/")


@app.post("/admin/teaching/modify")
@role_required("admin")
def teaching_modify():
    old_id, course_id, sec_id, semester, year = split_pk(request.form.get("pk"), 5)
    do("modify_instructor_assignment",
       [old_id, request.form.get("new_instructor_id"), course_id, sec_id, semester, int(year)],
       "Instructor changed.")
    return redirect("/admin/")


@app.post("/admin/teaching/remove")
@role_required("admin")
def teaching_remove():
    instructor_id, course_id, sec_id, semester, year = split_pk(request.form.get("pk"), 5)
    do("remove_instructor_assignment", [instructor_id, course_id, sec_id, semester, int(year)],
       "Assignment removed.")
    return redirect("/admin/")


def f(name, label, type="text", required=False, key=False, options=None):
    return dict(name=name, label=label, type=type, required=required, key=key, options=options)


def person_fields(extra_name, extra_label):
    return [
        f("id", "ID", required=True, key=True),
        f("first_name", "First name", required=True),
        f("middle_initial", "Middle initial"),
        f("last_name", "Last name", required=True),
        f("dept_name", "Department", "select", options="departments"),
        f(extra_name, extra_label, "number"),
        f("dob_day", "DOB day", "number", True),
        f("dob_month", "DOB month", "number", True),
        f("dob_year", "DOB year", "number", True),
        f("phone_number", "Phone"),
        f("email", "Email", "email", True),
        f("street", "Street", required=True),
        f("city", "City", required=True),
        f("state", "State", required=True),
        f("zip", "Zip", required=True),
    ]


def not_id(fields):
    return [x["name"] for x in fields if x["name"] != "id"]


INSTRUCTOR_FIELDS = person_fields("salary", "Salary")
STUDENT_FIELDS = person_fields("tot_cred", "Total credits")

ENTITIES = {
    "courses": dict(
        title="Courses", singular="Course",
        fields=[f("course_id", "Course ID", required=True, key=True), f("title", "Title", required=True),
                f("dept_name", "Department", "select", options="departments"),
                f("credits", "Credits", "number", True)],
        columns=["course_id", "title", "dept_name", "credits"],
        list="SELECT course_id, title, dept_name, credits FROM course ORDER BY course_id",
        pk=["course_id"],
        create="create_course", update="update_course", update_fields=["title", "dept_name", "credits"],
        delete="delete_course"),
    "sections": dict(
        title="Sections", singular="Section",
        fields=[f("course_id", "Course", "select", True, True, "courses"), f("sec_id", "Section", required=True, key=True),
                f("semester", "Semester", "select", True, True, SEMESTERS), f("year", "Year", "number", True, True),
                f("building", "Building"), f("room_number", "Room"),
                f("time_slot_id", "Time slot", key=True)],
        columns=["course_id", "sec_id", "semester", "year", "building", "room_number", "time_slot_id"],
        list="SELECT course_id, sec_id, semester, section_year AS year, building, room_number, time_slot_id "
             "FROM section ORDER BY course_id, sec_id, section_year, semester",
        pk=["course_id", "sec_id", "semester", "year"],
        create="create_section", update="update_section_room", update_fields=["building", "room_number"],
        delete="delete_section"),
    "classrooms": dict(
        title="Classrooms", singular="Classroom",
        fields=[f("building", "Building", required=True, key=True), f("room_number", "Room", required=True, key=True),
                f("capacity", "Capacity", "number")],
        columns=["building", "room_number", "capacity"],
        list="SELECT building, room_number, capacity FROM classroom ORDER BY building, room_number",
        pk=["building", "room_number"],
        create="create_classroom", update="update_classroom", update_fields=["capacity"],
        delete="delete_classroom"),
    "departments": dict(
        title="Departments", singular="Department",
        fields=[f("dept_name", "Name", required=True, key=True), f("building", "Building", required=True),
                f("budget", "Budget", "number", True), f("college", "College", required=True),
                f("phone", "Phone", required=True)],
        columns=["dept_name", "building", "budget", "college", "phone"],
        list="SELECT dept_name, building, budget, college, phone FROM department ORDER BY dept_name",
        pk=["dept_name"],
        create="create_department", update="update_department",
        update_fields=["building", "budget", "college", "phone"],
        delete="delete_department"),
    "timeslots": dict(
        title="Time Slots", singular="Time slot",
        fields=[f("time_slot_id", "Slot ID", required=True, key=True), f("day", "Day (M/T/W/R/F)", required=True, key=True),
                f("start_hr", "Start hour", "number", True, True), f("start_min", "Start minute", "number", True, True),
                f("end_hr", "End hour", "number", True), f("end_min", "End minute", "number", True)],
        columns=["time_slot_id", "day", "start_hr", "start_min", "end_hr", "end_min"],
        list="SELECT time_slot_id, time_slot_day AS day, start_hr, start_min, end_hr, end_min "
             "FROM time_slot ORDER BY time_slot_id, time_slot_day, start_hr, start_min",
        pk=["time_slot_id", "day", "start_hr", "start_min"],
        create="create_time_slot", update="update_time_slot",
        update_args=lambda p, form: [p[0], p[1], p[2], p[3], p[1], p[2], p[3],
                                     clean(form.get("end_hr")), clean(form.get("end_min"))],
        delete="delete_time_slot"),
    "instructors": dict(
        title="Instructors", singular="Instructor", fields=INSTRUCTOR_FIELDS,
        columns=["id", "first_name", "last_name", "dept_name", "email", "salary"],
        list="SELECT ID AS id, first_name, middle_initial, last_name, dept_name, salary, "
             "instructor_dob_day AS dob_day, instructor_dob_month AS dob_month, instructor_dob_year AS dob_year, "
             "phone_number, email, street, city, state, zip FROM instructor ORDER BY last_name, first_name",
        pk=["id"],
        create="create_instructor", update="update_instructor", update_fields=not_id(INSTRUCTOR_FIELDS),
        delete="delete_instructor"),
    "students": dict(
        title="Students", singular="Student", fields=STUDENT_FIELDS,
        columns=["id", "first_name", "last_name", "dept_name", "email", "tot_cred"],
        list="SELECT ID AS id, first_name, middle_initial, last_name, dept_name, tot_cred, "
             "student_dob_day AS dob_day, student_dob_month AS dob_month, student_dob_year AS dob_year, "
             "phone_number, email, street, city, state, zip FROM student ORDER BY last_name, first_name",
        pk=["id"],
        create="create_student", update="update_student", update_fields=not_id(STUDENT_FIELDS),
        delete="delete_student"),
}


def get_entity(name):
    cfg = ENTITIES.get(name)
    if cfg is None:
        abort(404)
    return cfg


def resolve_options(fields):
    lists = {
        "departments": lambda: [r["dept_name"] for r in query("SELECT dept_name FROM department ORDER BY dept_name")],
        "courses": lambda: [r["course_id"] for r in query("SELECT course_id FROM course ORDER BY course_id")],
    }
    cache, out = {}, []
    for field in fields:
        field = dict(field)
        if isinstance(field["options"], str):
            name = field["options"]
            if name not in cache:
                cache[name] = lists[name]()
            field["options"] = cache[name]
        out.append(field)
    return out


@app.route("/admin/<entity>/")
@role_required("admin")
def crud_list(entity):
    cfg = get_entity(entity)
    rows = query(cfg["list"])
    for row in rows:
        row["_pk"] = pk(*[row[k] for k in cfg["pk"]])
    editing = next((r for r in rows if r["_pk"] == request.args.get("edit")), None)
    labels = {x["name"]: x["label"] for x in cfg["fields"]}
    return render_template(
        "crud.html", title=cfg["title"], singular=cfg["singular"], base_url=f"/admin/{entity}/",
        fields=resolve_options(cfg["fields"]), editing=editing, rows=rows,
        columns=[dict(key=k, label=labels[k]) for k in cfg["columns"]])


@app.post("/admin/<entity>/create")
@role_required("admin")
def crud_create(entity):
    cfg = get_entity(entity)
    args = [clean(request.form.get(x["name"])) for x in cfg["fields"]]
    do(cfg["create"], args, f"{cfg['singular']} added.")
    return redirect(f"/admin/{entity}/")


@app.post("/admin/<entity>/update")
@role_required("admin")
def crud_update(entity):
    cfg = get_entity(entity)
    parts = split_pk(request.form.get("pk"), len(cfg["pk"]))
    if "update_args" in cfg:
        args = cfg["update_args"](parts, request.form)
    else:
        args = parts + [clean(request.form.get(n)) for n in cfg["update_fields"]]
    do(cfg["update"], args, f"{cfg['singular']} updated.")
    return redirect(f"/admin/{entity}/")


@app.post("/admin/<entity>/delete")
@role_required("admin")
def crud_delete(entity):
    cfg = get_entity(entity)
    parts = split_pk(request.form.get("pk"), len(cfg["pk"]))
    do(cfg["delete"], parts, f"{cfg['singular']} deleted.")
    return redirect(f"/admin/{entity}/")


PROFILE_FIELDS = [
    f("id", "ID", key=True), f("first_name", "First name"), f("middle_initial", "Middle initial"),
    f("last_name", "Last name"), f("dob_day", "DOB day", "number"), f("dob_month", "DOB month", "number"),
    f("dob_year", "DOB year", "number"), f("phone_number", "Phone"), f("email", "Email", "email"),
    f("street", "Street"), f("city", "City"), f("state", "State"), f("zip", "Zip"),
]
ADMIN_PROFILE_FIELDS = [x for x in PROFILE_FIELDS if not x["name"].startswith("dob_")]
UPDATE_PROFILE_PROC = {"admin": "update_admin_personal", "instructor": "update_instructor_personal",
                       "student": "update_student_personal"}


@app.route("/profile/", methods=["GET", "POST"])
@login_required
def profile():
    role, user_id = session["role"], session["user_id"]

    if request.method == "POST":
        form = request.form
        head = [user_id, clean(form.get("first_name")), clean(form.get("middle_initial")), clean(form.get("last_name"))]
        tail = [clean(form.get(n)) for n in ("phone_number", "email", "street", "city", "state", "zip")]
        dob = [] if role == "admin" else [clean(form.get(n)) for n in ("dob_day", "dob_month", "dob_year")]
        if do(UPDATE_PROFILE_PROC[role], head + dob + tail, "Profile updated."):
            session["name"] = display_name(role, user_id)
        return redirect("/profile/")

    rows = call1(READ_PROC[role], [user_id])
    data = {}
    if rows:
        row = rows[0]
        data = {k: row.get(k) for k in ("first_name", "middle_initial", "last_name", "phone_number",
                                        "email", "street", "city", "state", "zip")}
        data["id"] = row["ID"]
        if role != "admin":
            data["dob_day"] = row[f"{role}_dob_day"]
            data["dob_month"] = row[f"{role}_dob_month"]
            data["dob_year"] = row[f"{role}_dob_year"]
    else:
        flash("No profile record was found for this account.", "error")
    return render_template("profile.html", fields=ADMIN_PROFILE_FIELDS if role == "admin" else PROFILE_FIELDS,
                           profile=data)


@app.route("/instructor/")
@role_required("instructor")
def instructor():
    user_id = session["user_id"]
    semester, year = get_term()
    sections = call1("get_instructor_sections", [user_id, semester, year])

    section = roster = None
    course_id, sec_id = request.args.get("course_id"), request.args.get("sec_id")
    if course_id and sec_id:
        section = next((s for s in sections if s["course_id"] == course_id and s["sec_id"] == sec_id), None)
        if section:
            roster = call1("get_section_roster", [course_id, sec_id, semester, year])

    return render_template(
        "instructor.html", semester=semester, year=year, sections=sections, section=section, roster=roster,
        advisees=call1("get_instructor_advisees", [user_id]),
        available_students=call1("get_students_without_advisor"),
        prereqs=call1("read_prerequisites", [None]),
        my_courses=query("SELECT DISTINCT c.course_id, c.title FROM teaches t "
                         "JOIN course c ON c.course_id = t.course_id WHERE t.ID = %s ORDER BY c.course_id", [user_id]),
        all_courses=query("SELECT course_id, title FROM course ORDER BY course_id"))


@app.post("/instructor/grade/")
@role_required("instructor")
def instructor_grade():
    grade = clean(request.form.get("grade"))
    if grade is None:
        abort(400)
    do("record_grade", [request.form.get("student_id")] + form_section() + [grade], "Grade saved.")
    return back("/instructor/")


@app.post("/instructor/remove-student/")
@role_required("instructor")
def instructor_remove_student():
    do("withdraw_student", [request.form.get("student_id")] + form_section(), "Student removed from the section.")
    return back("/instructor/")


@app.post("/instructor/advisees/add")
@role_required("instructor")
def advisee_add():
    do("add_advisee", [session["user_id"], request.form.get("student_id")], "Advisee added.")
    return back("/instructor/")


@app.post("/instructor/advisees/remove")
@role_required("instructor")
def advisee_remove():
    do("remove_advisee", [session["user_id"], request.form.get("student_id")], "Advisee removed.")
    return back("/instructor/")


@app.post("/instructor/prereqs/add")
@role_required("instructor")
def prereq_add():
    do("add_prerequisite", [request.form.get("course_id"), request.form.get("prereq_id")], "Prerequisite added.")
    return back("/instructor/")


@app.post("/instructor/prereqs/remove")
@role_required("instructor")
def prereq_remove():
    do("remove_prerequisite", [request.form.get("course_id"), request.form.get("prereq_id")], "Prerequisite removed.")
    return back("/instructor/")


@app.route('/student/')
@role_required("student")
def student():
    user_id = session["user_id"]
    semester, year = get_term()
    advisor = call1("get_student_advisor", [user_id])
    return render_template(
        "student.html", semester=semester, year=year,
        courses=call1("get_student_courses", [user_id, semester, year]),
        sections=call1("get_sections_info", [semester, year, user_id]),
        advisor=advisor[0] if advisor else None)


@app.post("/student/register/")
@role_required("student")
def student_register():
    do("enroll_student", [session["user_id"]] + form_section(), "You are registered.")
    return back("/student/")


@app.post("/student/drop/")
@role_required("student")
def student_drop():
    do("withdraw_student", [session["user_id"]] + form_section(), "Course dropped.")
    return back("/student/")


if __name__ == '__main__':  
    app.run(port=5000)

#to run with refresh as files are updated, use the --debug flag
#> flask --debug run
