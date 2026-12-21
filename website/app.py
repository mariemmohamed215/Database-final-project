"""Fashion Store - Flask website on top of MySQL.
Team: Mariem Mohamed Ali (2304251), A'laa Sherif (2304249)"""
from decimal import Decimal
from functools import wraps
from datetime import date
import mysql.connector
from flask import (Flask, g, render_template, request, redirect, url_for,
                   session, flash, abort)
from werkzeug.security import generate_password_hash, check_password_hash
import config

app = Flask(__name__)
app.secret_key = config.SECRET_KEY
SIZES = ["XS", "S", "M", "L", "XL", "XXL", "ONE"]


# ------------------------------------------------------------------ helpers
def get_db():
    if "db" not in g:
        g.db = mysql.connector.connect(**config.DB_CONFIG)
    return g.db


@app.teardown_appcontext
def close_db(_):
    db = g.pop("db", None)
    if db is not None:
        db.close()


def query(sql, args=(), one=False):
    cur = get_db().cursor(dictionary=True)
    cur.execute(sql, args)
    rows = cur.fetchall()
    cur.close()
    return (rows[0] if rows else None) if one else rows


def execute(sql, args=()):
    cur = get_db().cursor()
    cur.execute(sql, args)
    last = cur.lastrowid
    cur.close()
    return last


def db_message(e):
    """Friendly text for errors raised by constraints/triggers."""
    return getattr(e, "msg", str(e))


@app.template_filter("money")
def money(v):
    return f"{Decimal(v or 0):,.2f} EGP"


def login_required(f):
    @wraps(f)
    def w(*a, **k):
        if "user_id" not in session:
            flash("Please log in first.", "warn")
            return redirect(url_for("login", next=request.path))
        return f(*a, **k)
    return w


def admin_required(f):
    @wraps(f)
    @login_required
    def w(*a, **k):
        if session.get("role") != "admin":
            abort(403)
        return f(*a, **k)
    return w


def customer_required(f):
    @wraps(f)
    @login_required
    def w(*a, **k):
        if session.get("role") != "customer":
            flash("Only customers have a cart and orders.", "warn")
            return redirect(url_for("catalog"))
        return f(*a, **k)
    return w


@app.context_processor
def inject():
    n = 0
    if session.get("role") == "customer":
        r = query("SELECT COALESCE(SUM(quantity),0) n FROM cart_items WHERE user_id=%s",
                  (session["user_id"],), one=True)
        n = int(r["n"])
    return {"cart_count": n}


@app.errorhandler(403)
def forbidden(_):
    return render_template("message.html", title="Access denied",
                           text="You do not have permission to view this page."), 403


# --------------------------------------------------------- C1 account
@app.route("/signup", methods=["GET", "POST"])
def signup():
    if request.method == "POST":
        f = request.form
        if len(f["password"]) < 6:
            flash("Password must be at least 6 characters.", "error")
            return render_template("signup.html", f=f)
        try:
            execute("INSERT INTO users (full_name,email,password_hash,phone,address,role)"
                    " VALUES (%s,%s,%s,%s,%s,'customer')",
                    (f["full_name"].strip(), f["email"].strip().lower(),
                     generate_password_hash(f["password"], method="pbkdf2:sha256"),
                     f["phone"] or None, f["address"] or None))
        except mysql.connector.IntegrityError:
            flash("This e-mail is already registered.", "error")
            return render_template("signup.html", f=f)
        except mysql.connector.Error as e:
            flash(db_message(e), "error")
            return render_template("signup.html", f=f)
        flash("Account created. You can log in now.", "ok")
        return redirect(url_for("login"))
    return render_template("signup.html", f={})


@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        u = query("SELECT * FROM users WHERE email=%s",
                  (request.form["email"].strip().lower(),), one=True)
        if u and check_password_hash(u["password_hash"], request.form["password"]):
            session.clear()
            session.update(user_id=u["user_id"], name=u["full_name"], role=u["role"])
            nxt = request.args.get("next")
            if nxt and nxt.startswith("/"):
                return redirect(nxt)
            return redirect(url_for("admin_stock" if u["role"] == "admin" else "catalog"))
        flash("Wrong e-mail or password.", "error")
    return render_template("login.html")


@app.route("/logout")
def logout():
    session.clear()
    flash("You have been logged out.", "ok")
    return redirect(url_for("catalog"))


