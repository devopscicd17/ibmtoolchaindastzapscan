
from flask import jsonify, make_response
from server import app

@app.route("/health")
def health():
    """health route"""
    resp = make_response(jsonify({"status": "UP"}), 200)
    resp.headers['X-Content-Type-Options'] = 'nosniff'
    resp.headers['Content-Security-Policy'] = "default-src 'self'; frame-ancestors 'self'; form-action 'self';"
    return resp
