# Bo tròn góc mọi cửa sổ Alacritty (Windows 11 không tự bo cửa sổ không viền).
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Dwm {
    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
    public delegate bool EnumProc(IntPtr hwnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumProc cb, IntPtr lParam);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr hwnd, out uint pid);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr hwnd);
}
'@
$ids = @(Get-Process alacritty -ErrorAction SilentlyContinue | ForEach-Object Id)
[Dwm]::EnumWindows({
    param($h, $l)
    $procId = 0
    [void][Dwm]::GetWindowThreadProcessId($h, [ref]$procId)
    if ($ids -contains $procId -and [Dwm]::IsWindowVisible($h)) {
        $round = 2  # DWMWA_WINDOW_CORNER_PREFERENCE (33) = DWMWCP_ROUND
        [void][Dwm]::DwmSetWindowAttribute($h, 33, [ref]$round, 4)
    }
    $true
}, [IntPtr]::Zero) | Out-Null
