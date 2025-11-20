//+------------------------------------------------------------------+
//|                                      TradingSlots/DashboardConfig.mqh |
//|                                   Copyright 2025, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, MetaQuotes Ltd."
#property link      "https://www.mql5.com"
#property version   "1.00"

//+------------------------------------------------------------------+
//| Dashboard configuration settings                                 |
//+------------------------------------------------------------------+
class CDashboardConfig
{
private:
   double        m_default_lot_size;           // Default lot size for trades
   int           m_default_deviation;          // Default deviation in points
   int           m_dashboard_width;            // Width of dashboard window
   int           m_dashboard_height;           // Height of dashboard window
   int           m_slot_height;                // Height of each slot
   int           m_refresh_interval;           // UI refresh interval in milliseconds

public:
                    CDashboardConfig(void);
                   ~CDashboardConfig(void);
   
   // Getters
   double          GetDefaultLotSize(void) const { return m_default_lot_size; }
   int             GetDefaultDeviation(void) const { return m_default_deviation; }
   int             GetDashboardWidth(void) const { return m_dashboard_width; }
   int             GetDashboardHeight(void) const { return m_dashboard_height; }
   int             GetSlotHeight(void) const { return m_slot_height; }
   int             GetRefreshInterval(void) const { return m_refresh_interval; }
   
   // Setters
   void            SetDefaultLotSize(double lot_size) { m_default_lot_size = lot_size; }
   void            SetDefaultDeviation(int deviation) { m_default_deviation = deviation; }
   void            SetDashboardWidth(int width) { m_dashboard_width = width; }
   void            SetDashboardHeight(int height) { m_dashboard_height = height; }
   void            SetSlotHeight(int height) { m_slot_height = height; }
   void            SetRefreshInterval(int interval) { m_refresh_interval = interval; }
   
   // Load from file or use defaults
   bool            LoadConfig(const string filename = "");
   bool            SaveConfig(const string filename = "");
};

//+------------------------------------------------------------------+
//| Constructor                                                      |
//+------------------------------------------------------------------+
CDashboardConfig::CDashboardConfig(void) :
   m_default_lot_size(0.01),
   m_default_deviation(10),
   m_dashboard_width(1000),
   m_dashboard_height(600),
   m_slot_height(120),
   m_refresh_interval(500)
{
}

//+------------------------------------------------------------------+
//| Destructor                                                       |
//+------------------------------------------------------------------+
CDashboardConfig::~CDashboardConfig(void)
{
}

//+------------------------------------------------------------------+
//| Load configuration from file                                     |
//+------------------------------------------------------------------+
bool CDashboardConfig::LoadConfig(const string filename)
{
   string config_file = filename;
   if(config_file == "")
      config_file = "DashboardEA_Config.txt";
   
   int handle = FileOpen(config_file, FILE_READ | FILE_TXT);
   if(handle == INVALID_HANDLE)
   {
      // Use defaults if file doesn't exist
      Print("Config file not found, using defaults");
      return true;
   }
   
   // Read configuration values
   if(FileIsEnding(handle))
   {
      FileClose(handle);
      Print("Config file is empty, using defaults");
      return true;
   }
   
   // Read values into temporary variables
   double temp_lot_size = StringToDouble(FileReadString(handle));
   int temp_deviation = (int)StringToInteger(FileReadString(handle));
   int temp_width = (int)StringToInteger(FileReadString(handle));
   int temp_height = (int)StringToInteger(FileReadString(handle));
   int temp_slot_height = (int)StringToInteger(FileReadString(handle));
   int temp_refresh_interval = (int)StringToInteger(FileReadString(handle));
   
   FileClose(handle);
   
   // Validate loaded values and only use them if they're valid
   // If any critical value is 0 or negative, keep using defaults
   if(temp_width > 0 && temp_height > 0)
   {
      m_dashboard_width = temp_width;
      m_dashboard_height = temp_height;
      Print("Loaded dashboard size from config: ", temp_width, "x", temp_height);
   }
   else
   {
      Print("Invalid dashboard size in config (", temp_width, "x", temp_height, "), using defaults: ", m_dashboard_width, "x", m_dashboard_height);
   }
   
   if(temp_lot_size > 0)
      m_default_lot_size = temp_lot_size;
      
   if(temp_deviation > 0)
      m_default_deviation = temp_deviation;
      
   if(temp_slot_height > 0)
      m_slot_height = temp_slot_height;
      
   if(temp_refresh_interval > 0)
      m_refresh_interval = temp_refresh_interval;
   
   return true;
}

//+------------------------------------------------------------------+
//| Save configuration to file                                       |
//+------------------------------------------------------------------+
bool CDashboardConfig::SaveConfig(const string filename)
{
   string config_file = filename;
   if(config_file == "")
      config_file = "DashboardEA_Config.txt";
   
   int handle = FileOpen(config_file, FILE_WRITE | FILE_TXT);
   if(handle == INVALID_HANDLE)
   {
      Print("Could not create config file: ", config_file);
      return false;
   }
   
   FileWriteString(handle, DoubleToString(m_default_lot_size, 2) + "\n");
   FileWriteString(handle, IntegerToString(m_default_deviation) + "\n");
   FileWriteString(handle, IntegerToString(m_dashboard_width) + "\n");
   FileWriteString(handle, IntegerToString(m_dashboard_height) + "\n");
   FileWriteString(handle, IntegerToString(m_slot_height) + "\n");
   FileWriteString(handle, IntegerToString(m_refresh_interval) + "\n");
   
   FileClose(handle);
   
   return true;
}

//+------------------------------------------------------------------+