@app.route("/profile", methods=["GET", "POST"])
@login_required
def profile():
    uid = session["user_id"]
    if request.method == "POST":
        f = request.form
        try:
            execute("UPDATE users SET full_name=%s,email=%s,phone=%s,address=%s WHERE user_id=%s",
                    (f["full_name"].strip(), f["email"].strip().lower(),
                     f["phone"] or None, f["address"] or None, uid))
            if f.get("new_password"):
                if len(f["new_password"]) < 6:
                    raise ValueError("Password must be at least 6 characters.")
                execute("UPDATE users SET password_hash=%s WHERE user_id=%s",
                        (generate_password_hash(f["new_password"], method="pbkdf2:sha256"), uid))
            session["name"] = f["full_name"].strip()
            flash("Your information was updated.", "ok")
        except mysql.connector.IntegrityError:
            flash("This e-mail belongs to another account.", "error")
        except (mysql.connector.Error, ValueError) as e:
            flash(db_message(e) if isinstance(e, mysql.connector.Error) else str(e), "error")
    u = query("SELECT * FROM users WHERE user_id=%s", (uid,), one=True)
    return render_template("profile.html", u=u)


# ---------------------------------------------------------- C2 search
@app.route("/")
def catalog():
    q = request.args.get("q", "").strip()
    cat = request.args.get("category", "")
    size = request.args.get("size", "")
    color = request.args.get("color", "").strip()
    avail = request.args.get("available", "")
    sql = ["SELECT p.*, c.name AS category FROM products p JOIN categories c USING(category_id)"
           " WHERE 1=1"]
    args = []
    if session.get("role") != "admin":
        sql.append("AND p.is_active=1")
    if q:
        sql.append("AND (p.name LIKE %s OR p.description LIKE %s)")
        args += [f"%{q}%"] * 2
    if cat:
        sql.append("AND p.category_id=%s"); args.append(cat)
    if size:
        sql.append("AND p.size=%s"); args.append(size)
    if color:
        sql.append("AND p.color LIKE %s"); args.append(f"%{color}%")
    if avail:
        sql.append("AND p.stock_qty>0")
    sql.append("ORDER BY p.name, p.color, FIELD(p.size,'XS','S','M','L','XL','XXL','ONE')")
    return render_template("catalog.html", products=query(" ".join(sql), args),
                           categories=query("SELECT * FROM categories ORDER BY name"),
                           sizes=SIZES, a=dict(q=q, category=cat, size=size, color=color,
                                               available=avail))


# ------------------------------------------------------------- C3 cart
CART_SQL = ("SELECT p.product_id,p.name,p.size,p.color,p.price,p.stock_qty,p.is_active,"
            "ci.quantity, p.price*ci.quantity AS line_total "
            "FROM cart_items ci JOIN products p USING(product_id) WHERE ci.user_id=%s "
            "ORDER BY ci.added_at")


@app.route("/cart")
@customer_required
def cart():
    items = query(CART_SQL, (session["user_id"],))
    return render_template("cart.html", items=items,
                           subtotal=sum(i["line_total"] for i in items))


@app.post("/cart/add")
@customer_required
def cart_add():
    pid, qty = int(request.form["product_id"]), int(request.form.get("quantity", 1))
    try:
        execute("INSERT INTO cart_items (user_id,product_id,quantity) VALUES (%s,%s,%s)"
                " ON DUPLICATE KEY UPDATE quantity = quantity + VALUES(quantity)",
                (session["user_id"], pid, qty))
        flash("Added to your cart.", "ok")
    except mysql.connector.Error as e:
        flash(db_message(e), "error")
    return redirect(request.referrer or url_for("catalog"))


@app.post("/cart/update")
@customer_required
def cart_update():
    pid, qty = int(request.form["product_id"]), int(request.form["quantity"])
    try:
        if qty <= 0:
            execute("DELETE FROM cart_items WHERE user_id=%s AND product_id=%s",
                    (session["user_id"], pid))
        else:
            execute("UPDATE cart_items SET quantity=%s WHERE user_id=%s AND product_id=%s",
                    (qty, session["user_id"], pid))
    except mysql.connector.Error as e:
        flash(db_message(e), "error")
    return redirect(url_for("cart"))


@app.post("/cart/remove")
@customer_required
def cart_remove():
    execute("DELETE FROM cart_items WHERE user_id=%s AND product_id=%s",
            (session["user_id"], int(request.form["product_id"])))
    return redirect(url_for("cart"))


