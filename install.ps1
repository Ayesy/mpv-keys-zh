<#
.SYNOPSIS
  Install mpv-keys-zh into your mpv config directory (Windows).

.DESCRIPTION
  Config directory is resolved in the same order uosc's installer uses:
    1. $env:MPV_CONFIG_DIR
    2. portable_config next to mpv.exe (covers Scoop: ~\scoop\persist\mpv\portable_config)
    3. %APPDATA%\mpv

  - scripts\keys_zh.lua and zh-TW.json are always copied (overwritten).
  - input.conf / mpv.conf are copied only if you don't have one; otherwise the example is
    saved next to yours as *.keys-zh-example so you can merge by hand.
  - script-opts\uosc.conf: the `languages=` line is set to use zh-TW (backup kept as .bak).

.PARAMETER ConfigDir
  Override the detected mpv config directory.
#>
[CmdletBinding()]
param([string]$ConfigDir)

$ErrorActionPreference = 'Stop'
$Here = Split-Path -Parent $MyInvocation.MyCommand.Path

function Resolve-ConfigDir {
	if ($ConfigDir) { return $ConfigDir }
	if ($env:MPV_CONFIG_DIR) { return $env:MPV_CONFIG_DIR }
	$mpv = Get-Command mpv -ErrorAction SilentlyContinue
	if ($mpv) {
		$exe = $mpv.Source
		# Scoop shim -> real app dir
		if ($exe -match '\\scoop\\shims\\') {
			$real = Join-Path (Split-Path (Split-Path $exe)) 'apps\mpv\current'
			if (Test-Path $real) { $exe = Join-Path $real 'mpv.exe' }
		}
		$portable = Join-Path (Split-Path $exe) 'portable_config'
		if (Test-Path $portable) { return (Resolve-Path $portable).Path }
	}
	return (Join-Path $env:APPDATA 'mpv')
}

$Dir = Resolve-ConfigDir
Write-Host "mpv config dir: $Dir"
New-Item -ItemType Directory -Force -Path (Join-Path $Dir 'scripts') | Out-Null

Copy-Item (Join-Path $Here 'scripts\keys_zh.lua') (Join-Path $Dir 'scripts\keys_zh.lua') -Force
Copy-Item (Join-Path $Here 'uosc-intl\zh-TW.json') (Join-Path $Dir 'zh-TW.json') -Force
Write-Host '  + scripts\keys_zh.lua'
Write-Host '  + zh-TW.json'

foreach ($name in 'input.conf', 'mpv.conf') {
	$src = Join-Path $Here "examples\$name"
	$dst = Join-Path $Dir $name
	if (-not (Test-Path $dst) -or (Get-Item $dst).Length -eq 0) {
		Copy-Item $src $dst -Force
		Write-Host "  + $name"
	} else {
		Copy-Item $src "$dst.keys-zh-example" -Force
		Write-Host "  ! $name already exists - example saved as $name.keys-zh-example (merge by hand)"
	}
}

$uoscConf = Join-Path $Dir 'script-opts\uosc.conf'
if (Test-Path $uoscConf) {
	$text = [IO.File]::ReadAllText($uoscConf)
	$new = [regex]::Replace($text, '(?m)^languages=.*$', 'languages=~~/zh-TW.json,zh-hk,en')
	if ($new -ne $text) {
		Copy-Item $uoscConf "$uoscConf.bak" -Force
		[IO.File]::WriteAllText($uoscConf, $new, (New-Object Text.UTF8Encoding $false))
		Write-Host '  ~ script-opts\uosc.conf: languages=~~/zh-TW.json,zh-hk,en (backup: uosc.conf.bak)'
	}
} else {
	Write-Host '  ! uosc.conf not found. Install uosc first: https://github.com/tomasklaen/uosc'
	Write-Host '    then add to script-opts\uosc.conf:  languages=~~/zh-TW.json,zh-hk,en'
}

Write-Host 'Done. Restart mpv, then press F1.'
