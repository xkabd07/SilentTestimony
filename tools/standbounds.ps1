param([string]$Ids = 'stand1')
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
$destAtlas=(Join-Path $PWD 'source/data/stands.json')
$meta=if(Test-Path -LiteralPath $destAtlas){Get-Content -Raw -Encoding UTF8 -LiteralPath $destAtlas|ConvertFrom-Json -AsHashtable}else{@{}}
$beforeAtlas=$meta.Count
$rows=& "$PSScriptRoot/alpha.ps1" -Ids $Ids | ConvertFrom-Json
foreach ($item in $rows) {
    if (($item.alpha | Measure-Object -Maximum).Maximum -ge 2) { throw ("Check sprite gutters in "+$item.id) }
    $path=(Resolve-Path -LiteralPath ("source/art/"+$item.id+".png")).Path
    $bm=[Drawing.Bitmap]::new($path)
    try {
        $box=[Drawing.Rectangle]::new(0,0,$bm.Width,$bm.Height)
        $bits=$bm.LockBits($box,[Drawing.Imaging.ImageLockMode]::ReadOnly,[Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $buf=[byte[]]::new($bits.Stride*$bm.Height)
        [System.Runtime.InteropServices.Marshal]::Copy($bits.Scan0,$buf,0,$buf.Length)
        $bm.UnlockBits($bits)
        $bounds=@()
        for($cell=0; $cell -lt 3; $cell++) {
            $start=[int]$item.borders[$cell]
            $end=[int]$item.borders[$cell+1]
            $x1=$end; $x2=$start; $y1=$bm.Height; $y2=0
            for ($y=0; $y -lt $bm.Height; $y++) {
                $offset=$y*$bits.Stride+3
                for ($x=$start; $x -lt $end; $x++) {
                    if($buf[$offset+4*$x] -gt 100) {
                        if($x -lt $x1){ $x1=$x }
                        if($x -gt $x2){ $x2=$x }
                        if($y -lt $y1){ $y1=$y }
                        if($y -gt $y2){ $y2=$y }
                    }
                }
            }
            if ($x2-$x1 -lt 65 -or $y2-$y1 -lt 70) {throw "Sprite missing in $path"}
            $x1=[math]::Max(0,$x1-3); $y1=[math]::Max(0,$y1-3)
            $x2=[math]::Min($bm.Width,$x2+4); $y2=[math]::Min($bm.Height,$y2+4)
            $bounds+=,@($x1,$y1,($x2-$x1),($y2-$y1))
        }
        $meta[$item.id]=$bounds
    } finally { $bm.Dispose() }
}
if ($meta.Count -lt $beforeAtlas) {throw 'Unexpected shrink of the sprite registry'}
$tmpAtlas=$destAtlas+'.'+[Guid]::NewGuid().ToString('N')+'.tmp'
$meta | ConvertTo-Json -Compress -Depth 5 | Set-Content -LiteralPath $tmpAtlas -Encoding utf8NoBOM
$checkAtlas=Get-Content -LiteralPath $tmpAtlas -Raw -Encoding UTF8 | ConvertFrom-Json -AsHashtable
if ($checkAtlas.Count -ne $meta.Count) {throw 'Atlas serialization error'}
[IO.File]::Move($tmpAtlas,$destAtlas,$true)
Get-Content -LiteralPath 'source/data/stands.json'