# --------------------------------------------------------- C4 checkout
def compute_discount(promo, subtotal):
    """Returns (discount, error)."""
    if not promo:
        return Decimal(0), "Unknown promo code."
    today = date.today()
    if not promo["is_active"] or not (promo["valid_from"] <= today <= promo["valid_to"]):
        return Decimal(0), "This promo code is not valid at the moment."
    if subtotal < promo["min_order_total"]:
        return Decimal(0), f"This code needs a minimum order of {money(promo['min_order_total'])}."
    if promo["max_uses"] is not None:
        used = query("SELECT COUNT(*) n FROM orders WHERE promo_id=%s AND status<>'cancelled'",
                     (promo["promo_id"],), one=True)["n"]
        if used >= promo["max_uses"]:
            return Decimal(0), "This promo code has reached its usage limit."
    if promo["discount_type"] == "percent":
        d = (subtotal * promo["discount_value"] / 100).quantize(Decimal("0.01"))
    else:
        d = min(promo["discount_value"], subtotal)
    return d, None


@app.route("/checkout", methods=["GET", "POST"])
@customer_required
def checkout():
    uid = session["user_id"]
    items = query(CART_SQL, (uid,))
    if not items:
        flash("Your cart is empty.", "warn")
        return redirect(url_for("cart"))
    subtotal = sum(i["line_total"] for i in items)
    user = query("SELECT * FROM users WHERE user_id=%s", (uid,), one=True)
    code = (request.values.get("promo_code") or "").strip().upper()
    discount, promo, perr = Decimal(0), None, None
    if code:
        promo = query("SELECT * FROM promo_codes WHERE code=%s", (code,), one=True)
        discount, perr = compute_discount(promo, subtotal)
        if perr:
            promo = None

    if request.method == "POST" and request.form.get("action") == "pay":
        address = request.form["address"].strip()
        method = request.form["method"]
        last4 = request.form.get("card_number", "").replace(" ", "")[-4:] or None
        if not address:
            flash("Shipping address is required.", "error")
        elif code and perr:
            flash(perr, "error")
        elif method == "card" and not (last4 and last4.isdigit() and len(last4) == 4):
            flash("Please enter a valid card number.", "error")
        else:
            return place_order(uid, items, promo, address, method, last4)
    elif request.method == "POST":
        if perr:
            flash(perr, "error")
        elif code:
            flash(f"Promo code applied: -{money(discount)}", "ok")
    return render_template("checkout.html", items=items, subtotal=subtotal, discount=discount,
                           total=subtotal - discount, code=code, user=user)


def place_order(uid, items, promo, address, method, last4):
    """D3: the whole checkout is ONE transaction - all or nothing."""
    db = get_db()
    db.autocommit = False
    try:
        cur = db.cursor(dictionary=True)
        # lock the cart's product rows so two buyers cannot take the same last item
        cur.execute("SELECT p.product_id,p.price,p.stock_qty,p.is_active,ci.quantity "
                    "FROM cart_items ci JOIN products p USING(product_id) "
                    "WHERE ci.user_id=%s FOR UPDATE", (uid,))
        rows = cur.fetchall()
        subtotal = sum(r["price"] * r["quantity"] for r in rows)
        discount, perr = Decimal(0), None
        if promo:
            cur.execute("SELECT * FROM promo_codes WHERE promo_id=%s FOR UPDATE", (promo["promo_id"],))
            discount, perr = compute_discount(cur.fetchone(), subtotal)
            if perr:
                raise ValueError(perr)
        cur.execute("INSERT INTO orders (user_id,promo_id,shipping_address,discount_amount)"
                    " VALUES (%s,%s,%s,%s)",
                    (uid, promo["promo_id"] if promo else None, address, discount))
        oid = cur.lastrowid
        for r in rows:  # triggers check stock and decrement it
            cur.execute("INSERT INTO order_items (order_id,product_id,quantity,unit_price)"
                        " VALUES (%s,%s,%s,%s)", (oid, r["product_id"], r["quantity"], r["price"]))
        cur.execute("INSERT INTO payments (order_id,method,card_last4) VALUES (%s,%s,%s)",
                    (oid, method, last4 if method == "card" else None))
        cur.execute("DELETE FROM cart_items WHERE user_id=%s", (uid,))
        db.commit()
        flash(f"Payment successful! Your order #{oid} was placed.", "ok")
        return redirect(url_for("order_detail", order_id=oid))
    except (mysql.connector.Error, ValueError) as e:
        db.rollback()
        flash("Checkout failed, nothing was charged: " +
              (db_message(e) if isinstance(e, mysql.connector.Error) else str(e)), "error")
        return redirect(url_for("cart"))
    finally:
        db.autocommit = True


