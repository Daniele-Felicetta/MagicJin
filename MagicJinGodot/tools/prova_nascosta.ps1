param(
  [string]$GodotArgs,                 # argomenti del motore, poi "--" e gli argomenti del gioco (vedi README)
  [int]$TimeoutSec = 60,
  [string]$Log = "$env:TEMP\magicjin_prova.log",
  [string]$Project = (Split-Path -Parent $PSScriptRoot),
  [string]$Exe = "",                  # predefinito: Godot sul Desktop (con -Esportato: Esportato\MagicJin.exe del progetto)
  [switch]$Esportato,                 # prova il gioco esportato: niente --path, cartella di lavoro = -Cwd
  [string]$Cwd = "",                  # cartella di lavoro (con -Esportato li' finiscono 'shots' e simili; predefinita %TEMP%\magicjin_prova)
  [int]$TitoloDopo = 0,               # se > 0: dopo questi secondi scrive i titoli delle finestre del gioco (per vedere se c'e' "(DEBUG)")
  [string]$Filter = "RESULT|\[bot\]|fps|scatto|====|scheda|schermo|finestra:|cpu:|SCRIPT ERROR|ERROR|WARNING|\[dev\]|DESKTOP|frames="
)
# Esempio:  powershell -File tools/prova_nascosta.ps1 -GodotArgs "--disable-vsync -- --play --bot=auto --god --mute --perf=60"
# Gioco esportato:  powershell -File tools/prova_nascosta.ps1 -Esportato -TitoloDopo 6 -GodotArgs "--quit-after 600"
# Avvia Godot su un "desktop" di Windows tutto suo (come fanno i test automatici): nessuna finestra sul desktop dell'utente,
# nessun focus rubato, audio sempre "Dummy". La finestra esiste davvero, quindi si misura anche la grafica.
if (-not ("Dsk" -as [type])) {
  Add-Type @"
using System;
using System.Runtime.InteropServices;
using System.Text;
public class Dsk {
  [DllImport("user32.dll", CharSet=CharSet.Unicode, SetLastError=true)] static extern IntPtr CreateDesktopW(string name, IntPtr dev, IntPtr dm, int flags, uint access, IntPtr sa);
  [DllImport("user32.dll", SetLastError=true)] static extern bool CloseDesktop(IntPtr h);
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)]
  struct STARTUPINFO { public int cb; public string lpReserved; public string lpDesktop; public string lpTitle; public int dwX, dwY, dwXSize, dwYSize, dwXCountChars, dwYCountChars, dwFillAttribute, dwFlags; public short wShowWindow, cbReserved2; public IntPtr lpReserved2, hStdInput, hStdOutput, hStdError; }
  [StructLayout(LayoutKind.Sequential)]
  struct PROCESS_INFORMATION { public IntPtr hProcess, hThread; public int dwProcessId, dwThreadId; }
  [DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)]
  static extern bool CreateProcessW(string app, StringBuilder cmd, IntPtr pa, IntPtr ta, bool inherit, uint flags, IntPtr env, string cwd, ref STARTUPINFO si, out PROCESS_INFORMATION pi);
  [DllImport("kernel32.dll")] static extern uint WaitForSingleObject(IntPtr h, uint ms);
  [DllImport("kernel32.dll")] static extern bool GetExitCodeProcess(IntPtr h, out uint code);
  [DllImport("kernel32.dll")] static extern bool TerminateProcess(IntPtr h, uint code);
  [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
  [StructLayout(LayoutKind.Sequential)] struct PTS { public uint Version, ControlMask, StateMask; }
  [DllImport("kernel32.dll", SetLastError=true)] static extern bool SetProcessInformation(IntPtr h, int cls, ref PTS s, int size);
  [DllImport("kernel32.dll")] static extern bool GetThreadTimes(IntPtr h, out long c, out long e, out long k, out long u);
  [DllImport("kernel32.dll")] static extern bool GetProcessTimes(IntPtr h, out long c, out long e, out long k, out long u);
  delegate bool EnumProc(IntPtr h, IntPtr l);
  [DllImport("user32.dll")] static extern bool EnumDesktopWindows(IntPtr d, EnumProc cb, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, StringBuilder s, int n);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  // Titoli delle finestre visibili del processo, sul desktop privato (serve a vedere se la barra del titolo dice "(DEBUG)").
  static string Titoli(IntPtr desk, int pid) {
    StringBuilder all = new StringBuilder();
    EnumProc cb = delegate(IntPtr h, IntPtr l) {
      uint p;
      GetWindowThreadProcessId(h, out p);
      if (p == (uint)pid && IsWindowVisible(h)) {
        StringBuilder s = new StringBuilder(256);
        GetWindowTextW(h, s, 256);
        if (s.Length > 0) { if (all.Length > 0) all.Append(" | "); all.Append(s.ToString()); }
      }
      return true;
    };
    EnumDesktopWindows(desk, cb, IntPtr.Zero);
    GC.KeepAlive(cb);
    return all.ToString();
  }
  public static string Run(string cmdline, string cwd, int timeoutSec, int titleAfterSec, out int exitCode) {
    exitCode = -1;
    string name = "MagicJinProva" + new Random().Next(99999);
    IntPtr desk = CreateDesktopW(name, IntPtr.Zero, IntPtr.Zero, 0, 0x10000000, IntPtr.Zero);
    if (desk == IntPtr.Zero) return "DESKTOP: creazione fallita, errore " + Marshal.GetLastWin32Error();
    STARTUPINFO si = new STARTUPINFO();
    si.cb = Marshal.SizeOf(typeof(STARTUPINFO));
    si.lpDesktop = name;
    PROCESS_INFORMATION pi;
    bool ok = CreateProcessW(null, new StringBuilder(cmdline), IntPtr.Zero, IntPtr.Zero, false, 0, IntPtr.Zero, cwd, ref si, out pi);
    if (!ok) { int e = Marshal.GetLastWin32Error(); CloseDesktop(desk); return "DESKTOP: avvio fallito, errore " + e; }
    PTS pts = new PTS(); pts.Version = 1; pts.ControlMask = 3; pts.StateMask = 0;
    SetProcessInformation(pi.hProcess, 4, ref pts, 12);   // niente "risparmio energia" per questo processo
    string titoli = null;
    if (titleAfterSec > 0 && WaitForSingleObject(pi.hProcess, (uint)(titleAfterSec * 1000)) != 0) titoli = Titoli(desk, pi.dwProcessId);
    uint w = WaitForSingleObject(pi.hProcess, (uint)(timeoutSec * 1000));
    string res;
    if (w != 0) { TerminateProcess(pi.hProcess, 1); res = "RESULT: TIMEOUT after " + timeoutSec + " s"; }
    else { uint c; GetExitCodeProcess(pi.hProcess, out c); exitCode = (int)c; res = "RESULT: exit code " + c; }
    long c1, e1, k1, u1, c2, e2, k2, u2;
    GetThreadTimes(pi.hThread, out c1, out e1, out k1, out u1);
    GetProcessTimes(pi.hProcess, out c2, out e2, out k2, out u2);
    res += "  MAINCPU=" + ((k1 + u1) / 10000).ToString() + " PROCCPU=" + ((k2 + u2) / 10000).ToString();
    if (titoli != null) res += "  TITOLO: " + titoli;
    CloseHandle(pi.hProcess); CloseHandle(pi.hThread); CloseDesktop(desk);
    return "DESKTOP " + name + " (pid " + pi.dwProcessId + ")  " + res;
  }
}
"@
}
if (-not $Exe) {
  $Exe = if ($Esportato) { Join-Path $Project "Esportato\MagicJin.exe" } else { "$env:USERPROFILE\Desktop\Godot_v4.7.2-stable_win64.exe" }
}
if (Test-Path $Log) { Remove-Item $Log -Force }
if ($Esportato) {
  if (-not $Cwd) { $Cwd = Join-Path $env:TEMP "magicjin_prova" }
  New-Item -ItemType Directory -Force $Cwd | Out-Null
  $cmd = "`"$Exe`" --log-file `"$Log`" --audio-driver Dummy $GodotArgs"
} else {
  if (-not $Cwd) { $Cwd = $Project }
  $cmd = "`"$Exe`" --path `"$Project`" --log-file `"$Log`" --audio-driver Dummy $GodotArgs"
}
# Quanto processore usano gli ALTRI programmi mentre il gioco gira: se supera circa 1,5 core gli fps misurati non sono affidabili.
function Snap { $h = @{}; Get-Process | ForEach-Object { if ($_.CPU -ne $null) { $h[$_.Id] = $_.CPU } }; return $h }
$s0 = Snap
$sw = [Diagnostics.Stopwatch]::StartNew()
$code = 0
$res = [Dsk]::Run($cmd, $Cwd, $TimeoutSec, $TitoloDopo, [ref]$code)
$s1 = Snap
$tot = 0.0
foreach ($k in $s1.Keys) { if ($s0.ContainsKey($k)) { $tot += $s1[$k] - $s0[$k] } else { $tot += $s1[$k] } }
$altri = [math]::Round($tot / [math]::Max($sw.Elapsed.TotalSeconds, 0.1), 1)
Write-Output ("{0}  ({1:n1}s)  altri processi: {2} core" -f $res, $sw.Elapsed.TotalSeconds, $altri)
if ((Test-Path $Log) -and ((Get-Item $Log).Length -gt 0)) {
  Get-Content $Log | Select-String -Pattern $Filter | ForEach-Object { $_.Line }
} else { Write-Output "(no log written)" }
