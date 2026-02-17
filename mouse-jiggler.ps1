# Mouse Jiggler - Prevents Windows from sleeping/locking
# Run: powershell -ExecutionPolicy Bypass -File mouse-jiggler.ps1
# Stop: Press Ctrl+C or close the window

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public class MouseJiggler {
    [DllImport("user32.dll")]
    public static extern bool SetCursorPos(int X, int Y);

    [DllImport("user32.dll")]
    public static extern bool GetCursorPos(out POINT lpPoint);

    [StructLayout(LayoutKind.Sequential)]
    public struct POINT {
        public int X;
        public int Y;
    }

    // Prevent sleep/display off without moving the mouse
    [DllImport("kernel32.dll")]
    public static extern uint SetThreadExecutionState(uint esFlags);

    public const uint ES_CONTINUOUS       = 0x80000000;
    public const uint ES_SYSTEM_REQUIRED  = 0x00000001;
    public const uint ES_DISPLAY_REQUIRED = 0x00000002;
}
"@

$intervalSeconds = 60

Write-Host "Mouse Jiggler started. Interval: ${intervalSeconds}s" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop." -ForegroundColor Yellow
Write-Host ""

try {
    while ($true) {
        # Tell Windows the system and display are in use
        [MouseJiggler]::SetThreadExecutionState(
            [MouseJiggler]::ES_CONTINUOUS -bor
            [MouseJiggler]::ES_SYSTEM_REQUIRED -bor
            [MouseJiggler]::ES_DISPLAY_REQUIRED
        ) | Out-Null

        # Move mouse 1px and back so activity is registered
        $pos = New-Object MouseJiggler+POINT
        [MouseJiggler]::GetCursorPos([ref]$pos) | Out-Null

        [MouseJiggler]::SetCursorPos($pos.X + 1, $pos.Y) | Out-Null
        Start-Sleep -Milliseconds 50
        [MouseJiggler]::SetCursorPos($pos.X, $pos.Y) | Out-Null

        $ts = Get-Date -Format "HH:mm:ss"
        Write-Host "[$ts] Jiggled" -ForegroundColor DarkGray

        Start-Sleep -Seconds $intervalSeconds
    }
}
finally {
    # Restore default sleep behavior on exit
    [MouseJiggler]::SetThreadExecutionState([MouseJiggler]::ES_CONTINUOUS) | Out-Null
    Write-Host "`nMouse Jiggler stopped. Normal sleep behavior restored." -ForegroundColor Red
}
