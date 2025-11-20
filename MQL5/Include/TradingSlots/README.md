# MQL5 Dashboard EA - Trading Dashboard with 4 Slots

## Overview
This Expert Advisor provides a comprehensive graphical user interface (GUI) dashboard that allows users to independently track 4 separate trading setups on a single chart. Each slot can be configured with different strategy templates and directions, and can be started/stopped independently.

## Features
- 4 independent trading slots with dedicated UI controls
- Strategy template selection (MSS, FVG, OB, TEST)
- Direction selection (Buy/Sell)
- Start/Stop toggle for each slot
- Real-time status monitoring
- Automatic trade execution when entry conditions are met
- Automatic stop after trade execution

## Architecture

### Class Structure
- **CDashboard**: Main dashboard class inheriting from CAppDialog
  - Contains 4 CTraderSlot objects
  - Handles main event processing
  - Manages UI layout and positioning

- **CTraderSlot**: Encapsulates logic for a single trading setup
  - UI elements: Strategy combo, Direction combo, Start/Stop button, Status label
  - State management: IsTracking flag
  - Template-specific entry logic
  - Trade execution via CTrade

### Enum Definitions
- **ENUM_STRATEGY_TEMPLATE**: MSS, FVG, OB, TEST
- **ENUM_DIRECTION**: Buy, Sell
- **ENUM_SLOT_STATUS**: Idle, Tracking, Executed, Error

### File Structure
```
MQL5/
├── Experts/
│   └── DashboardEA.mq5 (Main EA file)
└── Include/
    └── TradingSlots/
        ├── CTraderSlot.mqh (CTraderSlot class)
        ├── Enums.mqh (All enum definitions)
        └── TradeHelper.mqh (CTrade wrapper functions)
```

## Strategy Templates

### MSS (Market Structure Shift)
- Placeholder logic for high/low detection
- Buy: Current high breaks previous high
- Sell: Current low breaks previous low

### FVG (Fair Value Gap)
- Detects gaps between price bars
- Buy: Middle bar's low is higher than both adjacent bars' highs
- Sell: Middle bar's high is lower than both adjacent bars' lows

### OB (Order Block)
- Detects order blocks based on strong directional moves
- Follows strong move with consolidation pattern

### TEST
- Simple test logic that triggers every 10 bars

## Usage Instructions

1. Attach the DashboardEA.mq5 to any chart
2. The dashboard will appear in the top-right corner of the chart
3. For each slot:
   - Select a strategy template from the dropdown
   - Select direction (Buy/Sell)
   - Click "Start" to begin tracking
   - The status will show "Tracking..." when active
   - When entry conditions are met, a trade will be executed automatically
   - The slot will automatically switch to "Stop" mode after trade execution

## Configuration
- Default lot size: 0.01
- Default deviation: 10 points
- Magic number: 1000 + slot_number

## Error Handling
- Comprehensive error checking for trade execution
- Status indicators for each slot
- Detailed logging to Experts Journal

## Customization
- Modify the CheckMSS(), CheckFVG(), CheckOB() methods in CTraderSlot.mqh to implement your own logic
- Adjust lot sizes, stop losses, and take profits in the ExecuteTrade() method
- Extend with additional strategy templates by adding to the enum and switch-case structure

## Performance Notes
- The EA uses debouncing to avoid excessive processing on each tick
- UI updates are optimized to only update changed elements
- Memory is properly managed with appropriate cleanup in OnDeinit()

## Troubleshooting
- If the dashboard doesn't appear, ensure that "Allow Algo Trading" is enabled
- Check the Experts Journal for any error messages
- Verify that the required include files are in the correct location