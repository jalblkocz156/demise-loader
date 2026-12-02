# PowerShell build script for Demise Client
# Simple bundler that combines modular files

Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Demise Client v5.0 - Build Script" -ForegroundColor Cyan
Write-Host "==================================" -ForegroundColor Cyan

# Check if dist folder exists
if (!(Test-Path "dist")) {
	New-Item -ItemType Directory -Path "dist" | Out-Null
	Write-Host "Created dist/ folder" -ForegroundColor Green
}

Write-Host "Building modular client..." -ForegroundColor Yellow

# Read all module files
$services = Get-Content "client\core\services.lua" -Raw
$utils = Get-Content "client\core\utils.lua" -Raw
$activation = Get-Content "client\core\activation.lua" -Raw
$killaura = Get-Content "client\modules\killaura.lua" -Raw
$fly = Get-Content "client\modules\fly.lua" -Raw
$speed = Get-Content "client\modules\speed.lua" -Raw
$noclip = Get-Content "client\modules\noclip.lua" -Raw
$init = Get-Content "client\init.lua" -Raw

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"

# Build output
$output = "-- Demise Client v5.0 - Modular Build`n"
$output += "-- Generated: $timestamp`n"
$output += "-- Anti-Cheat Bypass Edition`n`n"

$output += "-- Module System`n"
$output += "local __MODULES = {}`n"
$output += "local function require(name)`n"
$output += "	name = name:gsub(`"%.%./core/`", `"`"):gsub(`"%.%./modules/`", `"`"):gsub(`"core/`", `"`"):gsub(`"modules/`", `"`")`n"
$output += "	if __MODULES[name] then`n"
$output += "		if __MODULES[name]._loaded then`n"
$output += "			return __MODULES[name]._exports`n"
$output += "		end`n"
$output += "		__MODULES[name]._loaded = true`n"
$output += "		__MODULES[name]._exports = __MODULES[name]._init()`n"
$output += "		return __MODULES[name]._exports`n"
$output += "	end`n"
$output += "	error(`"Module not found: `" .. name)`n"
$output += "end`n`n"

$output += "-- Module: services`n"
$output += "__MODULES[`"services`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $services
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: utils`n"
$output += "__MODULES[`"utils`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $utils
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: activation`n"
$output += "__MODULES[`"activation`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $activation
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: killaura`n"
$output += "__MODULES[`"killaura`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $killaura
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: fly`n"
$output += "__MODULES[`"fly`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $fly
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: speed`n"
$output += "__MODULES[`"speed`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $speed
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Module: noclip`n"
$output += "__MODULES[`"noclip`"] = {`n"
$output += "	_loaded = false,`n"
$output += "	_init = function()`n"
$output += $noclip
$output += "`n	end`n"
$output += "}`n`n"

$output += "-- Entry Point`n"
$output += $init

# Write output
$output | Out-File -FilePath "dist\EXECUTE_THIS_MODULAR.lua" -Encoding UTF8

$size = (Get-Item "dist\EXECUTE_THIS_MODULAR.lua").Length
$sizeKB = [math]::Round($size / 1KB, 2)

Write-Host "Built dist/EXECUTE_THIS_MODULAR.lua ($sizeKB KB)" -ForegroundColor Green

Write-Host ""
Write-Host "==================================" -ForegroundColor Cyan
Write-Host "Build Complete!" -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Cyan
