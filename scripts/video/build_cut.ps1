# Builds the demo cut from the takes in demo/ (git-ignored) and edl.csv.
# Frame: a 56 px band on top (the step, and whose screen it is), the picture in 1920x884, and a
# 140 px bar at the bottom for the caption, so a caption never covers the panel.
# edl.csv is '|'-separated, one row per segment:
#   take, in, out      seconds in the take (or CARD_TITLE, CARD_FIGURE, CARD_CLOSE)
#   speed, hold        playback speed; seconds the last frame is frozen
#   base               top of the full-width 1920x884 strip taken from the take
#   zoom               x,y,w@t: the region (take pixels) reached by t (take seconds) in 0.6 s; @- = from the start
#   box                x,y,w,h@t1-t2: a red box (take pixels) shown between take seconds t1 and t2
#   step, who          the band's left and right text
#   fade               crossfade (seconds) into this row; starts a new group
#   label, caption     an on-picture label (top right); the caption (word for word from docs/VIDEO.md)
#   pair               take@t@x,y,w,h@tag: a still of the other person's screen (that region of the take
#                      at t) beside this row, which then shrinks to two thirds with a red border
# Holds are frozen frames because gfxcapture writes no frame while a window is idle.
# Chrome takes (base 112) carry the browser extension's marks. Its action labels are removed beforehand
# by find_labels.py, which writes a copy of each take to clean\ in the takes folder; that copy is used
# here when it exists. Its border, which glows about 30 px into the window, is cut off by a 1.035x crop
# of the picture.
param(
  [string]$Takes = (Join-Path $PSScriptRoot '..\..\demo\video\2026-11-29'),
  [string]$Out = 'handoff-guard-draft-v2.mp4',
  [string]$Ffmpeg = 'ffmpeg'
)
$ErrorActionPreference = 'Stop'
$Takes = (Resolve-Path $Takes).Path
$ffprobe = if (Split-Path $Ffmpeg) { Join-Path (Split-Path $Ffmpeg) 'ffprobe.exe' } else { 'ffprobe' }
$work = Join-Path $Takes 'cut-work'
New-Item -ItemType Directory -Force $work | Out-Null
Set-Location $work  # filters below name their text files relative to here, which avoids escaping Windows paths
$font = "C\:/Windows/Fonts/segoeui.ttf"
$bold = "C\:/Windows/Fonts/segoeuib.ttf"
$bg = '0x111827'
$enc = @('-r','30','-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-an')

function Invoke-Ff([string[]]$a) {
  & $Ffmpeg -hide_banner -loglevel error -y @a
  if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed: $($a -join ' ')" }
}
function Get-Duration([string]$file) { [double](& $ffprobe -v error -show_entries format=duration -of csv=p=0 $file) }
function Write-Text([string]$name, [string]$text) {
  [IO.File]::WriteAllText((Join-Path $work $name), $text, (New-Object Text.UTF8Encoding $false))
}
function Format-Srt([double]$s) {
  $t = [TimeSpan]::FromMilliseconds([math]::Round($s * 1000))
  '{0:00}:{1:00}:{2:00},{3:000}' -f [int]$t.TotalHours, $t.Minutes, $t.Seconds, $t.Milliseconds
}
function Get-Text([string]$file, [string]$f, [int]$size, [string]$color, [string]$y, [string]$x = '(w-tw)/2') {
  "drawtext=fontfile='$f':expansion=none:textfile=$($file):fontsize=$($size):fontcolor=$($color):line_spacing=12:x=$($x):y=$y"
}
# A card is a full dark frame; its lines are (text, font, size, colour, y).
function New-Card([string]$seg, [double]$len, [object[]]$lines) {
  $vf = @(); $k = 0
  foreach ($l in $lines) { $k++; $n = "$([IO.Path]::GetFileNameWithoutExtension($seg))_$k.txt"; Write-Text $n $l[0]; $vf += Get-Text $n $l[1] $l[2] $l[3] $l[4] }
  Invoke-Ff (@('-f','lavfi','-i',"color=c=$($bg):s=1920x1080:r=30:d=$len",'-vf',($vf -join ',')) + $enc + @($seg))
}

$rows = Import-Csv (Join-Path $PSScriptRoot 'edl.csv') -Delimiter '|'

