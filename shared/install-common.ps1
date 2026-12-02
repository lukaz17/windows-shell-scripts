################################################################################
#
#  install-common
#  Libraries to support *-install scripts
#
#  MIT License.
#  Copyright (C) 2025 Nguyen Nhat Tung.
#
################################################################################

# ------------------------------------------------------------------------------
# Create a directory safely.
# ------------------------------------------------------------------------------
function New-Directory2 {
	param(
		[Parameter(Mandatory)] [string] $Path
	)

	if (!(Test-Path "${Path}" -PathType Container)) {
		Write-Host "> Create Dir:   ${Path}"
		New-Item -ItemType Directory -Path "${Path}" -Force | Out-Null
	}
}

# ------------------------------------------------------------------------------
# Remove file/folder safely.
# ------------------------------------------------------------------------------
function Remove-Item2 {
	param(
		[Parameter(Mandatory)] [string] $Path
	)

	if (Test-Path "${Path}") {
		Write-Host "> Remove Item:  ${Path}"
		Remove-Item "${Path}" -Recurse -Force
	}
}

# ------------------------------------------------------------------------------
# Copy file/folder safely.
# ------------------------------------------------------------------------------
function Copy-Item2 {
	param(
		[Parameter(Mandatory)] [string] $From,
		[Parameter(Mandatory)] [string] $To,
		[switch] $Overwrite
	)

	if (${Overwrite}) {
		Remove-Item2 -Path "${To}"
	}

	Write-Host "> Copy Item:    ${From} -> ${To}"
	Copy-Item -Path "${From}" -Destination "${To}" -Recurse
}

# ------------------------------------------------------------------------------
# Move file/folder safely.
# ------------------------------------------------------------------------------
function Move-Item2 {
	param(
		[Parameter(Mandatory)] [string] $From,
		[Parameter(Mandatory)] [string] $To,
		[switch] $Overwrite
	)

	if (${Overwrite}) {
		Remove-Item2 -Path "${To}"
	}

	Write-Host "> Move Item:    ${From} -> ${To}"
	Move-Item -Path "${From}" -Destination "${To}"
}

# ------------------------------------------------------------------------------
# Create file/folder junction safely.
# ------------------------------------------------------------------------------
function Link-Item2 {
	param(
		[Parameter(Mandatory)] [string] $From,
		[Parameter(Mandatory)] [string] $To,
		[Parameter()] [string] $Type = "Junction",
		[switch] $Overwrite
	)

	if (${Overwrite}) {
		Remove-Item2 -Path "${To}"
	}

	Write-Host "> Link Item:    ${From} -> ${To}"
	New-Item -ItemType "${Type}" -Target "${From}" -Path "${To}"
	Write-Host ""
}

# ------------------------------------------------------------------------------
# Make a folder and its content read-only for accounts without admin rights.
# A user install lets the current user remove the folder, still without writing in it.
# ------------------------------------------------------------------------------
function Protect-Directory {
	param(
		[Parameter(Mandatory)] [string] $Path,
		[Parameter()] [bool] $IsSystemWide = $false
	)

	$grants = @("*S-1-5-18:(OI)(CI)F", "*S-1-5-32-544:(OI)(CI)F", "*S-1-5-32-545:(OI)(CI)RX")
	if (!${IsSystemWide}) {
		# Remove-Item -Force rewrites attributes before deleting, so removal needs WA as well as D
		$userSid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
		$grants += "*${userSid}:(OI)(CI)(D,WA)"
	}

	Write-Host "> Protect Dir:  ${Path}"
	& icacls.exe "${Path}" /inheritance:r /grant:r @grants | Out-Null
	if (${LASTEXITCODE} -ne 0) {
		Write-Output "Protect-Directory: icacls failed with exit code ${LASTEXITCODE}"
		exit 1
	}
}

# ------------------------------------------------------------------------------
# Download from URI.
# ------------------------------------------------------------------------------
function Download-Uri {
	param(
		[Parameter(Mandatory)] [string] $Uri,
		[Parameter(Mandatory)] [string] $OutFile
	)
	$curl = Get-Command "curl.exe" -ErrorAction SilentlyContinue
	if ($curl -and $($curl.Source) -ne "") {
		Write-Host "> Download Uri: ${Uri} -> ${OutFile}"
		& "$($curl.Source)" -fSL "${Uri}" -o "${OutFile}"
		if (${LASTEXITCODE} -ne 0) {
			Write-Output "curl failed with exit code ${LASTEXITCODE}"
			exit 1
		}
		return
	}

	$ProgressPreference = "SilentlyContinue"
	Write-Host "> Request Uri:  ${Uri} -> ${OutFile}"
	Invoke-WebRequest -UseBasicParsing -Uri "${Uri}" -OutFile "${OutFile}"
	$ProgressPreference = "Continue"
}

