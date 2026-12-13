# CC26 Crash & Diagnostic Logger

Auto-closing background diagnostic & crash logger for **Cricket Captain 2026** (`cc26-studio-mod`).

## How to Use
1. Download **`cc26-crash-logger-v1.0.0.zip`** from the [Releases](https://github.com/yogeshsidher/cc26-crash-logger/releases/tag/v1.0.0) page.
2. Extract **`run_logger.cmd`**, **`cc26_logger_bg.ps1`**, and **`collect_logs.cmd`** into your **Cricket Captain 2026** folder (next to `CricketCaptain.exe`).
3. Double-click **`run_logger.cmd`** — it runs silently in the background and waits for `CricketCaptain.exe`.
4. Start **Cricket Captain 2026** and reproduce the issue/crash.
5. When the game closes or crashes, the logger automatically collects:
   - `cc26_logs/session_env.log` (Windows, CPU, GPU, `SDL2.dll` / `SDL2_orig.dll` sizes & SHA256)
   - `cc26_logs/diag_trace.log` (DLL attach, `exe_base`, hook errors)
   - `cc26_logs/last_crash.txt` (Vectored Exception Handler crash details)
   - `cc26_logs/windows_crash_event.txt` (Windows Event Viewer ID `1000`/`1001` crash event)

   bundles them into **`cc26_crash_report.zip`**, and closes itself automatically.
6. Upload **`cc26_crash_report.zip`** in [GitHub Issues](https://github.com/yogeshsidher/cc26-crash-logger/issues).

*(You can also double-click `collect_logs.cmd` manually at any time to zip existing logs.)*
