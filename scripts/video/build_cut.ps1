# Builds the demo cut from the takes in demo/ (git-ignored) and edl.csv.
# edl.csv is '|'-separated, one row per segment: take, in and out (seconds in the take), speed,
# hold (seconds the last frame is frozen), crop preset, an on-screen label, and the caption.
# Holds are frozen frames because gfxcapture writes no frame while a window is idle, so a take
# runs shorter than the time it was on screen.
param(
  [string]$Takes = (Join-Path $PSScriptRoot '..\..\demo\video\2026-11-29'),
  [string]$Out = 'handoff-guard-draft.mp4',
  [string]$Ffmpeg = 'ffmpeg'
)
$ErrorActionPreference = 'Stop'
$Takes = (Resolve-Path $Takes).Path
$work = Join-Path $Takes 'cut-work'
New-Item -ItemType Directory -Force $work | Out-Null
Set-Location $work  # filters below name their text files relative to here, which avoids escaping Windows paths
$font = "C\:/Windows/Fonts/segoeui.ttf"
$bold = "C\:/Windows/Fonts/segoeuib.ttf"

# Each preset fills 1920x1080. The pane takes are 1920x1040 with the pane's tab and address bars
# in the top 145 px; Meo's Chrome takes carry the extension's badge in Jira's top bar (40-90 px),
# so that bar is cropped away.
$crops = @{
  pane     = 'crop=1564:880:280:150,scale=1920:1080'
  panefull = 'crop=1920:890:0:148,pad=1920:1080:0:95:white'
  chrome   = 'crop=1680:945:200:95,scale=1920:1080'
  term     = 'crop=1280:720:0:0,scale=1920:1080'
}
$enc = @('-r','30','-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-an')

function Invoke-Ff([string[]]$a) {
  & $Ffmpeg -hide_banner -loglevel error -y @a
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed: $($a -join ' ')" }
}
function Write-Text([string]$name, [string]$text) {
  [IO.File]::WriteAllText((Join-Path $work $name), $text, (New-Object Text.UTF8Encoding $false))
}
function Format-Srt([double]$s) {
  $t = [TimeSpan]::FromMilliseconds([math]::Round($s * 1000))
  '{0:00}:{1:00}:{2:00},{3:000}' -f [int]$t.TotalHours, $t.Minutes, $t.Seconds, $t.Milliseconds
}

$rows = Import-Csv (Join-Path $PSScriptRoot 'edl.csv') -Delimiter '|'
$list = @(); $cues = @(); $clock = 0.0; $i = 0
foreach ($r in $rows) {
  $i++
  $seg = 'seg{0:00}.mp4' -f $i
  $len = [double]$r.out - [double]$r.in
  if ($r.take -eq 'CARD_TITLE') {
    Write-Text 't1.txt' 'Handoff Guard: the read-back gate for Jira handoffs'
    Write-Text 't2.txt' "For release owners and team leads: in two large open-source projects, 37-44% of bug reports`nwere reassigned, and reassigned reports took longer to fix (Jeong et al., 2009)."
    $vf = "drawtext=fontfile='$bold':expansion=none:textfile=t1.txt:fontsize=72:fontcolor=white:x=(w-tw)/2:y=h/2-120," +
          "drawtext=fontfile='$font':expansion=none:textfile=t2.txt:fontsize=36:fontcolor=0xDDDDDD:line_spacing=14:x=(w-tw)/2:y=h/2+20"
    Invoke-Ff (@('-f','lavfi','-i',"color=c=0x172B4D:s=1920x1080:r=30:d=$len",'-vf',$vf) + $enc + @($seg))
    $dur = $len
  } elseif ($r.take -eq 'CARD_CLOSE') {
    # The refused January read-back again, under the names of what the video showed.
    Write-Text 'c1.txt' 'Rovo agent, Forge LLMs, Jira workflow validator, Rovo MCP server, Teamwork Graph'
    $vf = "$($crops.chrome),drawbox=x=0:y=0:w=iw:h=110:color=0x172B4D@0.92:t=fill," +
          "drawtext=fontfile='$bold':expansion=none:textfile=c1.txt:fontsize=40:fontcolor=white:x=(w-tw)/2:y=34"
    Invoke-Ff (@('-ss',$r.in,'-i',(Join-Path $Takes 'T03a.mp4'),'-frames:v','1','-vf',$vf,'close.png'))
    Invoke-Ff (@('-loop','1','-t',$len,'-i','close.png','-vf','fps=30') + $enc + @($seg))
    $dur = $len
  } else {
    $speed = [double]$r.speed; $hold = [double]$r.hold
    $vf = "setpts=(PTS-STARTPTS)/$speed,$($crops[$r.crop])"
    if ($r.label) {
      Write-Text "l$i.txt" $r.label
      $vf += ",drawtext=fontfile='$bold':expansion=none:textfile=l$i.txt:fontsize=34:fontcolor=white:box=1:boxcolor=0x172B4D@0.9:boxborderw=18:x=40:y=40"
    }
    if ($hold -gt 0) { $vf += ",tpad=stop_mode=clone:stop_duration=$hold" }
    Invoke-Ff (@('-ss',$r.in,'-t',$len,'-i',(Join-Path $Takes "$($r.take).mp4"),'-vf',$vf) + $enc + @($seg))
    $dur = $len / $speed + $hold
  }
  # The same caption on adjacent segments is one cue, so it does not flash.
  if ($r.caption) {
    if ($cues.Count -and $cues[-1].text -eq $r.caption -and [math]::Abs($cues[-1].end - $clock) -lt 0.01) { $cues[-1].end = $clock + $dur }
    else { $cues += [pscustomobject]@{ start = $clock; end = $clock + $dur; text = $r.caption } }
  }
  $list += "file '$seg'"
  $clock += $dur
}
Write-Text 'list.txt' ($list -join "`n")
$srt = for ($k = 0; $k -lt $cues.Count; $k++) { "$($k + 1)`n$(Format-Srt $cues[$k].start) --> $(Format-Srt $cues[$k].end)`n$($cues[$k].text)`n" }
Write-Text 'captions.srt' ($srt -join "`n")

$style = 'FontName=Segoe UI,FontSize=13,PrimaryColour=&H00FFFFFF,OutlineColour=&H50000000,BorderStyle=3,Outline=6,Shadow=0,MarginV=18,MarginL=40,MarginR=40'
Invoke-Ff @('-f','concat','-safe','0','-i','list.txt','-f','lavfi','-i','anullsrc=r=48000:cl=stereo',
  '-vf',"subtitles=captions.srt:force_style='$style'",'-r','30','-c:v','libx264','-preset','medium','-crf','18',
  '-pix_fmt','yuv420p','-c:a','aac','-shortest','-movflags','+faststart',(Join-Path $Takes $Out))
'{0} segments, {1:N1} s ({2})' -f $i, $clock, ([TimeSpan]::FromSeconds($clock).ToString('m\:ss'))
