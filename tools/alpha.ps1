param([string]$Ids, [int]$Cells=3)
$ErrorActionPreference="Stop"
Add-Type -AssemblyName System.Drawing
$rows=[System.Collections.Generic.List[object]]::new()
foreach ($key in $Ids.Split(',')) {
  $path=Resolve-Path -LiteralPath "source/art/$key.png"
  $bm=[Drawing.Bitmap]::new($path.Path)
  try {
    $cut=@(0); $stats=@()
    $box=[Drawing.Rectangle]::new(0,0,$bm.Width,$bm.Height)
    $bitmapData=$bm.LockBits($box,[Drawing.Imaging.ImageLockMode]::ReadOnly,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $imageBytes=[byte[]]::new($bitmapData.Stride*$bm.Height)
    [System.Runtime.InteropServices.Marshal]::Copy($bitmapData.Scan0,$imageBytes,0,$imageBytes.Length)
    $bm.UnlockBits($bitmapData)
    for ($n=1;$n -lt $Cells;$n++){
      $guess=[int]($n*$bm.Width/$Cells)
      $radius=[int]($bm.Width/$Cells*0.36)
      $best=1.0e10
      for($i=$guess-$radius;$i -le $guess+$radius;$i++) {
        $score=0
        for ($idx=$i*4+3;$idx -lt $imageBytes.Length;$idx+=$bitmapData.Stride){
          $score+=$imageBytes[$idx]
        }
        $weighted=256*$score+[math]::Abs($guess-$i)
        if ($weighted -lt $best) {
           $best=$weighted; $selected=$i; $exposure=[math]::Round($score/255,1)
        }
      }
      $cut+=$selected; $stats+=$exposure
    }
    $cut+=$bm.Width
    $rows.Add([pscustomobject]@{id=$key; height=$bm.Height; borders=$cut; alpha=$stats})
  } finally {$bm.Dispose()}
}
$rows|ConvertTo-Json -Depth 4 -Compress