# Voice-over: each caption is read word for word. When the takes folder has a voice\ folder, caption NN
# is the owner's line voice\NN.wav, and voice\NN.txt holds the words that line says, so a caption
# changed after the recording stops the build instead of going out with the old words. Without the
# folder, Windows text-to-speech reads each caption. When the voice needs longer than its rows run,
# the last row of that caption holds its frame for the difference.
Add-Type -AssemblyName System.Speech
$recorded = Join-Path $Takes 'voice'
$useRecorded = Test-Path $recorded
function Get-RowLength($r) {
  $len = [double]$r.out - [double]$r.in
  if ($r.take -like 'CARD*') { $len } else { $len / [double]$r.speed + [double]$r.hold }
}
$voices = @(); $extra = @{}; $prev = ''; $planned = 0.0; $lastRow = -1
for ($k = 0; $k -le $rows.Count; $k++) {
  $r = if ($k -lt $rows.Count) { $rows[$k] } else { $null }
  if ($r -and $r.caption -and $r.caption -eq $prev) { $planned += Get-RowLength $r; $lastRow = $k; continue }
  if ($prev) {
    $wav = 'voice{0:00}.wav' -f $voices.Count
    if ($useRecorded) {
      $line = Join-Path $recorded ('{0:00}' -f ($voices.Count + 1))
      $said = if (Test-Path "$line.txt") { [IO.File]::ReadAllText("$line.txt").Trim() } else { '' }
      if (-not (Test-Path "$line.wav") -or $said -ne $prev) { throw "$line.wav is missing or says other words than the caption: $prev" }
      Copy-Item "$line.wav" (Join-Path $work $wav) -Force
    } else {
      $tts = New-Object System.Speech.Synthesis.SpeechSynthesizer
      $tts.SelectVoice('Microsoft David Desktop')
      $tts.SetOutputToWaveFile((Join-Path $work $wav), (New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo 48000, 'Sixteen', 'Mono'))
      $tts.Speak($prev); $tts.Dispose()
    }
    # 0.5 s of air after the line. A crossfade into the next row ends the caption that much sooner,
    # so it is added too.
    $fadeAfter = if ($r -and $r.fade) { [double]$r.fade } else { 0 }
    $need = (Get-Duration $wav) + 0.5 + $fadeAfter - $planned
    if ($need -gt 0) { $extra[$lastRow] = $need }
    $voices += $wav
  }
  if ($r -and $r.caption) {
    $prev = $r.caption; $lastRow = $k
    $planned = Get-RowLength $r
  } else { $prev = '' }
}
if ($useRecorded -and @(Get-ChildItem $recorded -Filter '*.wav').Count -ne $voices.Count) {
  throw "voice\ holds a different number of lines than there are captions ($($voices.Count))"
}

