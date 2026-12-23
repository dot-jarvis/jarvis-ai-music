param([string]$Template,[string]$AssetDir,[string]$Out)
$ErrorActionPreference='Stop'
[xml]$x=Get-Content -LiteralPath $Template -Raw
$tc=$x.SelectSingleNode('//trackcontainer[@type="song"]')
$old=@($tc.SelectNodes('track'))
foreach($t in $old){[void]$tc.RemoveChild($t)}
$x.SelectSingleNode('/lmms-project/head').SetAttribute('bpm','132')
$x.SelectSingleNode('/lmms-project/head').SetAttribute('mastervol','88')
$tracks=[ordered]@{}
function Track([string]$name,[int]$index,[int]$volume,[int]$pan,[string]$preset='', [string]$sample=''){
 $t=$x.CreateElement('track');$t.SetAttribute('name',$name);$t.SetAttribute('type','0');$t.SetAttribute('muted','0');$t.SetAttribute('solo','0')
 if($preset){
  [xml]$p=Get-Content -LiteralPath (Join-Path $AssetDir $preset) -Raw
  $i=$x.ImportNode($p.SelectSingleNode('//instrumenttrack'),$true)
  $inst=$i.SelectSingleNode('instrument').GetAttribute('name')
  $i.SetAttribute('name',$inst)
 } else {$i=$old[$index].SelectSingleNode('instrumenttrack').CloneNode($true)}
 $i.SetAttribute('vol',[string]$volume);$i.SetAttribute('pan',[string]$pan);$i.SetAttribute('fxch','0')
 if($sample){$i.SelectSingleNode('.//audiofileprocessor').SetAttribute('src','__ASSET_DIR__/'+$sample)}
 [void]$t.AppendChild($i);[void]$tc.AppendChild($t);$tracks[$name]=$t
}
Track 'Breath lead - CC0 Ocarina' 0 29 -6 'Ocarina.xpf'
Track 'Glass answer' 0 23 18
Track 'Princess wide hook - CC0' 2 22 6 'Princess.xpf'
Track 'Warm FM suspension' 1 12 -12 'FM Pad.xpf'
Track 'Rhythmic chord stabs' 5 24 9
Track 'Reese bass - CC0' 8 21 0 'Radio Reese.xpf'
Track 'Sub bass' 7 29 0
Track 'Dry kick 4 - CC0' 9 60 0 '' 'Dry Kick 4.flac'
Track 'Acoustic snare 5 - CC0' 10 34 -3 '' 'Acoustic Snare 5.flac'
Track 'Percussion clap - CC0' 10 19 12 '' 'Clap Perc.flac'
Track 'Jazz closed hat - CC0' 11 17 -19 '' 'Jazz CHH 1.flac'
Track 'Open hat - CC0' 12 14 22 '' 'OHH 6.flac'
Track 'Crash - CC0' 13 17 0 '' 'Crash 3.flac'
Track 'Rising shimmer' 14 12 -5
$patterns=@{}
function Note([string]$track,[int]$bar,[int]$pos,[int]$key,[int]$len,[int]$vol,[int]$pan=0) {
 if($len -le 0 -or $pos+$len -gt 192 -or $key -lt 0 -or $key -gt 107 -or $vol -lt 1 -or $vol -gt 100){throw "Bad note $track $bar $pos $key $len $vol"}
 $id="$track|$bar"
 if(!$patterns.ContainsKey($id)){
  $p=$x.CreateElement('pattern');$p.SetAttribute('name',('Bar '+($bar+1)));$p.SetAttribute('type','1');$p.SetAttribute('pos',[string]($bar*192));$p.SetAttribute('len','192');$p.SetAttribute('steps','16');$p.SetAttribute('muted','0')
  [void]$tracks[$track].AppendChild($p);$patterns[$id]=$p
 }
 $n=$x.CreateElement('note'); foreach($a in @('pos','key','len','vol','pan')){$n.SetAttribute($a,[string](Get-Variable -Name $a -ValueOnly))};[void]$patterns[$id].AppendChild($n)
}
# A deliberate harmonic contrast: Bm9 - Eadd9 - Gmaj7 - F#7,
# the second drop pivots through Dmaj9 and Aadd9 before Bm.
$chords=@(@(35,47,50,54,57,61),@(28,52,56,59,66),@(31,47,50,54,55,62),@(30,46,49,52,54,61))
$bright=@(@(38,50,54,57,61,64),@(33,49,52,57,59,64),@(31,47,50,54,55,62),@(30,46,49,52,54,61))
# 8 individually written hook bars; pitch numbers are LMMS semitone keys, not copied MIDI.
$hook=@(
 @(@(0,66,30,87),@(36,62,14,75),@(60,69,29,92),@(96,66,15,79),@(120,61,28,83),@(156,59,26,73)),
 @(@(12,64,22,82),@(42,68,22,90),@(72,71,31,93),@(108,69,15,77),@(132,66,42,88)),
 @(@(0,62,29,86),@(36,66,15,79),@(60,67,24,88),@(96,71,30,91),@(132,69,18,81),@(156,66,24,86)),
 @(@(0,66,38,91),@(48,64,19,78),@(72,61,20,84),@(96,58,32,80),@(144,59,40,91)),
 @(@(0,66,48,85),@(60,69,18,90),@(84,74,18,93),@(108,71,28,87),@(144,69,36,81)),
 @(@(12,68,16,84),@(36,71,30,89),@(72,76,25,94),@(108,74,18,87),@(132,71,45,88)),
 @(@(0,67,29,85),@(36,66,14,77),@(60,62,28,83),@(96,66,16,86),@(120,69,25,90),@(156,71,24,91)),
 @(@(0,73,36,92),@(48,69,18,86),@(72,66,30,88),@(108,64,17,78),@(132,58,14,85),@(156,59,35,95))
)
for($b=0;$b -lt 68;$b++){
 $intro=$b -lt 8;$build=($b -ge 8 -and $b -lt 16) -or ($b -ge 40 -and $b -lt 48)
 $drop=($b -ge 16 -and $b -lt 32) -or ($b -ge 48 -and $b -lt 64)
 $break=$b -ge 32 -and $b -lt 40;$final=$b -ge 48 -and $b -lt 64;$outro=$b -ge 64
 $c=if($final -and (($b-48)%8 -lt 4)){$bright[$b%4]}else{$chords[$b%4]}
 if($b -eq 67){$c=$chords[0]}
 $root=$c[0];$h=$hook[$b%8]
 # Slow suspension underneath, stabs leave air around kick.
 foreach($k in $c[1..($c.Count-1)]){Note 'Warm FM suspension' $b 0 $k 176 $(if($drop){48}else{66})}
 if(!$break -and !$outro -and $b -ge 4){
  foreach($p in @(24,60,108,156)){foreach($k in $c[2..($c.Count-2)]){Note 'Rhythmic chord stabs' $b $p $k $(if($drop){16}else{23}) $(if($p -eq 60){75}else{64})}}
 }
 if($drop){
  foreach($n in $h){Note 'Breath lead - CC0 Ocarina' $b $n[0] $n[1] $n[2] $n[3]; if($n[2] -ge 24){Note 'Princess wide hook - CC0' $b $n[0] $n[1] $n[2] ([int]($n[3]*.8))}}
  if($b%2 -eq 1){Note 'Glass answer' $b 12 ($c[-1]+12) 10 68;Note 'Glass answer' $b 168 ($c[3]+12) 16 73}
  foreach($p in @(12,60,96,132,168)){ $k=if($p -eq 96 -and $b%2){$root+12}else{$root};Note 'Reese bass - CC0' $b $p $k 18 $(if($p -eq 12){95}else{77});if($p -ne 96){Note 'Sub bass' $b $p $root 24 89}}
 } elseif($intro -or $break -or $outro){
  if($b%2 -eq 0 -or $break){foreach($n in ($h | Select-Object -First 3)){Note 'Breath lead - CC0 Ocarina' $b $n[0] $n[1] $n[2] ([int]($n[3]*.72))}}
  foreach($p in @(12,72,132)){Note 'Glass answer' $b $p ($c[2+($p%3)]) 20 65}
 } else {
  foreach($n in ($h | Select-Object -First 4)){Note 'Glass answer' $b $n[0] $n[1] $n[2] $n[3]}
  foreach($p in @(24,72,120,168)){Note 'Sub bass' $b $p $root 20 72}
 }
 if($drop -or ($build -and $b%8 -lt 6)){
  foreach($p in @(0,48,96,144)){Note 'Dry kick 4 - CC0' $b $p 57 42 100}
  foreach($p in @(48,144)){Note 'Acoustic snare 5 - CC0' $b ($p+2) 57 30 95;Note 'Percussion clap - CC0' $b $p 57 24 70}
 } elseif($break -and $b -ge 36){Note 'Dry kick 4 - CC0' $b 0 57 48 90;Note 'Acoustic snare 5 - CC0' $b 96 57 36 85}
 elseif($intro -and $b -ge 4){foreach($p in @(0,96)){Note 'Dry kick 4 - CC0' $b $p 57 42 85}}
 if($drop -or ($b -ge 4 -and !$outro -and !$break)){
  foreach($p in @(24,72,120,168)){Note 'Jazz closed hat - CC0' $b $p 57 12 $(if($p -eq 168){78}else{60})}
  foreach($p in @(37,85,133,181)){Note 'Jazz closed hat - CC0' $b $p 57 9 41}
  if($drop){foreach($p in @(24,120)){Note 'Open hat - CC0' $b $p 57 22 80};if($b%4 -eq 3){foreach($p in @(109,133,157,181)){Note 'Acoustic snare 5 - CC0' $b $p 57 10 $(if($p -eq 181){100}else{65})}}}
 }
 if($build -and $b%8 -ge 6){$step=if($b%8 -eq 7){12}else{24};for($p=0;$p -lt 192;$p+=$step){Note 'Acoustic snare 5 - CC0' $b $p 57 ([Math]::Min(10,192-$p)) ([Math]::Min(95,38+$p/3))};foreach($p in @(0,48,96,144)){Note 'Rising shimmer' $b $p (54+[int]($p/24)+($b%8-6)*6) 40 55}}
 if($b -in @(0,16,32,48,56,64)){Note 'Crash - CC0' $b 0 57 180 86}
}
$x.Save($Out)
Write-Output "Tracks=$($tracks.Count) patterns=$($patterns.Count) notes=$($x.SelectNodes('//pattern/note').Count)"