//+------------------------------------------------------------------+
//|                                        TestConfigReading.mq5 |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

#include "..\Include\TradingSlots\DashboardConfig.mqh"

//+------------------------------------------------------------------+
//| Script program start function                                    |
//+------------------------------------------------------------------+
void OnStart()
{
   CDashboardConfig config;
   
   if(config.LoadConfig())
   {
      Print("Configuration loaded successfully:");
      Print("Default lot size: ", config.GetDefaultLotSize());
      Print("Default deviation: ", config.GetDefaultDeviation());
      Print("Dashboard width: ", config.GetDashboardWidth());
      Print("Dashboard height: ", config.GetDashboardHeight());
      Print("Slot height: ", config.GetSlotHeight());
      Print("Refresh interval: ", config.GetRefreshInterval());
   }
   else
   {
      Print("Failed to load configuration");
   }
}
//+------------------------------------------------------------------+