# ------------------------------------------------------------------------------
# Parse arguments for the install scripts.
# ------------------------------------------------------------------------------
function Get-InstallArgument {
	param(
		[Parameter()] [object[]] $Arguments = @()
	)

	$defaultFlag = "--default"
	$versionArguments = @(${Arguments} | Where-Object { "$_" -ne "${defaultFlag}" })
	if (${versionArguments}.Count -gt 1) {
		Write-Output "Get-InstallArgument: Expected <version> [${defaultFlag}], got: ${Arguments}"
		exit 1
	}

	# PowerShell parses 24.10 as a number: a cast keeps the typed text, ToString() returns 24.1
	return @{
		Version = if (${versionArguments}.Count -eq 1) { [string]${versionArguments}[0] } else { "" }
		IsDefault = ${Arguments} -contains "${defaultFlag}"
	}
}

# ------------------------------------------------------------------------------
# Normalize install version for consistency.
# ------------------------------------------------------------------------------
function Normalize-InstallVersion {
	param(
		[Parameter()] [string] $Version = "",
		[Parameter()] [string] $TagPrefix = ""
	)

	if ("${Version}" -eq "") {
		Write-Output "Normalize-InstallVersion: Install version is not specified"
		exit 1
	}

	if ("${TagPrefix}" -ne "" -and ${Version}.StartsWith(${TagPrefix})) {
		$Version = ${Version}.Substring(${TagPrefix}.Length)
	}

	return ${Version}.TrimStart("v")
}

# ------------------------------------------------------------------------------
# Get the major part of a version, such as 24 of v24.10.0 or 27.0.0-alpha.0.
# ------------------------------------------------------------------------------
function Get-VersionMajor {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	$core = (Normalize-InstallVersion -Version "${Version}").Split("-")[0]
	$major = ${core}.Split(".")[0]
	if (${major} -notmatch "^\d+$") {
		Write-Output "Get-VersionMajor: Invalid version: ${Version}"
		exit 1
	}

	return ${major}
}

# ------------------------------------------------------------------------------
# Get the major and minor parts of a version, such as 8.4 of v8.4.27-1 or 24.10 of 24.10.0.
# ------------------------------------------------------------------------------
function Get-VersionMinor {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	$core = (Normalize-InstallVersion -Version "${Version}").Split("-")[0]
	$minorMatch = [regex]::Match(${core}, "^(\d+\.\d+)(\.|$)")
	if (!${minorMatch}.Success) {
		Write-Output "Get-VersionMinor: Invalid version: ${Version}"
		exit 1
	}

	return $($minorMatch.Groups[1].Value)
}

# ------------------------------------------------------------------------------
# Get string represent the version that is suitable for sorting using bare string.
# ------------------------------------------------------------------------------
function Get-VersionSortKey {
	param(
		[Parameter(Mandatory)] [AllowEmptyString()] [string] $Version
	)

	# "!" sorts below ".", so a Go pre-release (1.27rc1) precedes its release (1.27.0)
	$marked = ${Version} -replace "(beta|rc)", "!`$1"
	return [regex]::Replace(${marked}, "\d+", { param($number) ${number}.Value.PadLeft(20, "0") })
}

# ------------------------------------------------------------------------------
# Check that the first version is not older than the second.
# ------------------------------------------------------------------------------
function Test-VersionAtLeast {
	param(
		[Parameter(Mandatory)] [AllowEmptyString()] [string] $Version,
		[Parameter(Mandatory)] [string] $Anchor
	)

	return [string]::CompareOrdinal((Get-VersionSortKey -Version "${Version}"), (Get-VersionSortKey -Version "${Anchor}")) -ge 0
}

# ------------------------------------------------------------------------------
# Check that the first version is not newer than the second.
# ------------------------------------------------------------------------------
function Test-VersionAtMost {
	param(
		[Parameter(Mandatory)] [AllowEmptyString()] [string] $Version,
		[Parameter(Mandatory)] [string] $Anchor
	)

	return [string]::CompareOrdinal((Get-VersionSortKey -Version "${Version}"), (Get-VersionSortKey -Version "${Anchor}")) -le 0
}

