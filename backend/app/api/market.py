from flask import jsonify, request, current_app
from . import bp
import yfinance as yf
import pandas as pd
from datetime import datetime, timedelta

@bp.route('/market/quote/<symbol>', methods=['GET'])
def get_quote(symbol):
    """Get current quote for a symbol"""
    try:
        ticker = yf.Ticker(symbol)
        info = ticker.info
        hist = ticker.history(period="1d")
        
        if len(hist) == 0:
            return jsonify({'error': 'No data available'}), 404
            
        latest = hist.iloc[-1]
        quote = {
            'symbol': symbol,
            'price': float(latest['Close']),
            'open': float(latest['Open']),
            'high': float(latest['High']),
            'low': float(latest['Low']),
            'volume': float(latest['Volume']),
            'timestamp': latest.name.isoformat()
        }
        return jsonify(quote)
    except Exception as e:
        current_app.logger.error(f"Error fetching quote for {symbol}: {str(e)}")
        return jsonify({'error': str(e)}), 500

@bp.route('/market/history/<symbol>', methods=['GET'])
def get_history(symbol):
    """Get historical data for a symbol"""
    try:
        period = request.args.get('period', '1mo')
        interval = request.args.get('interval', '1d')
        
        ticker = yf.Ticker(symbol)
        hist = ticker.history(period=period, interval=interval)
        
        if len(hist) == 0:
            return jsonify({'error': 'No data available'}), 404
            
        # Convert to list of dictionaries
        data = []
        for idx, row in hist.iterrows():
            data.append({
                'timestamp': idx.isoformat(),
                'open': float(row['Open']),
                'high': float(row['High']),
                'low': float(row['Low']),
                'close': float(row['Close']),
                'volume': float(row['Volume'])
            })
            
        return jsonify({
            'symbol': symbol,
            'data': data
        })
    except Exception as e:
        current_app.logger.error(f"Error fetching history for {symbol}: {str(e)}")
        return jsonify({'error': str(e)}), 500