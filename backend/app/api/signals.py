from flask import jsonify, request, current_app
from . import bp
import json
import datetime

@bp.route('/signals/pending', methods=['GET'])
def get_pending_signals():
    """Get pending trading signals for the EA to execute"""
    # In a real implementation, this would query a database
    # For now, return empty array or a test signal
    signals = []
    
    # Example: Return a test signal every minute for demo
    now = datetime.datetime.utcnow()
    if now.second % 30 < 5:  # Every 30 seconds for 5 seconds window
        test_signal = {
            'symbol': 'EURUSD',
            'action': 'BUY',
            'lotSize': 0.1,
            'stopLoss': 1.0800,
            'takeProfit': 1.0900,
            'comment': 'Test signal from Python backend',
            'timestamp': now.isoformat()
        }
        signals.append(test_signal)
    
    return jsonify(signals)

@bp.route('/execution/report', methods=['POST'])
def execution_report():
    """Receive execution report from the EA"""
    data = request.get_json()
    current_app.logger.info(f"Execution report from EA: {data}")
    # In real implementation, store in database
    return jsonify({'status': 'ok'})

@bp.route('/heartbeat/ea', methods=['GET'])
def ea_heartbeat():
    """Heartbeat endpoint for EA to check connection"""
    return jsonify({
        'status': 'ok',
        'timestamp': datetime.datetime.utcnow().isoformat(),
        'service': 'trading-bot-backend'
    })