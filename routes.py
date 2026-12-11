from flask import Blueprint,jsonify,request,render_template
from mysql.connector import Error
from .db import get_db
import json
bp=Blueprint("main",__name__)

@bp.get("/")
def home():
    db=get_db(); c=db.cursor(dictionary=True)
    c.execute("SELECT COUNT(*) n FROM users"); users=c.fetchone()["n"]
    c.execute("SELECT COUNT(*) n FROM `groups`"); groups=c.fetchone()["n"]
    c.execute("SELECT COALESCE(SUM(total_amount),0) n FROM expenses"); total=c.fetchone()["n"]
    c.execute("SELECT COUNT(*) n FROM settlements WHERE status='Pending'"); pending=c.fetchone()["n"]
    c.close()
    return render_template("index.html",stats=dict(users=users,groups=groups,total=total,pending=pending))

@bp.get("/api/users")
def users():
    c=get_db().cursor(dictionary=True); c.execute("SELECT * FROM users ORDER BY name")
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.post("/api/users")
def add_user():
    d=request.get_json(silent=True) or {}; name=(d.get("name") or "").strip(); email=(d.get("email") or "").strip()
    if not name or not email: return jsonify(error="Name and email are required"),400
    db=get_db(); c=db.cursor()
    try:
        c.execute("INSERT INTO users(name,email,phone) VALUES(%s,%s,%s)",(name,email,d.get("phone")))
        db.commit(); return jsonify(user_id=c.lastrowid),201
    except Error as e:
        db.rollback(); return jsonify(error=str(e)),400
    finally: c.close()

@bp.get("/api/groups")
def groups():
    c=get_db().cursor(dictionary=True)
    c.execute("""SELECT g.group_id,g.group_name,g.description,u.name creator,COUNT(gm.user_id) member_count
    FROM `groups` g JOIN users u ON u.user_id=g.created_by LEFT JOIN group_members gm USING(group_id)
    GROUP BY g.group_id,g.group_name,g.description,u.name ORDER BY g.created_at DESC""")
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.post("/api/groups")
def add_group():
    d=request.get_json(silent=True) or {}; name=(d.get("group_name") or "").strip(); creator=d.get("created_by")
    if not name or not creator: return jsonify(error="group_name and created_by required"),400
    db=get_db(); c=db.cursor()
    try:
        db.start_transaction()
        c.execute("INSERT INTO `groups`(group_name,description,created_by) VALUES(%s,%s,%s)",(name,d.get("description"),creator))
        gid=c.lastrowid; c.execute("INSERT INTO group_members(group_id,user_id) VALUES(%s,%s)",(gid,creator))
        db.commit(); return jsonify(group_id=gid),201
    except Error as e: db.rollback(); return jsonify(error=str(e)),400
    finally: c.close()

@bp.get("/api/groups/<int:gid>/members")
def members(gid):
    c=get_db().cursor(dictionary=True); c.execute("""SELECT u.user_id,u.name,u.email FROM group_members gm
    JOIN users u USING(user_id) WHERE gm.group_id=%s ORDER BY u.name""",(gid,))
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.get("/api/groups/<int:gid>/balances")
def balances(gid):
    c=get_db().cursor(dictionary=True); c.execute("SELECT * FROM vw_group_balances WHERE group_id=%s ORDER BY net_balance DESC",(gid,))
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.get("/api/expenses")
def expenses():
    gid=request.args.get("group_id",type=int); c=get_db().cursor(dictionary=True)
    if gid: c.execute("SELECT * FROM vw_expense_summary WHERE group_id=%s ORDER BY expense_date DESC",(gid,))
    else: c.execute("SELECT * FROM vw_expense_summary ORDER BY expense_date DESC")
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.post("/api/expenses")
def add_expense():
    d=request.get_json(silent=True) or {}
    keys=("group_id","paid_by","category_id","description","total_amount","split_type","expense_date","splits")
    if any(k not in d for k in keys): return jsonify(error="Missing required fields"),400
    try:
        total=round(float(d["total_amount"]),2); splits=d["splits"]
        if total<=0 or not isinstance(splits,list) or not splits: raise ValueError()
        splits=[{"user_id":int(x["user_id"]),"share_amount":round(float(x["share_amount"]),2)} for x in splits]
        if len({x["user_id"] for x in splits})!=len(splits) or round(sum(x["share_amount"] for x in splits),2)!=total: raise ValueError()
    except (ValueError,TypeError,KeyError): return jsonify(error="Invalid split data or totals"),400
    db=get_db(); c=db.cursor()
    try:
        c.callproc("sp_add_expense",[d["group_id"],d["paid_by"],d["category_id"],d["description"],total,d["split_type"],d["expense_date"],json.dumps(splits)])
        result=None
        for r in c.stored_results():
            row=r.fetchone()
            if row: result=row[0]
        db.commit(); return jsonify(expense_id=result),201
    except Error as e: db.rollback(); return jsonify(error=str(e)),400
    finally: c.close()

@bp.get("/api/settlements")
def settlements():
    c=get_db().cursor(dictionary=True); c.execute("SELECT * FROM vw_settlement_history ORDER BY settlement_date DESC")
    rows=c.fetchall(); c.close(); return jsonify(rows)

@bp.post("/api/settlements")
def add_settlement():
    d=request.get_json(silent=True) or {}; keys=("group_id","paid_by_user","received_by_user","amount","payment_method")
    if any(k not in d for k in keys): return jsonify(error="Missing settlement fields"),400
    db=get_db(); c=db.cursor()
    try:
        c.execute("""INSERT INTO settlements(group_id,paid_by_user,received_by_user,amount,payment_method,status)
        VALUES(%s,%s,%s,%s,%s,'Pending')""",tuple(d[k] for k in keys))
        db.commit(); return jsonify(settlement_id=c.lastrowid,status="Pending"),201
    except Error as e: db.rollback(); return jsonify(error=str(e)),400
    finally: c.close()

@bp.patch("/api/settlements/<int:sid>/complete")
def complete_settlement(sid):
    db=get_db(); c=db.cursor()
    try:
        c.execute("UPDATE settlements SET status='Completed' WHERE settlement_id=%s AND status='Pending'",(sid,))
        if not c.rowcount: db.rollback(); return jsonify(error="Pending settlement not found"),404
        db.commit(); return jsonify(status="Completed")
    except Error as e: db.rollback(); return jsonify(error=str(e)),400
    finally: c.close()

@bp.get("/api/reports/monthly")
def monthly():
    c=get_db().cursor(dictionary=True); c.execute("""SELECT DATE_FORMAT(expense_date,'%Y-%m') month,
    SUM(total_amount) total,COUNT(*) expense_count FROM expenses GROUP BY month ORDER BY month DESC""")
    rows=c.fetchall(); c.close(); return jsonify(rows)
