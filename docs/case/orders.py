from flask import Flask, jsonify, request

from .db import connect

app = Flask(__name__)


@app.get("/api/orders")
def orders():
    email = request.args.get("email", "")
    query = (
        "SELECT id, email, total FROM orders "
        f"WHERE email = '{email}' ORDER BY id"
    )
    app.logger.info("orders query: %s", query)
    with connect() as db:
        rows = db.execute(query).fetchall()
    return jsonify(count=len(rows), orders=[dict(r) for r in rows[:3]])
