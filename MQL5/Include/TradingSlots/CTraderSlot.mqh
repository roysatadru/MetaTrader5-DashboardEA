//+------------------------------------------------------------------+
//|                                       TradingSlots/CTraderSlot.mqh |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Controls\Dialog.mqh>
#include <Controls\Button.mqh>
#include <Controls\Label.mqh>
#include <Controls\ComboBox.mqh>
#include <Controls\Edit.mqh>

#include "Enums.mqh"
#include "TradeHelper.mqh"
#include "DashboardConfig.mqh"

// Forward declaration
class CDashboard;

//+------------------------------------------------------------------+
//| Trader slot class                                                |
//+------------------------------------------------------------------+
class CTraderSlot
{
private:
   int                        m_slot_number;                    // Slot number (0-3)
   ENUM_STRATEGY_TEMPLATE     m_current_template;               // Current strategy template
   ENUM_DIRECTION             m_direction;                      // Direction (buy/sell)
   bool                       m_is_tracking;                    // Tracking state
   string                     m_symbol;                         // Trading symbol
   double                     m_lot_size;                       // Lot size for trades
   int                        m_deviation;                      // Deviation in points
   CDashboard                *m_parent;                         // Parent dashboard reference

   // UI Elements
   CComboBox                 *m_strategy_combo;                // Strategy selection combo
   CComboBox                 *m_direction_combo;               // Direction selection combo
   CButton                   *m_start_stop_button;             // Start/Stop button
   CLabel                    *m_status_label;                  // Status label

   // Trade helper
   CTradeHelper               m_trade_helper;                  // Trade execution helper

   // Static variables
   static int                 s_bar_count[4];                   // Static array for bar counting

public:
                    CTraderSlot(void);
                   ~CTraderSlot(void);
   
   // Initialization and setup
   bool            Create(int slot_number, CDashboard *parent);
   void            Destroy(void);
   
   // Main methods
   bool            CheckEntry(void);                           // Check entry conditions based on template
   void            ExecuteTrade(void);                         // Execute trade when entry is detected
   void            OnStartStop(void);                          // Toggle tracking state
   void            UpdateUI(void);                             // Update UI elements based on state
   void            UpdateStatus(ENUM_SLOT_STATUS status);      // Update status label
   
   // Getters
   bool            IsTracking(void) const { return m_is_tracking; }
   int             GetSlotNumber(void) const { return m_slot_number; }
   ENUM_STRATEGY_TEMPLATE GetTemplate(void) const { return m_current_template; }
   
