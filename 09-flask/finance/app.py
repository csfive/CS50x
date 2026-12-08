from cs50 import SQL
from flask import Flask, flash, redirect, render_template, request, session
from flask_session import Session
from helpers import apology, login_required, lookup, parse_positive_int, usd
from werkzeug.security import check_password_hash, generate_password_hash

# Configure application
app = Flask(__name__)

# Custom filter
app.jinja_env.filters["usd"] = usd

# Configure session to use filesystem (instead of signed cookies)
app.config["SESSION_PERMANENT"] = False
app.config["SESSION_TYPE"] = "filesystem"
Session(app)

# Configure CS50 Library to use SQLite database
db = SQL("sqlite:///finance.db")


@app.after_request
def after_request(response):
    """Ensure responses aren't cached"""
    response.headers["Cache-Control"] = "no-cache, no-store, must-revalidate"
    response.headers["Expires"] = 0
    response.headers["Pragma"] = "no-cache"
    return response


@app.route("/")
@login_required
def index():
    """Show portfolio of stocks"""
    rows = db.execute(
        "SELECT symbol, SUM(shares) AS shares FROM transactions "
        "WHERE user_id = ? GROUP BY symbol HAVING SUM(shares) > 0",
        session["user_id"],
    )
    cash = db.execute("SELECT cash FROM users WHERE id = ?", session["user_id"])[0]["cash"]

    holdings = []
    holdings_total = 0.0
    for row in rows:
        quote = lookup(row["symbol"])
        if quote is None:
            return apology("quote lookup failed", 503)
        total = quote["price"] * row["shares"]
        holdings_total += total
        holdings.append(
            {
                "symbol": row["symbol"],
                "shares": row["shares"],
                "price": quote["price"],
                "total": total,
            }
        )

    return render_template(
        "index.html",
        holdings=holdings,
        cash=cash,
        grand_total=cash + holdings_total,
    )


@app.route("/buy", methods=["GET", "POST"])
@login_required
def buy():
    """Buy shares of stock"""
    if request.method == "POST":
        symbol = (request.form.get("symbol") or "").strip()
        if not symbol:
            return apology("must provide symbol", 400)

        stock = lookup(symbol)
        if stock is None:
            return apology("invalid symbol", 400)

        shares = parse_positive_int(request.form.get("shares"))
        if shares is None:
            return apology("shares must be a positive integer", 400)

        cash = db.execute("SELECT cash FROM users WHERE id = ?", session["user_id"])[0]["cash"]
        cost = shares * stock["price"]
        if cash < cost:
            return apology("can't afford", 400)

        db.execute("UPDATE users SET cash = cash - ? WHERE id = ?", cost, session["user_id"])
        db.execute(
            "INSERT INTO transactions (user_id, symbol, shares, price) VALUES (?, ?, ?, ?)",
            session["user_id"],
            stock["symbol"],
            shares,
            stock["price"],
        )

        flash("Bought!")
        return redirect("/")

    return render_template("buy.html")


@app.route("/history")
@login_required
def history():
    """Show history of transactions"""
    transactions = db.execute(
        "SELECT symbol, shares, price, transacted FROM transactions "
        "WHERE user_id = ? ORDER BY transacted DESC, id DESC",
        session["user_id"],
    )
    return render_template("history.html", transactions=transactions)


@app.route("/login", methods=["GET", "POST"])
def login():
    """Log user in"""

    # Forget any user_id
    session.clear()

    # User reached route via POST (as by submitting a form via POST)
    if request.method == "POST":
        # Ensure username was submitted
        if not request.form.get("username"):
            return apology("must provide username", 403)

        # Ensure password was submitted
        elif not request.form.get("password"):
            return apology("must provide password", 403)

        # Query database for username
        rows = db.execute("SELECT * FROM users WHERE username = ?", request.form.get("username"))

        # Ensure username exists and password is correct
        if len(rows) != 1 or not check_password_hash(rows[0]["hash"], request.form.get("password")):
            return apology("invalid username and/or password", 403)

        # Remember which user has logged in
        session["user_id"] = rows[0]["id"]

        # Redirect user to home page
        return redirect("/")

    # User reached route via GET (as by clicking a link or via redirect)
    else:
        return render_template("login.html")