# ------------------------------------------------------------ C5 orders
@app.route("/orders")
@customer_required
def orders():
    rows = query("SELECT t.*, pc.code FROM v_order_totals t LEFT JOIN promo_codes pc USING(promo_id)"
                 " WHERE t.user_id=%s ORDER BY t.order_date DESC", (session["user_id"],))
    return render_template("orders.html", orders=rows)


@app.route("/orders/<int:order_id>")
@customer_required
def order_detail(order_id):
    o = query("SELECT t.*, o.shipping_address, pc.code, py.method, py.card_last4, py.paid_at "
              "FROM v_order_totals t JOIN orders o USING(order_id) "
              "LEFT JOIN promo_codes pc ON pc.promo_id=t.promo_id "
              "LEFT JOIN payments py ON py.order_id=t.order_id "
              "WHERE t.order_id=%s AND t.user_id=%s", (order_id, session["user_id"]), one=True)
    if not o:
        abort(404)
    items = query("SELECT oi.*, p.name, p.size, p.color, oi.quantity*oi.unit_price AS line_total "
                  "FROM order_items oi JOIN products p USING(product_id) WHERE order_id=%s", (order_id,))
    return render_template("order_detail.html", o=o, items=items)


# ------------------------------------------------------ A1 products
def product_form_data(f):
    return (f["name"].strip(), f["description"].strip() or None, f["category_id"], f["supplier_id"],
            f["size"], f["color"].strip(), f["price"], f["unit_cost"], f["stock_qty"],
            f["reorder_level"], f["reorder_qty"], 1 if f.get("is_active") else 0)


@app.route("/admin/products")
@admin_required
def admin_products():
    rows = query("SELECT p.*, c.name category, s.name supplier FROM products p "
                 "JOIN categories c USING(category_id) JOIN suppliers s USING(supplier_id) "
                 "ORDER BY p.name, p.color, p.size")
    return render_template("admin_products.html", products=rows)


@app.route("/admin/products/new", methods=["GET", "POST"])
@app.route("/admin/products/<int:pid>/edit", methods=["GET", "POST"])
@admin_required
def admin_product_form(pid=None):
    p = query("SELECT * FROM products WHERE product_id=%s", (pid,), one=True) if pid else {}
    if pid and not p:
        abort(404)
    if request.method == "POST":
        d = product_form_data(request.form)
        try:
            if pid:
                execute("UPDATE products SET name=%s,description=%s,category_id=%s,supplier_id=%s,"
                        "size=%s,color=%s,price=%s,unit_cost=%s,stock_qty=%s,reorder_level=%s,"
                        "reorder_qty=%s,is_active=%s WHERE product_id=%s", d + (pid,))
            else:
                execute("INSERT INTO products (name,description,category_id,supplier_id,size,color,"
                        "price,unit_cost,stock_qty,reorder_level,reorder_qty,is_active) "
                        "VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)", d)
            flash("Product saved.", "ok")
            return redirect(url_for("admin_products"))
        except mysql.connector.Error as e:
            flash(db_message(e), "error")
            p = dict(request.form, is_active=1 if request.form.get("is_active") else 0)
    return render_template("admin_product_form.html", p=p, sizes=SIZES,
                           categories=query("SELECT * FROM categories ORDER BY name"),
                           suppliers=query("SELECT * FROM suppliers ORDER BY name"))


# --------------------------------------------- A2 stock / A3 supplier orders
@app.route("/admin/stock")
@admin_required
def admin_stock():
    rows = query("SELECT p.*, s.name supplier, "
                 "(SELECT COALESCE(SUM(i.quantity),0) FROM supplier_order_items i "
                 "  JOIN supplier_orders o USING(so_id) WHERE o.status='pending' "
                 "  AND i.product_id=p.product_id) AS on_order "
                 "FROM products p JOIN suppliers s USING(supplier_id) WHERE p.is_active=1 "
                 "ORDER BY (p.stock_qty<=p.reorder_level) DESC, p.stock_qty, p.name")
    return render_template("admin_stock.html", products=rows)


