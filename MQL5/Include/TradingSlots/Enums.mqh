//+------------------------------------------------------------------+
//|                                             TradingSlots/Enums.mqh |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Strategy template types                                          |
//+------------------------------------------------------------------+
enum ENUM_STRATEGY_TEMPLATE
{
   MSS = 0,        // Market Structure Shift
   FVG = 1,        // Fair Value Gap
   OB = 2,         // Order Block
   TEST = 3        // Test/Development template
};

//+------------------------------------------------------------------+
//| Direction enum                                                  |
//+------------------------------------------------------------------+
enum ENUM_DIRECTION
{
   DIRECTION_BUY = 0,
   DIRECTION_SELL = 1
};

//+------------------------------------------------------------------+
//| Slot status states                                              |
//+------------------------------------------------------------------+
enum ENUM_SLOT_STATUS
{
   STATUS_IDLE = 0,
   STATUS_TRACKING = 1,
   STATUS_EXECUTED = 2,
   STATUS_ERROR = 3
};

//+------------------------------------------------------------------+