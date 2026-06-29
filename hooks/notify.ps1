# notify.ps1 - desktop alert for Claude Code session events. One arg: "need" | "done".
#   need -> "come help" : two Exclamation alerts + toast (Claude needs your input)
#   done -> "complete"  : one Asterisk chime     + toast (task complete)
# Library-safe: the audible cue plays through the DEFAULT AUDIO DEVICE (headphones
# honored, system volume/mute respected) - NOT the motherboard PC-speaker buzzer.
# Dependency-free: native WinRT toast, with a tray BalloonTip fallback. No BurntToast.
# Always tries the sound; fails silently if a toast cannot be shown.

param([string]$Kind = "done")
$Kind = "$Kind".Trim().ToLower()

# --- 1. Audible cue via the default audio endpoint (headphones/volume honored) ---
try {
  if ($Kind -eq "need") {
    [System.Media.SystemSounds]::Exclamation.Play()
    Start-Sleep -Milliseconds 350
    [System.Media.SystemSounds]::Exclamation.Play()
  } else {
    [System.Media.SystemSounds]::Asterisk.Play()
  }
  Start-Sleep -Milliseconds 600   # SystemSounds.Play() is async; let it finish before exit
} catch { }

# --- 2. Message text ---
if ($Kind -eq "need") {
  $title = "Claude Code - needs your input"
  $body  = "Waiting on you: a permission prompt or an idle pause."
} else {
  $title = "Claude Code - task complete"
  $body  = "Your Claude Code task has finished."
}

# --- 3a. Native WinRT toast (Windows PowerShell 5.1) ---
$shown = $false
try {
  $null = [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime]
  $tmpl  = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent(
             [Windows.UI.Notifications.ToastTemplateType]::ToastText02)
  $nodes = $tmpl.GetElementsByTagName("text")
  $nodes.Item(0).AppendChild($tmpl.CreateTextNode($title)) | Out-Null
  $nodes.Item(1).AppendChild($tmpl.CreateTextNode($body))  | Out-Null
  # Well-known, already-registered PowerShell AUMID so the toast actually displays.
  $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
  $toast = New-Object Windows.UI.Notifications.ToastNotification $tmpl
  [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show($toast)
  $shown = $true
} catch { $shown = $false }

# --- 3b. Fallback: system-tray balloon tip ---
if (-not $shown) {
  try {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    $ni = New-Object System.Windows.Forms.NotifyIcon
    $ni.Icon    = [System.Drawing.SystemIcons]::Information
    $ni.Visible = $true
    $ni.ShowBalloonTip(5000, $title, $body, [System.Windows.Forms.ToolTipIcon]::Info)
    Start-Sleep -Milliseconds 5500
    $ni.Visible = $false
    $ni.Dispose()
  } catch { }
}