@app.post("/admin/stock/reorder")
@admin_required
def admin_reorder():
    pid, qty = int(request.form["product_id"]), int(request.form["quantity"])
    p = query("SELECT * FROM products WHERE product_id=%s", (pid,), one=True)
    if not p:
        abort(404)
    db = get_db()
    db.autocommit = False
    try:
        cur = db.cursor()
        cur.execute("INSERT INTO supplier_orders (supplier_id,created_by) VALUES (%s,%s)",
                    (p["supplier_id"], session["user_id"]))
        so = cur.lastrowid
        cur.execute("INSERT INTO supplier_order_items (so_id,product_id,quantity,unit_cost)"
                    " VALUES (%s,%s,%s,%s)", (so, pid, qty, p["unit_cost"]))
        db.commit()
        flash(f"Supplier order #{so} created for {p['name']} ({p['size']}, {p['color']}).", "ok")
    except mysql.connector.Error as e:
        db.rollback()
        flash(db_message(e), "error")
    finally:
        db.autocommit = True
    return redirect(url_for("admin_stock"))


@app.route("/admin/supplier-orders")
@admin_required
def admin_supplier_orders():
    status = request.args.get("status", "")
    sql = ("SELECT so.*, s.name supplier, u.full_name admin, "
           "SUM(i.quantity) units, SUM(i.quantity*i.unit_cost) cost, "
           "GROUP_CONCAT(CONCAT(p.name,' ',p.size,'/',p.color,' x',i.quantity) SEPARATOR ', ') items "
           "FROM supplier_orders so JOIN suppliers s USING(supplier_id) "
           "JOIN users u ON u.user_id=so.created_by "
           "JOIN supplier_order_items i USING(so_id) JOIN products p USING(product_id) ")
    args = []
    if status:
        sql += "WHERE so.status=%s "; args.append(status)
    sql += "GROUP BY so.so_id, s.name, u.full_name ORDER BY so.created_at DESC"
    return render_template("admin_supplier_orders.html", orders=query(sql, args), status=status)


@app.post("/admin/supplier-orders/<int:so_id>/<action>")
@admin_required
def admin_supplier_order_action(so_id, action):
    if action not in ("receive", "cancel"):
        abort(404)
    db = get_db()
    db.autocommit = False
    try:
        cur = db.cursor()
        if action == "receive":   # trigger trg_so_au adds the quantities to stock
            cur.execute("UPDATE supplier_orders SET status='received' WHERE so_id=%s", (so_id,))
        else:
            cur.execute("UPDATE supplier_orders SET status='cancelled' WHERE so_id=%s", (so_id,))
        db.commit()
        flash("Supplier order confirmed - stock updated." if action == "receive"
              else "Supplier order cancelled.", "ok")
    except mysql.connector.Error as e:
        db.rollback()
        flash(db_message(e), "error")
    finally:
        db.autocommit = True
    return redirect(url_for("admin_supplier_orders"))


# ------------------------------------------------------ A4 promo codes
@app.route("/admin/promos")
@admin_required
def admin_promos():
    rows = query("SELECT pc.*, COUNT(o.order_id) used FROM promo_codes pc "
                 "LEFT JOIN orders o ON o.promo_id=pc.promo_id AND o.status<>'cancelled' "
                 "GROUP BY pc.promo_id ORDER BY pc.is_active DESC, pc.valid_to DESC")
    return render_template("admin_promos.html", promos=rows, today=date.today())


@app.route("/admin/promos/new", methods=["GET", "POST"])
@app.route("/admin/promos/<int:promo_id>/edit", methods=["GET", "POST"])
@admin_required
def admin_promo_form(promo_id=None):
    p = query("SELECT * FROM promo_codes WHERE promo_id=%s", (promo_id,), one=True) if promo_id else {}
    if promo_id and not p:
        abort(404)
    if request.method == "POST":
        f = request.form
        d = (f["code"].strip().upper(), f["discount_type"], f["discount_value"],
             f["min_order_total"] or 0, f["valid_from"], f["valid_to"],
             f["max_uses"] or None, 1 if f.get("is_active") else 0)
        try:
            if promo_id:
                execute("UPDATE promo_codes SET code=%s,discount_type=%s,discount_value=%s,"
                        "min_order_total=%s,valid_from=%s,valid_to=%s,max_uses=%s,is_active=%s"
                        " WHERE promo_id=%s", d + (promo_id,))
            else:
                execute("INSERT INTO promo_codes (code,discount_type,discount_value,min_order_total,"
                        "valid_from,valid_to,max_uses,is_active) VALUES (%s,%s,%s,%s,%s,%s,%s,%s)", d)
            flash("Promo code saved.", "ok")
            return redirect(url_for("admin_promos"))
        except mysql.connector.Error as e:
            flash(db_message(e), "error")
            p = dict(f, is_active=1 if f.get("is_active") else 0)
    return render_template("admin_promo_form.html", p=p)