$groups = @(); $cues = @(); $clock = 0.0; $i = 0
foreach ($r in $rows) {
  $i++
  $seg = 'seg{0:00}.mp4' -f $i
  $in = [double]$r.in; $len = [double]$r.out - $in
  if ($extra.ContainsKey($i - 1)) {
    if ($r.take -like 'CARD*') { $len += $extra[$i - 1] } else { $r.hold = [string]([double]$r.hold + $extra[$i - 1]) }
  }
  switch ($r.take) {
    'CARD_TITLE' { New-Card $seg $len @(
        @('Handoff Guard', $bold, 110, 'white', 'h/2-230'),
        @('The read-back gate for Jira handoffs', $font, 52, '0xFACC15', 'h/2-80'),
        @('For release owners and team leads', $font, 40, 'white', 'h/2+10'),
        @('Rules decide the verdict in plain code. Models only explain.', $font, 36, '0xCBD5E1', 'h/2+80')) }
    'CARD_FIGURE' { New-Card $seg $len @(
        @('37-44%', $bold, 150, 'white', 'h/2-230'),
        @("of bug reports were reassigned in two large open-source projects,`nand reassigned reports took longer to fix.", $font, 44, 'white', 'h/2-20'),
        @('Jeong et al., 2009 (Mozilla and Eclipse)', $font, 32, '0xCBD5E1', 'h/2+120')) }
    'CARD_CLOSE' { New-Card $seg $len @(
        @('Rules decide. Models explain.', $bold, 96, 'white', 'h/2-240'),
        @(('Rovo agent', 'Forge LLMs', 'Jira workflow validator', 'Rovo MCP server', 'Teamwork Graph' -join "  $([char]0xB7)  "), $font, 38, '0xFACC15', 'h/2-80'),
        @('Install link: in the Devpost entry.', $font, 36, '0xCBD5E1', 'h/2+10')) }
    default {
      $speed = [double]$r.speed; $hold = [double]$r.hold; $base = [double]$r.base
      $vf = @()
      $takeFile = Join-Path $Takes "clean\$($r.take).mp4"
      if (-not (Test-Path $takeFile)) { $takeFile = Join-Path $Takes "$($r.take).mp4" }
      $vf += 'scale=1920:-2'  # the terminal take is 1902 px wide; every coordinate in edl.csv assumes 1920
      foreach ($b in ($r.box -split ';' | Where-Object { $_ })) {
        $geo, $span = $b -split '@'; $t1, $t2 = $span -split '-'
        $vf += "drawbox=$($geo -replace ',',':'):color=0xEF4444:t=6:enable='between(t,$([double]$t1 - $in),$([double]$t2 - $in))'"
      }
      $vf += "crop=1920:884:0:$base"
      if ($r.zoom) {
        $geo, $at = $r.zoom -split '@'; $zx, $zy, $zw = $geo -split ','
        $a = if ($at -eq '-') { -1 } else { [double]$at - $in }
        # Smoothstep from the whole strip to the region over 0.6 s: the strip is scaled up per frame and a
        # fixed 1920x884 window is cut from it (zoompan was tried and multiplied the frames of these takes).
        $p = "clip((t-($a))/0.6,0,1)"; $s = "($p*$p*(3-2*$p))"; $z = "(1920/(1920+($zw-1920)*$s))"
        $vf += "scale=w='trunc(1920*$z/2)*2':h='trunc(884*$z/2)*2':eval=frame"
        $vf += "crop=1920:884:x='$zx*$s*$z':y='($zy-$base)*$s*$z'"
      }
      if ($base -eq 112) { $vf += 'crop=1856:854:32:15,scale=1920:884' }
      $vf += "setpts=(PTS-STARTPTS)/$speed"
      $inputs = @('-ss',$in,'-t',$len,'-i',$takeFile)
      if ($r.pair) {
        # Two people's screens: the take of the person acting, large with a red border, and a still of
        # the other person's screen, small, each with its tag. The takes were filmed one after the
        # other, so the small one is always a still and its tag says when it was taken.
        $pTake, $pAt, $pGeo, $pTag = $r.pair -split '@'
        $pFile = Join-Path $Takes "clean\$pTake.mp4"
        if (-not (Test-Path $pFile)) { $pFile = Join-Path $Takes "$pTake.mp4" }
        $px, $py, $pw, $ph = $pGeo -split ','
        Invoke-Ff @('-ss',$pAt,'-i',$pFile,'-frames:v','1','-vf',"scale=1920:-2,crop=$($pw):$($ph):$($px):$py","p$i.png")
        Write-Text "pb$i.txt" $r.who; Write-Text "ps$i.txt" $pTag
        $vf += 'scale=1280:-2', "pad=1920:884:24:150:color=$bg", 'drawbox=x=18:y=144:w=1292:h=602:color=0xEF4444:t=6'
        $vf[0] = "[0:v]$($vf[0])"
        $vf[-1] += '[m];[1:v]scale=568:-2,setsar=1[s];[m][s]overlay=1328:150:shortest=1'
        $vf += "drawbox=x=1326:y=148:w=572:h=$([math]::Round(568 * [double]$ph / [double]$pw) + 4):color=0x64748B:t=2"
        $vf += Get-Text "pb$i.txt" $bold 30 'white' '100' '24'
        $vf += Get-Text "ps$i.txt" $font 26 '0xCBD5E1' '104' '1328'
        $inputs += @('-loop','1','-i',"p$i.png")
      }
      if ($r.label) {
        Write-Text "l$i.txt" $r.label
        $vf += "drawtext=fontfile='$bold':expansion=none:textfile=l$i.txt:fontsize=34:fontcolor=white:box=1:boxcolor=0x172B4D@0.9:boxborderw=18:x=w-tw-40:y=40"
      }
      if ($hold -gt 0) { $vf += "tpad=stop_mode=clone:stop_duration=$hold" }
      $vf += "pad=1920:1080:0:56:color=$bg"
      Write-Text "s$i.txt" $r.step; Write-Text "w$i.txt" $r.who
      $vf += Get-Text "s$i.txt" $bold 30 '0xFACC15' '12' '28'
      $vf += Get-Text "w$i.txt" $font 28 '0xCBD5E1' '13' 'w-tw-28'
      $graph = if ($r.pair) { @('-filter_complex',($vf -join ',')) } else { @('-vf',($vf -join ',')) }
      Invoke-Ff ($inputs + $graph + $enc + @($seg))
    }
  }
  $dur = Get-Duration $seg
  $fade = if ($r.fade) { [double]$r.fade } else { 0 }
  if ($fade -gt 0 -or -not $groups.Count) {
    $clock -= $fade
    $groups += [pscustomobject]@{ fade = $fade; segs = @() }
    if ($cues.Count -and $cues[-1].end -gt $clock) { $cues[-1].end = $clock }  # no two captions at once inside a crossfade
  }
  $groups[-1].segs += $seg
  # The same caption on adjacent segments is one cue, so it does not flash.
  if ($r.caption) {
    if ($cues.Count -and $cues[-1].text -eq $r.caption -and $clock - $cues[-1].end -lt 0.01) { $cues[-1].end = $clock + $dur }
    else { $cues += [pscustomobject]@{ start = $clock; end = $clock + $dur; text = $r.caption } }
  }
  $clock += $dur
}

