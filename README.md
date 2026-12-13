# CC26 Crash & Diagnostic Logger

Lightweight diagnostic & crash-dump logger for **Cricket Captain 2026** (cc26-studio-mod).

## What It Logs
- **cc26_logs/diag_trace.log**: Records DLL_PROCESS_ATTACH, SDL2_orig.dll forwarding, exe_base address, any hook creation/enable failures, and crash summaries.
- **cc26_logs/last_crash.txt**: Captures fatal exceptions (ACCESS_VIOLATION, DIVIDE_BY_ZERO, ILLEGAL_INSTRUCTION, STACK_OVERFLOW) with ip, exe_rva, target address, and active simulation state (sim_active, op, scr, year, day).

## Collecting Logs (For Users)
Run **collect_logs.cmd** inside your Cricket Captain 2026 folder to package cc26_logs/diag_trace.log and cc26_logs/last_crash.txt into cc26_crash_report.zip so you can attach it to a GitHub issue.
