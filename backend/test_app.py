#!/usr/bin/env python3
"""
Simple test to verify the Flask app structure works
"""

from flask import Flask
from flask_cors import CORS

def create_test_app():
    app = Flask(__name__)
    CORS(app)
    
    @app.route('/')
    def index():
        return {'message': 'Trading Bot Backend is running!'}
    
    @app.route('/api/health')
    def health():
        return {'status': 'healthy', 'service': 'trading-bot-backend'}
    
    return app

if __name__ == '__main__':
    app = create_test_app()
    app.run(host='0.0.0.0', port=5000, debug=True)