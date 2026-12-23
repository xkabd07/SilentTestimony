param([string]$Folder,[string]$Names,[int]$Cols=3,[int]$Width=450,[string]$Out='qa/layout.jpg',[int]$Height=0)
Add-Type -AssemblyName System.Drawing
$List=$Names.Split(',')
if($Height -le 0){ $Height=[int]($Width*9/16) }
$bm=[System.Drawing.Bitmap]::new($Cols*$Width,[int][Math]::Ceiling($List.Count/$Cols)*($Height+20))
$gr=[System.Drawing.Graphics]::FromImage($bm)
$gr.Clear([Drawing.Color]::FromArgb(24,38,52))
$gr.InterpolationMode=[Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
$f=[System.Drawing.Font]::new('Consolas',10)
for($i=0;$i -lt $List.Count;$i++){
 $fileName=$List[$i]
 if (-not [IO.Path]::GetExtension($fileName)) { $fileName+='.png' }
 $file=Join-Path $Folder $fileName
 if (-not (Test-Path -LiteralPath $file)) { Write-Host $file; continue }
 $im=[Drawing.Image]::FromFile((Resolve-Path -LiteralPath $file).Path)
 $dw=[Math]::Min($Width/$im.Width,$Height/$im.Height)
 $x=[int]($i%$Cols)*$Width
 $y=[int][Math]::Floor($i/$Cols)*($Height+20)
 $gr.DrawImage($im,[int]($x+.5*($Width-$im.Width*$dw)),[int]($y+.5*($Height-$im.Height*$dw)),[int]($im.Width*$dw),[int]($im.Height*$dw))
 $gr.DrawString(($List[$i]+'    '+$im.Width+'x'+$im.Height),$f,[System.Drawing.Brushes]::White,$x+4,$y+$Height+1)
 $im.Dispose()
}
$bm.Save([IO.Path]::GetFullPath($Out,$PWD.Path),[Drawing.Imaging.ImageFormat]::Jpeg)
$gr.Dispose()
$bm.Dispose()
$f.Dispose()
