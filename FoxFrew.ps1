# Windows PowerShell 5.1, STA. Requires the English FREW 20 welcome screen.
# Creates one unsaved model using defaults. No screenshots or physical input.
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName UIAutomationClient
Add-Type 'using System;using System.Runtime.InteropServices;public class Btn{[DllImport("user32.dll")]public static extern bool PostMessage(IntPtr h,int m,int w,int l);}'
$f=Start-Process 'C:\Program Files\Oasys\frew 20.0\Frew.exe' -PassThru; sleep 4
function ui {
 $f.Refresh()
 $r=[Windows.Automation.AutomationElement]::FromHandle($f.MainWindowHandle)
 $script:a=$r.FindAll([Windows.Automation.TreeScope]::Descendants,[Windows.Automation.Condition]::TrueCondition)
}
$w=New-Object Windows.Forms.Form
$w.FormBorderStyle='None';$w.StartPosition='Manual';$w.TopMost=$true
$w.BackColor=[Drawing.ColorTranslator]::FromHtml('#39FF14')
$w.SetBounds(60,80,140,32)
$l=New-Object Windows.Forms.Label
$l.Dock='Fill';$l.Font=New-Object Drawing.Font('Segoe UI',11)
$l.Text=[char]0x25E4 + '  FOX / 01'
$w.Controls.Add($l);$w.Show();$w.Refresh()
try{
 foreach($step in @('Create a new file','OK','Next >','Next >','Next >','Finish')){
  ui
  $b=@($a|Where-Object {$_.Current.Name -eq $step -and $_.Current.ClassName -eq 'Button' -and $_.Current.IsEnabled -and !$_.Current.IsOffscreen})
  if($b.Count -ne 1){throw "Expected one visible button: $step. Check FREW manually."}
  $p=$b[0].Current.BoundingRectangle
  $ox=$w.Left;$oy=$w.Top
  foreach($i in 1..35){
   $t=(1-[Math]::Cos($i*[Math]::PI/35))/2
   $w.Left=$ox+($p.Right-6-$ox)*$t;$w.Top=$oy+($p.Top-$oy)*$t
   [Windows.Forms.Application]::DoEvents();Start-Sleep -Milliseconds 22
  }
  Write-Host "$($a[0].Current.Name) -> $step"
  if($b[0].Current.ProcessId -ne $f.Id){throw 'Unexpected process'}
  $invoke=$null
  if($b[0].TryGetCurrentPattern([Windows.Automation.InvokePattern]::Pattern,[ref]$invoke)){
   $invoke.Invoke()
  }elseif(![Btn]::PostMessage($b[0].Current.NativeWindowHandle,245,0,0)){throw 'Click failed'}
  Start-Sleep -Milliseconds 950
 }
 ui
 if(!($a.Current.Name -match 'Graphical input')){throw 'Model not confirmed'}
 Write-Host "Verified: $($f.MainWindowTitle) - unsaved demo"
}finally{$w.Close()}
