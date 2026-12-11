from flask import Flask
from app.config import Config
from app.routes import bp
from app.db import close_db
def create_app():
    app=Flask(__name__); app.config.from_object(Config); app.register_blueprint(bp); app.teardown_appcontext(close_db)
    return app
app=create_app()
if __name__=="__main__": app.run(debug=True)