# ------------------------------------------------------------------------------
# Get latest version from GitHub.
# ------------------------------------------------------------------------------
function Get-InstallVersionFromGithub {
	param(
		[Parameter(Mandatory)] [string] $Owner,
		[Parameter(Mandatory)] [string] $Repo,
		[string] $FallbackVersion = "",
		[string] $TagPrefix = "",
		[string] $TagFilter = ""
	)

	if ("${FallbackVersion}" -eq "") {
		if ("${TagFilter}" -ne "") {
			$releases = Invoke-WebRequest -UseBasicParsing "https://api.github.com/repos/${Owner}/${Repo}/releases?per_page=100" | ConvertFrom-Json
			$release = ${releases} | Where-Object { $_.tag_name.StartsWith(${TagFilter}) } | Select-Object -First 1
			if ($null -eq ${release}) {
				Write-Output "Get-InstallVersionFromGithub: No release found for tag filter ${TagFilter}"
				exit 1
			}
			$version = $($release.tag_name)
		} else {
			$version = (Invoke-WebRequest -UseBasicParsing "https://api.github.com/repos/${Owner}/${Repo}/releases/latest" | ConvertFrom-Json).tag_name
		}
	} else {
		$version = ${FallbackVersion}
	}

	Write-Host "> Latest Version:  ${version}"
	return Normalize-InstallVersion -Version "${version}" -TagPrefix "${TagPrefix}"
}