@app.post("/admin/promos/<int:promo_id>/toggle")
@admin_required
def admin_promo_toggle(promo_id):
    execute("UPDATE promo_codes SET is_active = 1 - is_active WHERE promo_id=%s", (promo_id,))
    return redirect(url_for("admin_promos"))


@app.post("/admin/promos/<int:promo_id>/delete")
@admin_required
def admin_promo_delete(promo_id):
    try:
        execute("DELETE FROM promo_codes WHERE promo_id=%s", (promo_id,))
        flash("Promo code deleted.", "ok")
    except mysql.connector.Error:
        flash("This code was already used in orders, so it was kept (deactivate it instead).", "warn")
    return redirect(url_for("admin_promos"))


# ---------------------------------------------------------- A5 reports
@app.route("/admin/reports")
@admin_required
def admin_reports():
    d_from = request.args.get("from") or "2000-01-01"
    d_to = request.args.get("to") or "2999-12-31"
    live = "t.status<>'cancelled' AND DATE(t.order_date) BETWEEN %s AND %s"
    sales = query("SELECT DATE_FORMAT(t.order_date,'%%Y-%%m') month, COUNT(*) orders, "
                  "SUM(t.subtotal) gross, SUM(t.discount_amount) discounts, SUM(t.total) net "
                  f"FROM v_order_totals t WHERE {live} GROUP BY month ORDER BY month",
                  (d_from, d_to))
    top_customers = query("SELECT u.user_id,u.full_name,u.email,COUNT(*) orders,SUM(t.total) spent "
                          f"FROM v_order_totals t JOIN users u USING(user_id) WHERE {live} "
                          "GROUP BY u.user_id,u.full_name,u.email ORDER BY spent DESC LIMIT 5",
                          (d_from, d_to))
    best = query("SELECT p.name,p.size,p.color,SUM(oi.quantity) units, "
                 "SUM(oi.quantity*oi.unit_price) revenue FROM order_items oi "
                 "JOIN orders o USING(order_id) JOIN products p USING(product_id) "
                 "WHERE o.status<>'cancelled' AND DATE(o.order_date) BETWEEN %s AND %s "
                 "GROUP BY p.product_id,p.name,p.size,p.color ORDER BY units DESC, revenue DESC LIMIT 10",
                 (d_from, d_to))
    pending = query("SELECT so.so_id, so.created_at, s.name supplier, SUM(i.quantity) units, "
                    "SUM(i.quantity*i.unit_cost) cost FROM supplier_orders so "
                    "JOIN suppliers s USING(supplier_id) JOIN supplier_order_items i USING(so_id) "
                    "WHERE so.status='pending' GROUP BY so.so_id,so.created_at,s.name "
                    "ORDER BY so.created_at")
    promos = query("SELECT pc.code, pc.discount_type, pc.discount_value, pc.is_active, "
                   "COUNT(t.order_id) uses, COALESCE(SUM(t.discount_amount),0) total_discount, "
                   "COALESCE(SUM(t.total),0) revenue FROM promo_codes pc "
                   "LEFT JOIN v_order_totals t ON t.promo_id=pc.promo_id "
                   "AND t.status<>'cancelled' AND DATE(t.order_date) BETWEEN %s AND %s "
                   "GROUP BY pc.promo_id,pc.code,pc.discount_type,pc.discount_value,pc.is_active "
                   "ORDER BY uses DESC", (d_from, d_to))
    return render_template("admin_reports.html", sales=sales, top_customers=top_customers,
                           best=best, pending=pending, promos=promos,
                           d_from=request.args.get("from", ""), d_to=request.args.get("to", ""))


if __name__ == "__main__":
    app.run(debug=True)