   // UI event handling
   bool            OnEvent(const int id, const long &lparam, const double &dparam, const string &sparam);
   
private:
   // Template-specific logic methods
   bool            CheckMSS(void);                             // Market Structure Shift logic
   bool            CheckFVG(void);                             // Fair Value Gap logic
   bool            CheckOB(void);                              // Order Block logic
   bool            CheckTEST(void);                            // Test template logic
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CTraderSlot::CTraderSlot(void) :
   m_slot_number(-1),
   m_current_template(MSS),
   m_direction(DIRECTION_BUY),
   m_is_tracking(false),
   m_symbol(_Symbol),
   m_lot_size(0.01),
   m_deviation(10),
   m_parent(NULL),
   m_strategy_combo(NULL),
   m_direction_combo(NULL),
   m_start_stop_button(NULL),
   m_status_label(NULL)
{
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CTraderSlot::~CTraderSlot(void)
{
   Destroy();
}

//+------------------------------------------------------------------+
//| Create slot with UI elements                                     |
//+------------------------------------------------------------------+
bool CTraderSlot::Create(int slot_number, CDashboard *parent)
{
    m_slot_number = slot_number;
    m_parent = parent;
    m_is_tracking = false;

    // Initialize UI elements
    m_strategy_combo = new CComboBox();
    m_direction_combo = new CComboBox();
    m_start_stop_button = new CButton();
    m_status_label = new CLabel();

    if(!m_strategy_combo || !m_direction_combo || !m_start_stop_button || !m_status_label)
    {
       Print("Failed to create UI elements for slot ", slot_number);
       return false;
    }

    // Calculate Y positions based on slot number (increased slot height for better visibility)
    int slot_height = 120;
    int y_offset = 30 + slot_number * slot_height;  // Starting Y position for this slot

    // Set up strategy combo box (wider and taller for better visibility)
    string strategy_combo_name = "StrategyCombo" + IntegerToString(slot_number);
    if(!m_strategy_combo.Create(0, strategy_combo_name, 0, 20, y_offset, 200, y_offset + 40))
    {
       Print("Failed to create strategy combo for slot ", slot_number);
       return false;
    }

    // Add strategy options
    m_strategy_combo.ItemAdd("MSS");
    m_strategy_combo.ItemAdd("FVG");
    m_strategy_combo.ItemAdd("OB");
    m_strategy_combo.ItemAdd("TEST");

    // Set initial selection
    m_strategy_combo.Select(0);

    // Set up direction combo box (wider and taller for better visibility)
    string direction_combo_name = "DirectionCombo" + IntegerToString(slot_number);
    if(!m_direction_combo.Create(0, direction_combo_name, 0, 220, y_offset, 360, y_offset + 40))
    {
       Print("Failed to create direction combo for slot ", slot_number);
       return false;
    }

    // Add direction options
    m_direction_combo.ItemAdd("Buy");
    m_direction_combo.ItemAdd("Sell");

    // Set initial selection
    m_direction_combo.Select(0);

    // Set up start/stop button (larger button for better usability)
    string start_stop_button_name = "StartStopButton" + IntegerToString(slot_number);
    if(!m_start_stop_button.Create(0, start_stop_button_name, 0, 380, y_offset, 520, y_offset + 40))
    {
       Print("Failed to create start/stop button for slot ", slot_number);
       return false;
    }
    m_start_stop_button.Text("Start");

    // Set up status label (larger area for status text)
    string status_label_name = "StatusLabel" + IntegerToString(slot_number);
    if(!m_status_label.Create(0, status_label_name, 0, 540, y_offset, 950, y_offset + 40))
    {
       Print("Failed to create status label for slot ", slot_number);
       return false;
    }
    m_status_label.Text("Idle");

    // Add all elements to the parent dialog
    bool addResult = true;
    addResult &= (*m_parent).Add(m_strategy_combo);
    addResult &= (*m_parent).Add(m_direction_combo);
    addResult &= (*m_parent).Add(m_start_stop_button);
    addResult &= (*m_parent).Add(m_status_label);

    if(!addResult)
    {
       Print("Failed to add UI elements to parent for slot ", slot_number);
       return false;
    }

    // Update UI to reflect initial state
    UpdateUI();

    return true;
}

//+------------------------------------------------------------------+
//| Destroy slot and UI elements                                     |
//+------------------------------------------------------------------+
void CTraderSlot::Destroy(void)
{
   if(m_strategy_combo)
   {
      delete m_strategy_combo;
      m_strategy_combo = NULL;
   }
   
   if(m_direction_combo)
   {
      delete m_direction_combo;
      m_direction_combo = NULL;
   }
   
   if(m_start_stop_button)
   {
      delete m_start_stop_button;
      m_start_stop_button = NULL;
   }
   
   if(m_status_label)
   {
      delete m_status_label;
      m_status_label = NULL;
   }
}

//+------------------------------------------------------------------+
//| Check entry conditions based on current template                 |
//+------------------------------------------------------------------+
bool CTraderSlot::CheckEntry(void)
{
   if(!m_is_tracking)
      return false;
   
   // Get current direction from combo box
   int current_direction_index = (int)m_direction_combo.Value();
   if(current_direction_index == 0)
      m_direction = DIRECTION_BUY;
   else
      m_direction = DIRECTION_SELL;
   
   // Switch-case for template-specific logic
   switch(m_current_template)
   {
      case MSS:
         return CheckMSS();
      case FVG:
         return CheckFVG();
      case OB:
         return CheckOB();
      case TEST:
         return CheckTEST();
      default:
         return false;
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Execute trade when entry condition is met                        |
//+------------------------------------------------------------------+
void CTraderSlot::ExecuteTrade(void)
{
   if(!m_is_tracking)
      return;

   // Set the magic number for this slot
   m_trade_helper.SetExpertMagicNumber(1000 + m_slot_number);
   m_trade_helper.SetDeviationInPoints(m_deviation);

   bool trade_result = false;

   if(m_direction == DIRECTION_BUY)
   {
      trade_result = m_trade_helper.Buy(m_symbol, m_lot_size, 0, 0, 0, "DashboardEA_Slot" + IntegerToString(m_slot_number), m_deviation);
   }
   else
   {
      trade_result = m_trade_helper.Sell(m_symbol, m_lot_size, 0, 0, 0, "DashboardEA_Slot" + IntegerToString(m_slot_number), m_deviation);
   }

   if(trade_result)
   {
      // Trade executed successfully, stop tracking
      m_is_tracking = false;
      UpdateStatus(STATUS_EXECUTED);
      UpdateUI();

      Print("Trade executed successfully for slot ", m_slot_number, " - ", (m_direction == DIRECTION_BUY ? "BUY" : "SELL"));
   }
   else
   {
      // Trade failed, keep tracking but show error
      UpdateStatus(STATUS_ERROR);
      Print("Trade execution failed for slot ", m_slot_number, ". Error: ", GetLastError());
   }
}

//+------------------------------------------------------------------+
//| Toggle tracking state                                              |
//+------------------------------------------------------------------+
void CTraderSlot::OnStartStop(void)
{
   m_is_tracking = !m_is_tracking;

   if(m_is_tracking)
   {
      // Get current template from combo box
      int current_template_index = (int)m_strategy_combo.Value();
      m_current_template = (ENUM_STRATEGY_TEMPLATE)current_template_index;

      // Get current direction from combo box
      int current_direction_index = (int)m_direction_combo.Value();
      m_direction = (ENUM_DIRECTION)current_direction_index;

      // Get configuration values from parent
      if(m_parent != NULL)
      {
         CDashboardConfig* config = (*m_parent).GetConfig();
         m_lot_size = (*config).GetDefaultLotSize();
         m_deviation = (*config).GetDefaultDeviation();
      }

      UpdateStatus(STATUS_TRACKING);
   }
   else
   {
      UpdateStatus(STATUS_IDLE);
   }

   UpdateUI();
}

//+------------------------------------------------------------------+
//| Update UI elements based on current state                        |
//+------------------------------------------------------------------+
void CTraderSlot::UpdateUI(void)
{
   if(m_start_stop_button)
   {
      if(m_is_tracking)
      {
         m_start_stop_button.Text("Stop");
      }
      else
      {
         m_start_stop_button.Text("Start");
      }
   }
}

//+------------------------------------------------------------------+
//| Update status label                                              |
//+------------------------------------------------------------------+
void CTraderSlot::UpdateStatus(ENUM_SLOT_STATUS status)
{
   if(!m_status_label)
      return;

   string status_text = "";

   switch(status)
   {
      case STATUS_IDLE:
         status_text = "Idle";
         break;
      case STATUS_TRACKING:
         status_text = "Tracking...";
         break;
      case STATUS_EXECUTED:
         status_text = "Executed";
         break;
      case STATUS_ERROR:
         status_text = "Error";
         break;
      default:
         status_text = "Unknown";
         break;
   }

   m_status_label.Text(status_text);
}

//+------------------------------------------------------------------+
//| Handle UI events                                                 |
//+------------------------------------------------------------------+
bool CTraderSlot::OnEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
    // Check if this is a CLICK event for any of our controls
    if(id == CHARTEVENT_CUSTOM + ON_CLICK)
    {
       if(m_strategy_combo && lparam == m_strategy_combo.Id())
       {
          // Strategy combo changed
          m_current_template = (ENUM_STRATEGY_TEMPLATE)m_strategy_combo.Value();
          if(!m_is_tracking) // Only update status if not currently tracking
             UpdateStatus(STATUS_IDLE);
          return true;
       }

       if(m_direction_combo && lparam == m_direction_combo.Id())
       {
          // Direction combo changed
          m_direction = (ENUM_DIRECTION)m_direction_combo.Value();
          if(!m_is_tracking) // Only update status if not currently tracking
             UpdateStatus(STATUS_IDLE);
          return true;
       }
       
       if(m_start_stop_button && lparam == m_start_stop_button.Id())
       {
          // Start/Stop button clicked
          OnStartStop();
          return true;
       }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Market Structure Shift logic                                     |
//+------------------------------------------------------------------+
bool CTraderSlot::CheckMSS(void)
{
   // Placeholder MSS logic - user can implement their own high/low detection
   // This is a basic example that checks for price movement patterns
   
   // Get current and previous bars
   double high = iHigh(m_symbol, PERIOD_CURRENT, 1);
   double low = iLow(m_symbol, PERIOD_CURRENT, 1);
   double prev_high = iHigh(m_symbol, PERIOD_CURRENT, 2);
   double prev_low = iLow(m_symbol, PERIOD_CURRENT, 2);
   
   if(m_direction == DIRECTION_BUY)
   {
      // MSS Buy: Current high breaks previous high
      return (high > prev_high);
   }
   else
   {
      // MSS Sell: Current low breaks previous low
      return (low < prev_low);
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Fair Value Gap logic                                             |
//+------------------------------------------------------------------+
bool CTraderSlot::CheckFVG(void)
{
   // Placeholder FVG logic
   // FVG: When price moves creating a gap between high and low of consecutive bars
   
   double high0 = iHigh(m_symbol, PERIOD_CURRENT, 0);
   double low0 = iLow(m_symbol, PERIOD_CURRENT, 0);
   double high1 = iHigh(m_symbol, PERIOD_CURRENT, 1);
   double low1 = iLow(m_symbol, PERIOD_CURRENT, 1);
   double high2 = iHigh(m_symbol, PERIOD_CURRENT, 2);
   double low2 = iLow(m_symbol, PERIOD_CURRENT, 2);
   
   if(m_direction == DIRECTION_BUY)
   {
      // FVG Up: middle bar's low is higher than both adjacent bars' highs
      return (low1 > high0 && low1 > high2);
   }
   else
   {
      // FVG Down: middle bar's high is lower than both adjacent bars' lows
      return (high1 < low0 && high1 < low2);
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Order Block logic                                                |
//+------------------------------------------------------------------+
bool CTraderSlot::CheckOB(void)
{
   // Placeholder OB logic
   // Order Block: A strong directional move followed by consolidation
   
   double close0 = iClose(m_symbol, PERIOD_CURRENT, 0);
   double close1 = iClose(m_symbol, PERIOD_CURRENT, 1);
   double close2 = iClose(m_symbol, PERIOD_CURRENT, 2);
   double high1 = iHigh(m_symbol, PERIOD_CURRENT, 1);
   double low1 = iLow(m_symbol, PERIOD_CURRENT, 1);
   double range1 = high1 - low1;
   
   // Detect strong move (large range)
   double avg_range = (iHigh(m_symbol, PERIOD_CURRENT, 1) - iLow(m_symbol, PERIOD_CURRENT, 1) +
                       iHigh(m_symbol, PERIOD_CURRENT, 2) - iLow(m_symbol, PERIOD_CURRENT, 2) +
                       iHigh(m_symbol, PERIOD_CURRENT, 3) - iLow(m_symbol, PERIOD_CURRENT, 3)) / 3.0;
   
   if(m_direction == DIRECTION_BUY)
   {
      // Strong bullish bar followed by consolidation
      return (range1 > avg_range * 1.5 && close1 > close2 && close0 < high1);
   }
   else
   {
      // Strong bearish bar followed by consolidation
      return (range1 > avg_range * 1.5 && close1 < close2 && close0 > low1);
   }
   
   return false;
}

//+------------------------------------------------------------------+
//| Test template logic                                              |
//+------------------------------------------------------------------+
bool CTraderSlot::CheckTEST(void)
{
   // Simple test logic - every 10 bars
   s_bar_count[m_slot_number]++;

   if(s_bar_count[m_slot_number] >= 10)
   {
      s_bar_count[m_slot_number] = 0;
      return true;
   }

   return false;
}

//+------------------------------------------------------------------+
// Define static member variables
int CTraderSlot::s_bar_count[4] = {0, 0, 0, 0};  // Initialize static array

