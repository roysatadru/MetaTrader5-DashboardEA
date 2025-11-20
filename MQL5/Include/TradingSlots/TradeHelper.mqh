//+------------------------------------------------------------------+
//|                                        TradingSlots/TradeHelper.mqh |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>

//+------------------------------------------------------------------+
//| Trade helper class                                               |
//+------------------------------------------------------------------+
class CTradeHelper
{
private:
   CTrade          m_trade;              // Trade object
   CPositionInfo   m_position_info;      // Position information
   COrderInfo      m_order_info;         // Order information

public:
                    CTradeHelper(void);
                   ~CTradeHelper(void);

   // Trade execution methods
   bool            Buy(const string symbol, double volume, double price=0, double sl=0, double tp=0,
                       const string comment="", double deviation=0);
   bool            Sell(const string symbol, double volume, double price=0, double sl=0, double tp=0,
                        const string comment="", double deviation=0);

   // Utility methods
   double          GetFreeMargin(void);
   bool            IsTradeContextBusy(void);
   void            SetExpertMagicNumber(long magic_number);
   void            SetDeviationInPoints(int deviation_points);
   
private:
   bool            CheckOrderSendResult(ulong ticket);
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTradeHelper::CTradeHelper(void)
{
   m_trade.SetExpertMagicNumber(0);  // Will be set by caller
   m_trade.SetDeviationInPoints(10); // Default deviation
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTradeHelper::~CTradeHelper(void)
{
}

//+------------------------------------------------------------------+
//| Buy order                                                        |
//+------------------------------------------------------------------+
bool CTradeHelper::Buy(const string symbol, double volume, double price, double sl, double tp,
                      const string comment, double deviation)
{
   if(price == 0) price = SymbolInfoDouble(symbol, SYMBOL_ASK);

   m_trade.SetExpertMagicNumber(0); // Should be set by the caller
   if(deviation > 0) m_trade.SetDeviationInPoints((int)deviation);

   bool result = m_trade.Buy(symbol, volume, price, sl, tp, comment);

   if(!result)
   {
      string error_msg = "Buy order failed. Error: ";
      error_msg += IntegerToString(m_trade.ResultRetcode());
      error_msg += " - ";
      error_msg += m_trade.ResultRetcodeDescription();
      Print(error_msg);
      return false;
   }

   return CheckOrderSendResult(m_trade.ResultOrder());
}

//+------------------------------------------------------------------+
//| Sell order                                                       |
//+------------------------------------------------------------------+
bool CTradeHelper::Sell(const string symbol, double volume, double price, double sl, double tp,
                       const string comment, double deviation)
{
   if(price == 0) price = SymbolInfoDouble(symbol, SYMBOL_BID);

   m_trade.SetExpertMagicNumber(0); // Should be set by the caller
   if(deviation > 0) m_trade.SetDeviationInPoints((int)deviation);

   bool result = m_trade.Sell(symbol, volume, price, sl, tp, comment);

   if(!result)
   {
      string error_msg = "Sell order failed. Error: ";
      error_msg += IntegerToString(m_trade.ResultRetcode());
      error_msg += " - ";
      error_msg += m_trade.ResultRetcodeDescription();
      Print(error_msg);
      return false;
   }

   return CheckOrderSendResult(m_trade.ResultOrder());
}

//+------------------------------------------------------------------+
//| Check order send result                                          |
//+------------------------------------------------------------------+
bool CTradeHelper::CheckOrderSendResult(ulong ticket)
{
   if(ticket == 0)
   {
      Print("Order send failed. Error: ", IntegerToString(GetLastError()));
      return false;
   }
   
   Print("Order #", ticket, " sent successfully.");
   return true;
}

//+------------------------------------------------------------------+
//| Get free margin                                                  |
//+------------------------------------------------------------------+
double CTradeHelper::GetFreeMargin(void)
{
   return AccountInfoDouble(ACCOUNT_MARGIN_FREE);
}

//+------------------------------------------------------------------+
//| Check if trade context is busy                                   |
//+------------------------------------------------------------------+
bool CTradeHelper::IsTradeContextBusy(void)
{
    return !TerminalInfoInteger(TERMINAL_TRADE_ALLOWED);
}

//+------------------------------------------------------------------+
//| Set expert magic number                                          |
//+------------------------------------------------------------------+
void CTradeHelper::SetExpertMagicNumber(long magic_number)
{
   m_trade.SetExpertMagicNumber(magic_number);
}

//+------------------------------------------------------------------+
//| Set deviation in points                                          |
//+------------------------------------------------------------------+
void CTradeHelper::SetDeviationInPoints(int deviation_points)
{
   m_trade.SetDeviationInPoints(deviation_points);
}

//+------------------------------------------------------------------+