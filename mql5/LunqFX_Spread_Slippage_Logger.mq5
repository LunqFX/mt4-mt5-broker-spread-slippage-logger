//+------------------------------------------------------------------+
//|                               LunqFX_Spread_Slippage_Logger.mq5  |
//|                                   Copyright (c) 2026, LunqFX     |
//|                                          https://lunqfx.com      |
//|  Open-source MT5 broker spread & rollover spike CSV recorder.    |
//|  Tracks min/avg/max spread per server hour & flags spike alerts. |
//|  Strictly read-only (zero orders, zero DLLs). MIT License.       |
//+------------------------------------------------------------------+
#property copyright "Copyright (c) 2026, LunqFX"
#property link      "https://lunqfx.com"
#property version   "1.00"
#property indicator_chart_window
#property indicator_plots 0

input int    InpLogIntervalSec   = 10;   // Minimum Seconds Between CSV Samples
input double InpSpikeAlertPips   = 5.0;  // Flag Spread Spike Above (Standard Pips)
input bool   InpWriteCsv         = true; // Record Live Samples to MQL5\\Files CSV
input bool   InpShowHud          = true; // Display Live Spread Statistics HUD

int      g_csvHandle   = INVALID_HANDLE;
string   g_csvFile     = "";
datetime g_lastLogTime = 0;

double   g_minSpread   = 1e9;
double   g_maxSpread   = 0.0;
double   g_sumSpread   = 0.0;
int      g_samples     = 0;
int      g_spikeCount  = 0;

double GetStandardPipSize()
  {
   string sym = _Symbol;
   StringToUpper(sym);
   if(StringFind(sym, "XAU") >= 0 || StringFind(sym, "GOLD") >= 0)
      return(0.10);
   if(_Digits == 3 || _Digits == 5)
      return(_Point * 10.0);
   return(_Point);
  }

void RecordSample()
  {
   const double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);
   const double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
   if(bid <= 0.0 || ask < bid)
      return;

   const double pipSize    = GetStandardPipSize();
   const double spreadPts  = (ask - bid) / _Point;
   const double spreadPips = (pipSize > 0.0) ? (ask - bid) / pipSize : 0.0;

   if(spreadPips < g_minSpread) g_minSpread = spreadPips;
   if(spreadPips > g_maxSpread) g_maxSpread = spreadPips;
   g_sumSpread += spreadPips;
   g_samples++;

   const bool isSpike = (spreadPips >= InpSpikeAlertPips);
   if(isSpike) g_spikeCount++;

   const datetime now = TimeCurrent();
   if(InpWriteCsv && g_csvHandle != INVALID_HANDLE && (now - g_lastLogTime >= InpLogIntervalSec))
     {
      g_lastLogTime = now;
      MqlDateTime dt;
      TimeToStruct(now, dt);
      FileWrite(g_csvHandle,
                TimeToString(now, TIME_DATE | TIME_SECONDS),
                IntegerToString(dt.hour),
                _Symbol,
                DoubleToString(bid, _Digits),
                DoubleToString(ask, _Digits),
                DoubleToString(spreadPts, 1),
                DoubleToString(spreadPips, 2),
                isSpike ? "SPIKE" : "OK");
      FileFlush(g_csvHandle);
     }

   if(InpShowHud)
     {
      const double avg = (g_samples > 0) ? (g_sumSpread / g_samples) : 0.0;
      string hud =
         "LunqFX Broker Spread Logger (MT5 — MIT Open Source)\n" +
         "---------------------------------------------------\n" +
         StringFormat("Symbol: %s | Live Spread: %.2f pips (%.0f pts)\n", _Symbol, spreadPips, spreadPts) +
         StringFormat("Session Min / Avg / Max: %.2f / %.2f / %.2f pips\n",
                      (g_minSpread < 1e8 ? g_minSpread : 0.0), avg, g_maxSpread) +
         StringFormat("Samples: %d | Spikes (>= %.1fp): %d\n", g_samples, InpSpikeAlertPips, g_spikeCount) +
         "CSV File: MQL5\\Files\\" + g_csvFile + "\n" +
         "---------------------------------------------------\n" +
         "Open-Source Tools: github.com/LunqFX";
      Comment(hud);
     }
  }

int OnInit()
  {
   IndicatorSetString(INDICATOR_SHORTNAME, "LunqFX Spread Logger");
   g_csvFile = StringFormat("LunqFX_SpreadLog_%s.csv", _Symbol);
   if(InpWriteCsv)
     {
      const bool exists = FileIsExist(g_csvFile);
      g_csvHandle = FileOpen(g_csvFile, FILE_READ | FILE_WRITE | FILE_CSV | FILE_ANSI, ',');
      if(g_csvHandle != INVALID_HANDLE)
        {
         if(exists)
            FileSeek(g_csvHandle, 0, SEEK_END);
         else
            FileWrite(g_csvHandle, "ServerTime", "Hour", "Symbol", "Bid", "Ask", "SpreadPoints", "SpreadPips", "Flag");
        }
     }
   EventSetTimer(MathMax(InpLogIntervalSec, 1));
   return(INIT_SUCCEEDED);
  }

int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
  {
   RecordSample();
   return(rates_total);
  }

void OnTimer()
  {
   RecordSample();
  }

void OnDeinit(const int reason)
  {
   EventKillTimer();
   if(g_csvHandle != INVALID_HANDLE)
     {
      FileClose(g_csvHandle);
      g_csvHandle = INVALID_HANDLE;
     }
   Comment("");
  }
//+------------------------------------------------------------------+
