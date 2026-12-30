<#
.SYNOPSIS
  Deterministic v7 ffmpeg helper for Roblox Reference Analysis, Side-by-Side Diffs,
  Playtest Video Strips, and Chroma-Key Alpha Matting.

.EXAMPLE
  .\ref_tools.ps1 contact  -Src ref.mp4 -Out sheet.png -Cols 5 -Rows 4 -TrimSec 23.5
  .\ref_tools.ps1 crop-ref -Src ref.mp4 -Time 4.8 -Out act1_ref.png -Crop "iw:ih*0.30:0:ih*0.18"
  .\ref_tools.ps1 hstack   -Ref act1_ref.png -Build capture.jpg -Out diff_act1.png
  .\ref_tools.ps1 strip    -Src playtest.mp4 -Out strip.png -Cols 4 -Rows 3 -StartSec 2
  .\ref_tools.ps1 alpha-key -Src sprite.png -Out sprite_rgba.png -KeyColor "0x00FF00"
#>
param(
    [Parameter(Mandatory=$true, Position=0)]
    [ValidateSet("contact", "crop-ref", "hstack", "strip", "alpha-key")]
    [string]$Mode,

    [string]$Src,
    [string]$Ref,
    [string]$Build,
    [Parameter(Mandatory=$true)]
    [string]$Out,

    [int]$Cols = 4,
    [int]$Rows = 3,
    [int]$TileWidth = 360,
    [double]$TrimSec = 0,
    [double]$StartSec = 0,
    [double]$Time = 0,
    [string]$Crop = "",
    [string]$KeyColor = "0x00FF00",
    [double]$Similarity = 0.15,
    [double]$Blend = 0.10
)

$ErrorActionPreference = "Continue"

function Invoke-FFmpeg([string[]]$FFArgs) {
    $all = @("-hide_banner", "-loglevel", "error") + $FFArgs
    & ffmpeg @all
    if ($LASTEXITCODE -ne 0) { throw "ffmpeg failed with exit code $LASTEXITCODE" }
}

function Get-MediaDuration([string]$Path) {
    $raw = & ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 $Path
    return [double]::Parse($raw.Trim(), [System.Globalization.CultureInfo]::InvariantCulture)
}

switch ($Mode) {
    "contact" {
        if (-not $Src) { throw "-Src is required for contact mode" }
        $dur = if ($TrimSec -gt 0) { $TrimSec } else { Get-MediaDuration $Src }
        $frames = $Cols * $Rows
        $fps = [math]::Round($frames / $dur, 4).ToString([System.Globalization.CultureInfo]::InvariantCulture)
        $vf = "fps=$fps,scale=${TileWidth}:-1:flags=lanczos,tile=${Cols}x${Rows}:padding=4:color=black"
        $argsList = @("-y")
        if ($StartSec -gt 0) { $argsList += @("-ss", $StartSec.ToString([System.Globalization.CultureInfo]::InvariantCulture)) }
        $argsList += @("-i", $Src)
        if ($TrimSec -gt 0) { $argsList += @("-t", $TrimSec.ToString([System.Globalization.CultureInfo]::InvariantCulture)) }
        $argsList += @("-vf", $vf, "-frames:v", "1", "-update", "1", $Out)
        Invoke-FFmpeg $argsList
        Write-Host "OK: contact (${Cols}x${Rows}, dur=${dur}s) -> $Out"
    }
    "crop-ref" {
        if (-not $Src) { throw "-Src is required for crop-ref mode" }
        $argsList = @("-y", "-ss", $Time.ToString([System.Globalization.CultureInfo]::InvariantCulture), "-i", $Src)
        if ($Crop -ne "") { $argsList += @("-vf", "crop=$Crop") }
        $argsList += @("-frames:v", "1", "-update", "1", $Out)
        Invoke-FFmpeg $argsList
        Write-Host "OK: crop-ref (t=${Time}s) -> $Out"
    }
    "hstack" {
        if (-not $Ref -or -not $Build) { throw "-Ref and -Build are required for hstack mode" }
        $fc = "[0:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2:black[l];[1:v]scale=640:360:force_original_aspect_ratio=decrease,pad=640:360:(ow-iw)/2:(oh-ih)/2:black[r];[l][r]hstack=inputs=2"
        Invoke-FFmpeg @("-y", "-i", $Ref, "-i", $Build, "-filter_complex", $fc, "-frames:v", "1", "-update", "1", $Out)
        Write-Host "OK: hstack [REF | OURS] -> $Out"
    }
    "strip" {
        if (-not $Src) { throw "-Src is required for strip mode" }
        $totalDur = Get-MediaDuration $Src
        $effDur = [math]::Max(0.5, $totalDur - $StartSec)
        if ($TrimSec -gt 0 -and $TrimSec -lt $effDur) { $effDur = $TrimSec }
        $frames = $Cols * $Rows
        $fps = [math]::Round($frames / $effDur, 4).ToString([System.Globalization.CultureInfo]::InvariantCulture)
        $vf = "fps=$fps,scale=${TileWidth}:-1:flags=lanczos,tile=${Cols}x${Rows}:padding=4:color=black"
        $argsList = @("-y")
        if ($StartSec -gt 0) { $argsList += @("-ss", $StartSec.ToString([System.Globalization.CultureInfo]::InvariantCulture)) }
        $argsList += @("-i", $Src)
        if ($TrimSec -gt 0) { $argsList += @("-t", $TrimSec.ToString([System.Globalization.CultureInfo]::InvariantCulture)) }
        $argsList += @("-vf", $vf, "-frames:v", "1", "-update", "1", $Out)
        Invoke-FFmpeg $argsList
        Write-Host "OK: strip (${Cols}x${Rows}, start=${StartSec}s, span=${effDur}s) -> $Out"
    }
    "alpha-key" {
        if (-not $Src) { throw "-Src is required for alpha-key mode" }
        $sim = $Similarity.ToString([System.Globalization.CultureInfo]::InvariantCulture)
        $bld = $Blend.ToString([System.Globalization.CultureInfo]::InvariantCulture)
        $vf = "format=rgba,colorkey=${KeyColor}:${sim}:${bld}"
        Invoke-FFmpeg @("-y", "-i", $Src, "-vf", $vf, "-frames:v", "1", "-update", "1", $Out)
        Write-Host "OK: alpha-key (${KeyColor}) -> $Out"
    }
}
