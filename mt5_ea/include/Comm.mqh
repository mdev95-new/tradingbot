//+------------------------------------------------------------------+
//|                                               Communication.mqh |
//|                        Copyright 2026, Maximilian Heiland          |
//|                                             https://example.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2026, Maximilian Heiland"
#property link      "https://example.com"
#property version   "1.00"
#property strict

#include <WinHttp.mqh>  // MQL5 has built-in HTTP functions
#include "Signal.mqh"

//+------------------------------------------------------------------+
//| Class for handling communication with Python backend             |
//+------------------------------------------------------------------+
class Comm
  {
private:
   string       m_server_url;
   string       m_api_key;
   int          m_timeout_ms;

public:
   //--- constructor/destructor
   void Init(string server_url, string api_key="", int timeout_ms=5000)
     {
      m_server_url = server_url;
      m_api_key    = api_key;
      m_timeout_ms = timeout_ms;
     }

   void Shutdown() {}

   //--- HTTP helper methods
   bool HttpRequest(const string method, const string endpoint, 
                   const string& post_data="", string& response="")
     {
      string url = m_server_url + endpoint;
      string headers;

      if(StringLen(m_api_key)>0)
        headers = "Authorization: Bearer "+m_api_key;

      if(StringLen(post_data)>0)
        headers += "\r\nContent-Type: application/json";

      int   http_handle=InternetOpen("MQL5 EA", INTERNET_OPEN_TYPE_PRECONFIG, NULL, NULL, 0);
      if(http_handle<=0)
        {
         Print("InternetOpen failed. Error=",GetLastError());
         return(false);
        }

      int   connect_handle=InternetConnect(http_handle, m_server_url, 
                                          INTERNET_DEFAULT_HTTP_PORT, 
                                          NULL, NULL, INTERNET_SERVICE_HTTP, 0, 0);
      if(connect_handle<=0)
        {
         Print("InternetConnect failed. Error=",GetLastError());
         InternetClose(http_handle);
         return(false);
        }

      int   request_handle=HttpOpenRequest(connect_handle, method, endpoint, 
                                          NULL, NULL, NULL, 
                                          INTERNET_FLAG_RELOAD | 
                                          INTERNET_FLAG_NO_CACHE_WRITE, 
                                          0);
      if(request_handle<=0)
        {
         Print("HttpOpenRequest failed. Error=",GetLastError());
         InternetClose(connect_handle);
         InternetClose(http_handle);
         return(false);
        }

      // Add headers
      if(StringLen(headers)>0)
        HttpAddRequestHeaders(request_handle, headers, strlen(headers), 
                             HTTP_ADDREQ_FLAG_ADD | HTTP_ADDREQ_FLAG_REPLACE);

      // Set timeouts
      InternetSetOption(request_handle, INTERNET_OPTION_CONNECT_TIMEOUT, m_timeout_ms);
      InternetSetOption(request_handle, INTERNET_OPTION_SEND_TIMEOUT, m_timeout_ms);
      InternetSetOption(request_handle, INTERNET_OPTION_RECEIVE_TIMEOUT, m_timeout_ms);

      // Send request
      bool res=http_send_request;
      if(StringLen(post_data)>0)
        res = HttpSendRequestEx(request_handle, NULL, NULL, 
                               HTTP_SEND_REQUEST_FLAG_WAIT_FOR_END, 0);
      else
        res = HttpSendRequest(request_handle, NULL, 0, NULL, 0);

      if(!res)
        {
         Print("HttpSendRequest failed. Error=",GetLastError());
         InternetClose(request_handle);
         InternetClose(connect_handle);
         InternetClose(http_handle);
         return(false);
        }

      // Send data if POST/PUT
      if(StringLen(post_data)>0)
        {
         if(!InternetWriteFile(request_handle, post_data, StringLen(post_data), NULL))
           {
            Print("InternetWriteFile failed. Error=",GetLastError());
            InternetClose(request_handle);
            InternetClose(connect_handle);
            InternetClose(http_handle);
            return(false);
           }
        }

      // Receive response
      char   buffer[4096];
      uint   bytes_read;
      response="";

      while(InternetReadFile(request_handle, buffer, sizeof(buffer)-1, bytes_read) && bytes_read>0)
        {
         buffer[bytes_read]='\0';
         response += buffer;
        }

      // Cleanup
      InternetClose(request_handle);
      InternetClose(connect_handle);
      InternetClose(http_handle);

      return(true);
     }

   //--- API methods
   bool GetSignals(array<Signal>& signals)
     {
      string response;
      if(!HttpRequest("GET", "/signals/pending", "", response))
        return(false);

      // Parse JSON response (simplified - in reality would use JSON library)
      // For now, assume empty array if parsing fails
      signals.Resize(0);
      return(true);
     }

   bool SendExecutionReport(const ulong ticket, const string symbol, 
                          const ENUM_ORDER_TYPE type, const double volume,
                          const double price, const string comment="")
     {
      string json;
      // In a real implementation, you'd serialize to JSON properly
      // This is simplified for the example
      json = StringFormat("{\"ticket\":%I64u,\"symbol\":\"%s\",\"type\":%d,\"volume\":%.2f,"
                         "\"price\":%.5f,\"comment\":\"%s\"}",
                         ticket, symbol, type, volume, price, comment);

      string response;
      return HttpRequest("POST", "/execution/report", json, response);
     }

   bool SendHeartbeat()
     {
      string response;
      return HttpRequest("GET", "/heartbeat/ea", "", response);
     }
  };
//+------------------------------------------------------------------+