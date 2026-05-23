//+------------------------------------------------------------------+
//|                                                  Signal.mqh |
//|                        Copyright 2026, Maximilian Heiland          |
//|                                             https://example.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Maximilian Heiland"
#property link      "https://example.com"
#property version   "1.00"
#property strict

//+------------------------------------------------------------------+
//| Signal action types                                              |
//+------------------------------------------------------------------+
enum ENUM_SIGNAL_ACTION
  {
   SIGNAL_NONE    = 0,
   SIGNAL_BUY     = 1,
   SIGNAL_SELL    = 2,
   SIGNAL_CLOSE   = 3,
   SIGNAL_MODIFY  = 4
  };

//+------------------------------------------------------------------+
//| Signal structure                                                 |
//+------------------------------------------------------------------+
struct Signal
  {
   string         symbol;          // Trading symbol (e.g., "EURUSD")
   ENUM_SIGNAL_ACTION action;      // Signal action
   double         lotSize;         // Lot size for the trade
   double         stopLoss;        // Stop loss price (0 for none)
   double         takeProfit;      // Take profit price (0 for none)
   string         comment;         // Comment for the trade
   datetime       timestamp;       // When signal was generated
   
   //--- methods
   string ToString() const
     {
      return(StringFormat("Symbol:%s Action:%d Lots:%.2f SL:%.5f TP:%.5f Comment:%s",
                         symbol, action, lotSize, stopLoss, takeProfit, comment));
     }
  };
//+------------------------------------------------------------------+