# Segments in a group are joined as they are; groups are joined with a crossfade.
$inputs = @(); $g = 0; $offset = 0.0; $chain = @(); $last = '0:v'
foreach ($grp in $groups) {
  $name = "group$g.mp4"
  Write-Text "group$g.txt" (($grp.segs | ForEach-Object { "file '$_'" }) -join "`n")
  # Re-encoded, not copied: a copied join of the terminal take and the next segment broke xfade.
  Invoke-Ff (@('-f','concat','-safe','0','-i',"group$g.txt",'-vf','fps=30') + $enc + @($name))
  $inputs += @('-i',$name)
  if ($g -gt 0) {
    $offset -= $grp.fade
    # The picture fades; the 56 px band switches at the midpoint, so two steps never print over each other.
    $chain += "[$last][$($g):v]xfade=transition=custom:expr='if(lt(Y,56),if(gt(P,0.5),A,B),A*P+B*(1-P))':duration=$($grp.fade):offset=$offset[x$g]"
    $last = "x$g"
  }
  $offset += Get-Duration $name
  $g++
}
Invoke-Ff ($inputs + @('-filter_complex',($chain -join ';'),'-map',"[$last]") + $enc + @('joined.mp4'))

$srt = for ($k = 0; $k -lt $cues.Count; $k++) { "$($k + 1)`n$(Format-Srt $cues[$k].start) --> $(Format-Srt $cues[$k].end)`n$($cues[$k].text)`n" }
Write-Text 'captions.srt' ($srt -join "`n")
# The same captions as a separate English subtitle file, for the video host's CC track.
Copy-Item 'captions.srt' (Join-Path $Takes ([IO.Path]::ChangeExtension($Out, '.en.srt'))) -Force
if ($voices.Count -ne $cues.Count) { throw "voice lines ($($voices.Count)) and captions ($($cues.Count)) differ" }

# Each voice line starts when its caption appears; a later start put the words on screen before they
# were heard (0.45 s with the owner's lines, which open with 0.15 s of silence).
# The raw voice is about -20 LUFS (text-to-speech) or -23 (the owner's lines), and video hosts turn
# loud audio down to about -14 but never turn quiet audio up, so the mix is brought to -16 LUFS with
# true peaks under -1.5 dB.
$audio = @(); $mix = @()
for ($k = 0; $k -lt $cues.Count; $k++) {
  $audio += @('-i', $voices[$k])
  $ms = [math]::Round($cues[$k].start * 1000)
  $mix += "[$($k + 1):a]adelay=$($ms)[v$k]"
}
$mix += (($(for ($k = 0; $k -lt $cues.Count; $k++) { "[v$k]" }) -join '') + "amix=inputs=$($cues.Count):normalize=0,aformat=channel_layouts=stereo,loudnorm=I=-16:TP=-1.5:LRA=11,aresample=48000,apad[aout]")
# libass units are 1/288 of the height: size 11 is about 41 px; two lines sit inside the 140 px bar.
$style = 'FontName=Segoe UI,FontSize=11,Bold=1,PrimaryColour=&H00FFFFFF,BorderStyle=1,Outline=0,Shadow=0,MarginV=9,MarginL=60,MarginR=60'
Invoke-Ff (@('-i','joined.mp4') + $audio + @('-filter_complex',
  ("[0:v]subtitles=captions.srt:force_style='$style'[vout];" + ($mix -join ';')),'-map','[vout]','-map','[aout]',
  '-r','30','-c:v','libx264','-preset','medium','-crf','18','-pix_fmt','yuv420p','-c:a','aac','-b:a','160k',
  '-shortest','-movflags','+faststart',(Join-Path $Takes $Out)))
'{0} segments in {1} groups, {2:N1} s ({3})' -f $i, $groups.Count, $clock, ([TimeSpan]::FromSeconds($clock).ToString('m\:ss'))
