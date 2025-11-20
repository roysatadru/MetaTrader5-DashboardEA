//+------------------------------------------------------------------+
//|                                             DashboardEA.mq5 |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"
#property strict

#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Controls\Dialog.mqh>
#include <Controls\Button.mqh>
#include <Controls\Label.mqh>
#include <Controls\ComboBox.mqh>
#include <Controls\Edit.mqh>

#include "..\Include\TradingSlots\Enums.mqh"
#include "..\Include\TradingSlots\CTraderSlot.mqh"
#include "..\Include\TradingSlots\TradeHelper.mqh"
#include "..\Include\TradingSlots\DashboardConfig.mqh"

//+------------------------------------------------------------------+
//| Dashboard class inheriting from CAppDialog                       |
//+------------------------------------------------------------------+
class CDashboard : public CAppDialog
{
private:
   CTraderSlot                m_slots[4];                       // Array of trader slots
   string                     m_symbol;                         // Trading symbol
   datetime                   m_last_tick_time;                 // Last tick time for debouncing
   CDashboardConfig           m_config;                         // Dashboard configuration

public:
                    CDashboard(void);
                   ~CDashboard(void);

   // MQL5 standard methods
   virtual bool    Initialize(void);
   virtual void    Deinitialize(const int reason);
   virtual void    ProcessTick(void);
   virtual void    HandleChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam);

   // UI methods
   virtual bool    Create(const long chart, const string name, const int subwin, const int x1, const int y1, const int x2, const int y2);
   virtual bool    OnEvent(const int id, const long &lparam, const double &dparam, const string &sparam);

   // Utility methods
   void            RefreshSlots(void);

   // Getters
   CDashboardConfig* GetConfig(void) { return &m_config; }
};

//+------------------------------------------------------------------+
//| Global variables                                                 |
//+------------------------------------------------------------------+
CDashboard ExtDashboard;

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDashboard::CDashboard(void) : 
   m_symbol(_Symbol),
   m_last_tick_time(0)
{
   // Initialize slots
   for(int i = 0; i < 4; i++)
   {
      // We'll initialize the slots in OnInit after the dialog is created
   }
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDashboard::~CDashboard(void)
{
}

//+------------------------------------------------------------------+
//| Create dialog                                                    |
//+------------------------------------------------------------------+
bool CDashboard::Create(const long chart, const string name, const int subwin, const int x1, const int y1, const int x2, const int y2)
{
   if(!CAppDialog::Create(chart, name, subwin, x1, y1, x2, y2))
      return false;
   
   // Set dialog properties
   // CAppDialog::Text("Trading Dashboard - 4 Slots"); // Removed as per instruction
   // CAppDialog::ColorBackground(clrLightGray); // Removed as per instruction
   
   return true;
}

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
bool CDashboard::Initialize()
{
   // Load configuration
   m_config.LoadConfig();

   // Create the main dialog window at top right of chart
   int width = m_config.GetDashboardWidth();
   int height = m_config.GetDashboardHeight();

   // Position at top right of chart
   int chart_width = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
   int x_pos = chart_width - width - 20;  // 20px from right edge
   int y_pos = 50;                        // 50px from top

   if(!Create(0, "DashboardEA", 0, x_pos, y_pos, x_pos + width, y_pos + height))
   {
      Print("Failed to create dashboard dialog");
      return false;
   }

   // Initialize each slot
   for(int i = 0; i < 4; i++)
   {
      if(!m_slots[i].Create(i, GetPointer(this)))
      {
         Print("Failed to create slot ", i);
         return false;
      }
   }

   // CRITICAL: Call Run() to make the dialog visible and assign IDs to controls
   if(!Run())
   {
      Print("Failed to run dashboard dialog");
      return false;
   }

   // Set initial state
   m_last_tick_time = 0;

   Print("DashboardEA initialized successfully with 4 trading slots");
   Print("Configuration loaded - Width: ", width, ", Height: ", height);

   return true;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void CDashboard::Deinitialize(const int reason)
{
   // Clean up slots
   for(int i = 0; i < 4; i++)
   {
      m_slots[i].Destroy();
   }
   
   // Destroy the dialog
   Destroy();
   
   Print("DashboardEA deinitialized. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void CDashboard::ProcessTick(void)
{
   // Debounce to avoid excessive processing on each tick
   if(m_last_tick_time == TimeCurrent())
      return;
   
   m_last_tick_time = TimeCurrent();
   
   // Check each slot for entry conditions
   for(int i = 0; i < 4; i++)
   {
      if(m_slots[i].IsTracking())
      {
         if(m_slots[i].CheckEntry())
         {
            m_slots[i].ExecuteTrade();
         }
      }
   }
   
   // Refresh the dialog periodically to ensure UI stays responsive
   RefreshSlots();
}

//+------------------------------------------------------------------+
//| Chart event handler                                              |
//+------------------------------------------------------------------+
void CDashboard::HandleChartEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   // Handle chart events (mouse clicks, keyboard, etc.)
   if(id == CHARTEVENT_CHART_CHANGE)
   {
      // Chart properties changed, potentially resize/reposition dialog
      int chart_width = (int)ChartGetInteger(0, CHART_WIDTH_IN_PIXELS, 0);
      int x_pos = chart_width - 800 - 20;  // Keep at top right
      int y_pos = 50;

      // For CAppDialog, recreate with new parameters or adjust position
      // The dialog will automatically update position if properly implemented
      // We can trigger a UI refresh if needed
      RefreshSlots();
   }
   
   // Pass event to dialog's event handling
   // CAppDialog::OnChartEvent(id, lparam, dparam, sparam); // Removed as per instruction
   ChartEvent(id, lparam, dparam, sparam); // Added as per instruction
}

//+------------------------------------------------------------------+
//| Event handler for dialog and child elements                      |
//+------------------------------------------------------------------+
bool CDashboard::OnEvent(const int id, const long &lparam, const double &dparam, const string &sparam)
{
   // Check if the event is for one of our slots
   for(int i = 0; i < 4; i++)
   {
      if(m_slots[i].OnEvent(id, lparam, dparam, sparam))
         return true;
   }
   
   // Handle other dialog events if needed
   return CAppDialog::OnEvent(id, lparam, dparam, sparam);
}

//+------------------------------------------------------------------+
//| Refresh slots UI periodically                                    |
//+------------------------------------------------------------------+
void CDashboard::RefreshSlots(void)
{
   // This method can be used to refresh UI elements periodically
   // Currently not needed as UI updates happen in response to events
}

//+------------------------------------------------------------------+
//| Global MQL5 Event Handler Functions                              |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
int OnInit()
{
   if(!ExtDashboard.Initialize())
      return INIT_FAILED;
   
   return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   ExtDashboard.Deinitialize(reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick()
{
   ExtDashboard.ProcessTick();
}

//+------------------------------------------------------------------+
//| ChartEvent function                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
{
   ExtDashboard.HandleChartEvent(id, lparam, dparam, sparam);
}

//+------------------------------------------------------------------+