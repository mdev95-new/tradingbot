//+------------------------------------------------------------------+
//|                                                      TradingBotEA.mq5 |
//|                        Copyright 2026, Maximilian Heiland          |
//|                                             https://example.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Maximilian Heiland"
#property link      "https://example.com"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>
#include <Include\Comm.mqh>
#include <Include\Signal.mqh>

//--- input parameters
input string   ServerURL       = "http://localhost:5000/api";   // Base URL of the Python backend
input string   APIKey          = "";                           // API key for authentication
input int      SignalPollInterval = 30;                        // Seconds between signal polls
input double   LotSize         = 0.1;                          // Default lot size
input ulong    MagicNumber     = 123456;                       // EA magic number

//--- global variables
CTrade         trade;
Comm           comm;
datetime       lastPollTime = 0;

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
  {
   // Initialize communication
   if(!comm.Init(ServerURL, APIKey))
     {
      Print("Failed to initialize communication");
      return(INIT_FAILED);
     }

   // Initialize trade object
   trade.SetExpertMagicNumber(MagicNumber);

   // Set initial poll time
   lastPollTime = TimeCurrent();

   Print("TradingBotEA initialized successfully");
   return(INIT_SUCCEEDED);
  }

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
  {
   comm.Shutdown();
   Print("TradingBotEA deinitialized");
  }

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
  {
   // Poll for new signals at the specified interval
   if(TimeCurrent() - lastPollTime >= SignalPollInterval)
     {
      CheckForSignals();
      lastPollTime = TimeCurrent();
     }
  }

//+------------------------------------------------------------------+
//| Check for new signals from the backend                           |
//+------------------------------------------------------------------+
void CheckForSignals()
  {
   // Get signals from the backend
   array<Signal> signals;
   if(!comm.GetSignals(signals))
     {
      Print("Failed to get signals from backend");
      return;
     }

   // Process each signal
   for(int i=0; i<ArraySize(signals); i++)
     {
      ProcessSignal(signals[i]);
     }
  }

//+------------------------------------------------------------------+
//| Process a single trading signal                                  |
//+------------------------------------------------------------------+
void ProcessSignal(const Signal& signal)
  {
   // Validate signal
   if(!ValidateSignal(signal))
     {
      PrintFormat("Invalid signal received: %s", signal.ToString());
      return;
     }

   // Execute trade based on signal
   switch(signal.action)
     {
      case SIGNAL_BUY:
        ExecuteBuy(signal);
        break;
      case SIGNAL_SELL:
        ExecuteSell(signal);
        break;
      case SIGNAL_CLOSE:
        ClosePosition(signal);
        break;
      case SIGNAL_MODIFY:
        ModifyPosition(signal);
        break;
     }
  }

//+------------------------------------------------------------------+
//| Validate incoming signal                                         |
//+------------------------------------------------------------------+
bool ValidateSignal(const Signal& signal)
  {
   // Check symbol
   if(SymbolFind(signal.symbol)==-1)
     {
      PrintFormat("Symbol %s not available", signal.symbol);
      return(false);
     }

   // Check lot size
   if(signal.lotSize<=0)
     {
      Print("Invalid lot size");
      return(false);
     }

   // Additional validation can be added here
   return(true);
  }

//+------------------------------------------------------------------+
//| Execute a buy order                                              |
//+------------------------------------------------------------------+
void ExecuteBuy(const Signal& signal)
  {
   double price = SymbolInfoDouble(signal.symbol, SYMBOL_ASK);
   if(!trade.Buy(signal.lotSize, signal.symbol, price, 
                 signal.stopLoss, signal.takeProfit, 
                 signal.comment))
     {
      PrintFormat("Buy order failed: %s", trade.ResultRetcodeDescription());
     }
   else
     {
      PrintFormat("Buy order placed: %s lots of %s at %.5f", 
                  signal.lotSize, signal.symbol, price);
     }
  }

//+------------------------------------------------------------------+
//| Execute a sell order                                             |
//+------------------------------------------------------------------+
void ExecuteSell(const Signal& signal)
  {
   double price = SymbolInfoDouble(signal.symbol, SYMBOL_BID);
   if(!trade.Sell(signal.lotSize, signal.symbol, price, 
                  signal.stopLoss, signal.takeProfit, 
                  signal.comment))
     {
      PrintFormat("Sell order failed: %s", trade.ResultRetcodeDescription());
     }
   else
     {
      PrintFormat("Sell order placed: %s lots of %s at %.5f", 
                  signal.lotSize, signal.symbol, price);
     }
  }

//+------------------------------------------------------------------+
//| Close a position                                                 |
//+------------------------------------------------------------------+
void ClosePosition(const Signal& signal)
  {
   // Find position by symbol and magic number
   ulong ticket = PositionGetTicketBySymbolMagic(signal.symbol, MagicNumber);
   if(ticket==ULONG_MAX)
     {
      PrintFormat("No position found for %s with magic %I64u", signal.symbol, MagicNumber);
      return;
     }

   if(!trade.PositionClose(ticket))
     {
      PrintFormat("Position close failed: %s", trade.ResultRetcodeDescription());
     }
   else
     {
      PrintFormat("Position %I64u closed", ticket);
     }
  }

//+------------------------------------------------------------------+
//| Modify an existing position (SL/TP)                              |
//+------------------------------------------------------------------+
void ModifyPosition(const Signal& signal)
  {
   ulong ticket = PositionGetTicketBySymbolMagic(signal.symbol, MagicNumber);
   if(ticket==ULONG_MAX)
     {
      PrintFormat("No position found for %s with magic %I64u", signal.symbol, MagicNumber);
      return;
     }

   double sl = signal.stopLoss;
   double tp = signal.takeProfit;
   if(!trade.PositionModify(ticket, sl, tp))
     {
      PrintFormat("Position modify failed: %s", trade.ResultRetcodeDescription());
     }
   else
     {
      PrintFormat("Position %I64u modified (SL: %.5f, TP: %.5f)", ticket, sl, tp);
     }
  }

//+------------------------------------------------------------------+
//| Helper: Find position ticket by symbol and magic number          |
//+------------------------------------------------------------------+
ulong PositionGetTicketBySymbolMagic(const string symbol, ulong magic)
  {
   ulong ticket=ULONG_MAX;
   for(int i=0; i<PositionsTotal(); i++)
     {
      ulong t = PositionGetTicket(i);
      if(PositionGetString(POSITION_SYMBOL)==symbol && 
         PositionGetInteger(POSITION_MAGIC)==magic)
        {
         ticket = t;
         break;
        }
     }
   return(ticket);
  }
//+------------------------------------------------------------------+