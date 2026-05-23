from werkzeug.security import generate_password_hash, check_password_hash
from app import db
from flask_login import UserMixin
import datetime

class User(UserMixin, db.Model):
    __tablename__ = 'users'
    
    id = db.Column(db.Integer, primary_key=True)
    email = db.Column(db.String(64), unique=True, index=True)
    username = db.Column(db.String(64), unique=True, index=True)
    password_hash = db.Column(db.String(128))
    created_at = db.Column(db.DateTime, default=datetime.datetime.utcnow)
    is_active = db.Column(db.Boolean, default=True)
    is_admin = db.Column(db.Boolean, default=False)
    
    # Relationships
    strategies = db.relationship('Strategy', backref='user', lazy='dynamic')
    portfolios = db.relationship('Portfolio', backref='user', lazy='dynamic')
    
    def set_password(self, password):
        self.password_hash = generate_password_hash(password)
        
    def check_password(self, password):
        return check_password_hash(self.password_hash, password)
        
    def get_token(self, expires_in=3600):
        import jwt
        return jwt.encode(
            {'user_id': self.id, 'exp': datetime.datetime.utcnow() + datetime.timedelta(seconds=expires_in)},
            current_app.config['JWT_SECRET_KEY'],
            algorithm='HS256'
        )
        
    @staticmethod
    def verify_token(token):
        import jwt
        try:
            data = jwt.decode(token, current_app.config['JWT_SECRET_KEY'], algorithms=['HS256'])
            user_id = data['user_id']
        except:
            return None
        return User.query.get(user_id)
        
    def __repr__(self):
        return '<User {}>'.format(self.username)