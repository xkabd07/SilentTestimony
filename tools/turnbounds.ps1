param([Parameter(Mandatory=$true)][string]$Atlas,[int]$Cols=5,[int]$Rows=2,[string]$Folder="art")
# Read-only alpha measurements for registering hand-drawn cels to a shared hip and sole.
$ErrorActionPreference="Stop"
Add-Type -AssemblyName System.Drawing
if ($Cols -lt 1 -or $Rows -lt 1 -or $Atlas -notmatch '^[a-zA-Z0-9_]+$') { throw 'atlas name or grid' }
$bm=[Drawing.Bitmap]::new((Resolve-Path -LiteralPath "$Folder/$Atlas.png").Path)
try{
    $lock=$bm.LockBits([Drawing.Rectangle]::new(0,0,$bm.Width,$bm.Height),[Drawing.Imaging.ImageLockMode]::ReadOnly,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $pixels=[byte[]]::new($lock.Stride*$bm.Height)
    [Runtime.InteropServices.Marshal]::Copy($lock.Scan0,$pixels,0,$pixels.Length)
    $bm.UnlockBits($lock)
    $stride=$lock.Stride
    function Measure-CelGap([bool]$col,[int]$goal,[int]$r,[int]$low,[int]$high){
        $scores=[Collections.Generic.List[double]]::new()
        $best=1.0E+14
        $select=$goal
        for ($d=$goal-$r;$d -le $goal+$r;$d++){
            if($col){$j=$low*$stride+4*$d+3;$add=$stride}
            else{$j=$d*$stride+4*$low+3;$add=4}
            $sum=0
            for($m=$low;$m -lt $high;$m++){$sum+=$pixels[$j];$j+=$add}
            $metric=$sum*256+[Math]::Abs($d-$goal)
            if($metric -lt $best){$best=$metric;$select=$d}
        }
        if ($best -gt (256*255*3)){throw "no clear gutter for $Atlas at $goal, vertical=$col, width=$r"}
        return $select
    }
    $result=@()
    $y0=0
    for($ri=1;$ri -le $Rows;$ri++){
        $y1=$bm.Height
        if ($ri -lt $Rows){$y1=Measure-CelGap $false ($ri*$bm.Height/$Rows) ($bm.Height/$Rows*.16) 0 $bm.Width}
        $x0=0
        for($ci=1;$ci -le $Cols;$ci++){
            $x1=$bm.Width
            if ($ci -lt $Cols){$x1=Measure-CelGap $true ($ci*$bm.Width/$Cols) ($bm.Width/$Cols*.39) $y0 $y1}
            $top=$y1;$left=$x1;$bottom=$y0;$right=$x0;$count=0
            for($y=$y0;$y -lt $y1;$y++){
                $j=$y*$stride+4*$x0+3
                for($x=$x0;$x -lt $x1;$x++){
                    if($pixels[$j] -gt 64){
                        $count++
                        if($x -lt $left){$left=$x}
                        if($x -gt $right){$right=$x}
                        if($y -lt $top){$top=$y}
                        if($y -gt $bottom){$bottom=$y}
                    }
                    $j+=4
                }
            }
            $h=$bottom-$top+1
            $w=$right-$left+1
            if ($w -lt 66 -or $h -lt 120 -or ($count/($w*$h)) -gt 0.88){throw "invalid cel at $ci $ri for $Atlas"}
            # Pelvis datum is the centre of the widest contiguous run at mid-hip.
            $xsum=0.0;$weight=0.0
            for ($y=[int]($top+.446*$h);$y -lt [int]($top+.514*$h);$y++) {
                $peak=0;$current=0;$center=0.
                for($x=$left;$x -le $right;$x++){
                    if($pixels[$y*$stride+4*$x+3] -gt 103){
                        $current++
                        if($current -gt $peak){$peak=$current;$center=$x-.5*$peak}
                    }else{$current=0}
                }
                $xsum+=$peak*$center;$weight+=$peak
            }
            $startX=[Math]::Max($x0,$left-3)
            $startY=[Math]::Max($y0,$top-3)
            $ww=[Math]::Min($x1,$right+4)-$startX
            $hh=[Math]::Min($y1,$bottom+4)-$startY
            $result+=,@($startX,$startY,$ww,$hh,[int]($xsum/$weight),$bottom,$h)
            $x0=$x1
        }
        $y0=$y1
    }
    $report=@{atlas=$Atlas;w=$bm.Width;h=$bm.Height;cells=$result;grid=@($Cols,$Rows);sha256=(Get-FileHash -LiteralPath "$Folder/$Atlas.png" -Algorithm SHA256).Hash.ToLower()}
    $json=$report | ConvertTo-Json -Compress -Depth 5
    Set-Content -LiteralPath "qa/$Atlas.cells.json" -Value $json -Encoding utf8NoBOM
    $json
}finally{$bm.Dispose()}
