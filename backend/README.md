# Trading Bot Backend

Python Flask API for the cross-platform trading bot.

## Features
- Market data aggregation (CCXT, yfinance, Finnhub)
- AI/LLM strategy generation
- Backtesting engine
- Strategy management
- Portfolio tracking
- Risk management
- REST API and WebSocket interfaces
- JWT authentication
- PostgreSQL database

## Architecture
```
Flask App
├── API Layer (REST endpoints)
├── Service Layer (business logic)
├── Data Layer (database models)
├── Market Data Providers (CCXT, yfinance, etc.)
├── AI/LLM Services
└── Communication Layer (signal bus to MQL5 EA)
```

## Setup
1. Install dependencies: `pip install -r requirements.txt`
2. Set up environment variables (see `.env.example`)
3. Run migrations: `flask db upgrade`
4. Start server: `python run.py`

## API Documentation
See `docs/api.md` for detailed endpoint documentation.