@app.route("/logout")
def logout():
    """Log user out"""

    # Forget any user_id
    session.clear()

    # Redirect user to login form
    return redirect("/")


@app.route("/quote", methods=["GET", "POST"])
@login_required
def quote():
    """Get stock quote."""
    if request.method == "POST":
        symbol = (request.form.get("symbol") or "").strip()
        if not symbol:
            return apology("must provide symbol", 400)

        stock = lookup(symbol)
        if stock is None:
            return apology("invalid symbol", 400)

        return render_template("quoted.html", quote=stock)

    return render_template("quote.html")


@app.route("/register", methods=["GET", "POST"])
def register():
    """Register user"""
    if request.method == "POST":
        username = (request.form.get("username") or "").strip()
        password = request.form.get("password")
        confirmation = request.form.get("confirmation")

        if not username:
            return apology("must provide username", 400)
        if not password or not confirmation:
            return apology("must provide password", 400)
        if password != confirmation:
            return apology("passwords do not match", 400)

        try:
            user_id = db.execute(
                "INSERT INTO users (username, hash) VALUES (?, ?)",
                username,
                generate_password_hash(password),
            )
        except ValueError:
            return apology("username already exists", 400)

        session["user_id"] = user_id
        flash("Registered!")
        return redirect("/")

    return render_template("register.html")


@app.route("/sell", methods=["GET", "POST"])
@login_required
def sell():
    """Sell shares of stock"""
    if request.method == "POST":
        symbol = (request.form.get("symbol") or "").strip()
        if not symbol:
            return apology("must select symbol", 400)
        symbol = symbol.upper()

        rows = db.execute(
            "SELECT SUM(shares) AS shares FROM transactions WHERE user_id = ? AND symbol = ?",
            session["user_id"],
            symbol,
        )
        owned = rows[0]["shares"] or 0
        if owned <= 0:
            return apology("stock not owned", 400)

        shares = parse_positive_int(request.form.get("shares"))
        if shares is None:
            return apology("shares must be a positive integer", 400)
        if shares > owned:
            return apology("too many shares", 400)

        stock = lookup(symbol)
        if stock is None:
            return apology("quote lookup failed", 503)

        proceeds = shares * stock["price"]
        db.execute("UPDATE users SET cash = cash + ? WHERE id = ?", proceeds, session["user_id"])
        db.execute(
            "INSERT INTO transactions (user_id, symbol, shares, price) VALUES (?, ?, ?, ?)",
            session["user_id"],
            stock["symbol"],
            -shares,
            stock["price"],
        )

        flash("Sold!")
        return redirect("/")

    rows = db.execute(
        "SELECT symbol FROM transactions WHERE user_id = ? GROUP BY symbol HAVING SUM(shares) > 0",
        session["user_id"],
    )
    return render_template("sell.html", symbols=[row["symbol"] for row in rows])


@app.route("/password", methods=["GET", "POST"])
@login_required
def password():
    """Change user password"""
    if request.method == "POST":
        current = request.form.get("current_password")
        new_pw = request.form.get("new_password")
        confirmation = request.form.get("confirmation")

        if not current or not new_pw or not confirmation:
            return apology("must fill all password fields", 400)
        if new_pw != confirmation:
            return apology("passwords do not match", 400)

        rows = db.execute("SELECT hash FROM users WHERE id = ?", session["user_id"])
        if not check_password_hash(rows[0]["hash"], current):
            return apology("invalid current password", 403)

        db.execute(
            "UPDATE users SET hash = ? WHERE id = ?",
            generate_password_hash(new_pw),
            session["user_id"],
        )
        flash("Password updated!")
        return redirect("/")

    return render_template("password.html")
