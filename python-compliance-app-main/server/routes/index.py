from server import app
from flask import make_response, render_template
import os

@app.route('/')
def hello_world():
    resp = make_response(render_template('index.html', environment_name=os.getenv("ENVIRONMENT_NAME", "n/a")))
    resp.headers['X-Frame-Options'] = 'sameorigin'
    resp.headers['X-Content-Type-Options'] = 'nosniff'
    resp.headers['Content-Security-Policy'] = "default-src 'self'; frame-ancestors 'self'; form-action 'self';"
    return resp


@app.errorhandler(404)
@app.route("/error404")
def page_not_found(error):
    resp = make_response(render_template('404.html'), 404)
    resp.headers['X-Frame-Options'] = 'sameorigin'
    resp.headers['X-Content-Type-Options'] = 'nosniff'
    resp.headers['Content-Security-Policy'] = "default-src 'self'; frame-ancestors 'self'; form-action 'self';"
    return resp


@app.errorhandler(500)
@app.route("/error500")
def requests_error(error):
    resp = make_response(render_template('500.html'), 500)
    resp.headers['X-Frame-Options'] = 'sameorigin'
    resp.headers['X-Content-Type-Options'] = 'nosniff'
    resp.headers['Content-Security-Policy'] = "default-src 'self'; frame-ancestors 'self'; form-action 'self';"
    return resp