# ------------------------------------------------------------------------------
# Initialize environment for the install and pre-populate root dirs.
# ------------------------------------------------------------------------------
function Initialize-InstallEnv {
	param(
		[Parameter(Mandatory)] [string] $ProgramId,
		[Parameter(Mandatory)] [string] $Version,
		[string] $ActiveTag,
		[switch] $IsApplication
	)

	$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
	$arch = ${env:PROCESSOR_ARCHITECTURE}
	Write-Host "> Init InstEnv: ${ProgramId} v${Version} ${arch}"

	if (${isAdmin}) {
		$installRoot = "${env:PROGRAMFILES}\${ProgramId}"
		$desktopRoot = "${env:ALLUSERSPROFILE}\Desktop"
		$startMenuRoot = "${env:ALLUSERSPROFILE}\Start Menu\Apps"
	} else {
		$installRoot = "${env:USERPROFILE}\.local\share\${ProgramId}"
		$desktopRoot = "${env:USERPROFILE}\Desktop"
		$startMenuRoot = "${env:USERPROFILE}\Start Menu\Apps"
	}
	$tempRoot = ${env:TEMP}
	$userProfileData = "${env:USERPROFILE}\.local"

	# User-set values may end in a separator, which would double up in the joined paths
	if ("${env:CLIINST_USR_LOCAL_SHARE}" -ne "") {
		$localShare = "${env:CLIINST_USR_LOCAL_SHARE}".TrimEnd('\', '/')
		$installRoot = "${localShare}\${ProgramId}"
	}
	if ("${env:CLIINST_USR_PROFILE}" -ne "") {
		$userProfileData = "${env:CLIINST_USR_PROFILE}".TrimEnd('\', '/')
	}
	if ("${env:CLIINST_TEMP}" -ne "") {
		$tempRoot = "${env:CLIINST_TEMP}".TrimEnd('\', '/')
	}

	$installTarget = "${installRoot}\${ProgramId}-v${Version}"
	$activeSuffix = if ("${ActiveTag}" -ne "") { "-${ActiveTag}" } else { "" }
	$defaultTarget = "${installRoot}\active-release"
	$activeTarget  = "${defaultTarget}${activeSuffix}"
	$tempTarget  = "${tempRoot}\${ProgramId}-v${Version}"

	New-Directory2 -Path "${installRoot}"
	New-Directory2 -Path "${tempRoot}"
	New-Directory2 -Path "${userProfileData}"
	if (${IsApplication}) {
		New-Directory2 -Path "${startMenuRoot}"
	}

	return @{
		IsAdmin = ${isAdmin}
		Arch = ${arch}
		InstallRoot = ${installRoot}
		DesktopRoot = ${desktopRoot}
		StartMenuRoot = ${startMenuRoot}
		TempRoot = ${tempRoot}
		UserProfileData = ${userProfileData}
		InstallTarget = ${installTarget}
		DefaultTarget = ${defaultTarget}
		ActiveTarget = ${activeTarget}
		TempTarget = ${tempTarget}
	}
}

# ------------------------------------------------------------------------------
# Download different file based on current system architecture.
# ------------------------------------------------------------------------------
function Download-UriPerArch {
	param(
		[string] $Amd64Uri = "",
		[string] $Arm64Uri = "",
		[Parameter(Mandatory)] [string] $OutputPath
	)

	if ("${Amd64Uri}" -eq "" -and "${Arm64Uri}" -eq "") {
		Write-Output "Download-UriPerArch: Invalid arguments"
		exit 1
	}

	$arch = ${env:PROCESSOR_ARCHITECTURE}
	if ("${arch}" -eq "AMD64") {
		if ("${Amd64Uri}" -eq "") {
			Write-Output "Download-UriPerArch: Unsupported architecture: ${arch}"
			exit 1
		}
		Download-Uri -Uri "${Amd64Uri}" -OutFile "${OutputPath}"
	} elseif ("${arch}" -eq "ARM64") {
		if ("${Arm64Uri}" -eq "") {
			Write-Output "Download-UriPerArch: Unsupported architecture: ${arch}"
			exit 1
		}
		Download-Uri -Uri "${Arm64Uri}" -OutFile "${OutputPath}"
	} else {
		Write-Output "Download-UriPerArch: Unsupported architecture: ${arch}"
		exit 1
	}
}

# ------------------------------------------------------------------------------
# Move file/folder based on current system architecture.
# ------------------------------------------------------------------------------
function Move-ItemPerArch {
	param(
		[string] $Amd64Path = "",
		[string] $Arm64Path = "",
		[Parameter(Mandatory)] [string] $OutputPath
	)

	if ("${Amd64Path}" -eq "" -and "${Arm64Path}" -eq "") {
		Write-Output "Move-ItemPerArch: Invalid arguments"
		exit 1
	}

	$arch = ${env:PROCESSOR_ARCHITECTURE}
	if ("${arch}" -eq "AMD64") {
		if ("${Amd64Path}" -eq "") {
			Write-Output "Move-ItemPerArch: Unsupported architecture: ${arch}"
			exit 1
		}
		Move-Item2 -From "${Amd64Path}" -To "${OutputPath}"
	} elseif ("${arch}" -eq "ARM64") {
		if ("${Arm64Path}" -eq "") {
			Write-Output "Move-ItemPerArch: Unsupported architecture: ${arch}"
			exit 1
		}
		Move-Item2 -From "${Arm64Path}" -To "${OutputPath}"
	} else {
		Write-Output "Move-ItemPerArch: Unsupported architecture: ${arch}"
		exit 1
	}
}

# ------------------------------------------------------------------------------
# Extract archive.
# ------------------------------------------------------------------------------
function Extract-Archive {
	param(
		[Parameter(Mandatory)] [string] $ArchivePath,
		[Parameter(Mandatory)] [string] $DestinationPath,
		[Parameter(Mandatory)] [string] $ScriptRoot
	)

	$7zSys = Get-Command "7z" -ErrorAction SilentlyContinue
	if ($7zSys) {
		$7zCli = "$($7zSys.Source)"
	} else {
		$arch = ${env:PROCESSOR_ARCHITECTURE}
		if ("${arch}" -eq "AMD64") {
			$7zCli = "${ScriptRoot}\7z-amd64\7z.exe"
		} elseif ("${arch}" -eq "ARM64") {
			$7zCli = "${ScriptRoot}\7z-arm64\7z.exe"
		} else {
			Write-Output "Unsupported architecture: ${arch}"
			exit 1
		}
	}

	New-Directory2 -Path "${DestinationPath}"
	Write-Host "> Extract Arch: ${ArchivePath} -> ${DestinationPath}"
	& "${7zCli}" x "${ArchivePath}" "-o${DestinationPath}" -y
	if (${LASTEXITCODE} -ne 0) {
		Write-Output "Extract-Archive: 7z failed with exit code ${LASTEXITCODE}"
		exit 1
	}
}

# ------------------------------------------------------------------------------
# Extract Inno Setup installer.
# ------------------------------------------------------------------------------
function Extract-InnoSetup {
	param(
		[Parameter(Mandatory)] [string] $ArchivePath,
		[Parameter(Mandatory)] [string] $DestinationPath
	)

	$innounpSys = Get-Command "innounp" -ErrorAction SilentlyContinue
	if ($innounpSys) {
		$innounpCli = "$($innounpSys.Source)"
	} else {
		Write-Output "Extract-InnoSetup: innounp not found, run innounp-install, then open a new terminal"
		exit 1
	}

	New-Directory2 -Path "${DestinationPath}"
	Write-Host "> Extract Inno: ${ArchivePath} -> ${DestinationPath}"
	& "${innounpCli}" -x -b -q -y "-d${DestinationPath}" "${ArchivePath}"
	if (${LASTEXITCODE} -ne 0) {
		Write-Output "Extract-InnoSetup: innounp failed with exit code ${LASTEXITCODE}"
		exit 1
	}
}

# ------------------------------------------------------------------------------
# Set environment variable.
# ------------------------------------------------------------------------------
function Set-EnvVariable {
	param(
		[Parameter(Mandatory)] [string] $Name,
		[Parameter(Mandatory)] [string] $Value,
		[Parameter()] [bool] $IsSystemWide = $false
	)

	$scope = if (${IsSystemWide}) { "Machine" } else { "User" }
	Write-Host "> Set EnvVar:   ${Name}"
	[Environment]::SetEnvironmentVariable("${Name}", "${Value}", ${scope})
}

# ------------------------------------------------------------------------------
# Remove environment variable.
# ------------------------------------------------------------------------------
function Remove-EnvVariable {
	param(
		[Parameter(Mandatory)] [string] $Name,
		[Parameter()] [bool] $IsSystemWide = $false
	)

	$scope = if (${IsSystemWide}) { "Machine" } else { "User" }
	Write-Host "> Rem EnvVar:   ${Name}"
	[Environment]::SetEnvironmentVariable("${Name}", $null, ${scope})
}

# ------------------------------------------------------------------------------
# Prepend %CLIINST_PATH% (Machine) or %CLIINST_USR_PATH% (User) to PATH.
# Uses the registry, as [Environment] would expand PATH and write it as REG_SZ.
# ------------------------------------------------------------------------------
function Install-CliinstPath {
	param(
		[Parameter()] [bool] $IsSystemWide = $false
	)

	$envTag = if (${IsSystemWide}) { "%CLIINST_PATH%" } else { "%CLIINST_USR_PATH%" }
	$regPath = if (${IsSystemWide}) { "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" } else { "HKCU:\Environment" }
	$currentPath = (Get-Item -Path "${regPath}").GetValue("Path", "", "DoNotExpandEnvironmentNames")

	$entries = ${currentPath}.Split(";")
	foreach ($entry in ${entries}) {
		if (${entry}.Trim().ToLower() -eq ${envTag}.ToLower()) {
			return
		}
	}

	$newPath = "${envTag};${currentPath}"
	Set-ItemProperty -Path "${regPath}" -Name "Path" -Value "${newPath}" -Type ExpandString
}

# ------------------------------------------------------------------------------
# Append a bin path to CLIINST_PATH (Machine) or CLIINST_USR_PATH (User).
# ------------------------------------------------------------------------------
function Update-CliinstPath {
	param(
		[Parameter(Mandatory)] [string] $BinPath,
		[Parameter()] [bool] $IsSystemWide = $false
	)

	Write-Host "> Add Path:     ${BinPath}"
	$envName = if (${IsSystemWide}) { "CLIINST_PATH" } else { "CLIINST_USR_PATH" }
	$scope = if (${IsSystemWide}) { "Machine" } else { "User" }
	$cliinstPath = [Environment]::GetEnvironmentVariable(${envName}, ${scope})
	if ("${cliinstPath}".Trim() -eq "") {
		$cliinstPath = ${BinPath}
	} else {
		$paths = ${cliinstPath}.Split(";")
		if (${paths}.IndexOf(${BinPath}) -eq -1) {
			$paths += ${BinPath}
		}
		$paths = ${paths} | Sort-Object -Unique
		$cliinstPath = ${paths} -Join ";"
		$cliinstPath = $cliinstPath.Trim(";")
	}

	Install-CliinstPath -IsSystemWide ${IsSystemWide}
	Set-EnvVariable ${envName} ${cliinstPath} ${IsSystemWide}
}

# ------------------------------------------------------------------------------
# Create shortcut for desktop application.
# ------------------------------------------------------------------------------
function New-AppShortcut {
	param(
		[Parameter(Mandatory)] [string] $ProgramName,
		[Parameter(Mandatory)] [string] $TargetExe,
		[Parameter(Mandatory)] [string] $WorkingDir,
		[Parameter(Mandatory)] [string] $Destination
	)

	$shortcutPath = "${Destination}\${ProgramName}.lnk"
	Remove-Item2 -Path "${shortcutPath}"
	Write-Host "> New Shortcut: ${TargetExe} -> ${shortcutPath}"
	$wshShell = New-Object -ComObject WScript.Shell
	$shortcut = ${wshShell}.CreateShortcut($shortcutPath)
	${shortcut}.TargetPath = ${TargetExe}
	${shortcut}.WorkingDirectory = ${WorkingDir}
	${shortcut}.Save()
}

# ------------------------------------------------------------------------------
# Finalize install and put the user bin dir on PATH.
# ------------------------------------------------------------------------------
function Finalize-Install {
	New-Directory2 -Path "${env:USERPROFILE}\.local\bin"
	Update-CliinstPath -BinPath "${env:USERPROFILE}\.local\bin" -IsSystemWide $false
	Write-Host "> Success."
}
