from app import db
import datetime

class MarketData(db.Model):
    __tablename__ = 'market_data'
    
    id = db.Column(db.Integer, primary_key=True)
    symbol = db.Column(db.String(20), nullable=False, index=True)
    timestamp = db.Column(db.DateTime, nullable=False, index=True)
    open = db.Column(db.Float, nullable=False)
    high = db.Column(db.Float, nullable=False)
    low = db.Column(db.Float, nullable=False)
    close = db.Column(db.Float, nullable=False)
    volume = db.Column(db.Float, nullable=False)
    
    # Composite index for symbol and timestamp
    __table_args__ = (db.Index('idx_symbol_timestamp', 'symbol', 'timestamp'),)
    
    def __repr__(self):
        return '<MarketData {} {}>'.format(self.symbol, self.timestamp)