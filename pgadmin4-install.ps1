################################################################################
#
#  pgadmin4-install
#
#  Install/Update pgAdmin 4 for current user. This also works as a version manager.
#  If version is not specified, the latest version will be installed.
#
#  Homepage: https://www.pgadmin.org/
#
#  Prerequisites:
#    - innounp
#    - Microsoft Visual C++ Redistributable
#
#  Usage:
#    pgadmin4-install [<version>]
#
#  Example:
#    pgadmin4-install
#    pgadmin4-install 9.17
#    pgadmin4-install v9.17
#
#  MIT License.
#  Copyright (C) 2025 Nguyen Nhat Tung.
#
################################################################################

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# Application info
$PROGRAM_ID = "pgAdmin 4"
$PROGRAM_NAME = "pgAdmin 4"
$PROGRAM_EXEC = "pgAdmin4.exe"

# Shared library
. "${PSScriptRoot}\shared\install-common.ps1"
. "${PSScriptRoot}\shared\install-source.ps1"

# ------------------------------------------------------------------------------
# Get latest pgAdmin 4 version from its update check, its GitHub repository has tags but no releases.
# ------------------------------------------------------------------------------
function Get-InstallVersionFromPgAdmin {
	param(
		[Parameter()] [string] $FallbackVersion = ""
	)

	if ("${FallbackVersion}" -eq "") {
		$version = (Invoke-WebRequest -UseBasicParsing "https://www.pgadmin.org/versions.json" | ConvertFrom-Json).pgadmin4.version
	} else {
		$version = ${FallbackVersion}
	}

	Write-Host "> Latest Version:  ${version}"
	return Normalize-InstallVersion -Version "${version}"
}

# Prepare environment
$InstallArgs = Get-InstallArgument -Arguments ${args}
$INSTALL_VERSION = Get-InstallVersionFromPgAdmin -FallbackVersion "$($InstallArgs.Version)"
$InstallEnv = Initialize-InstallEnv -ProgramId "${PROGRAM_ID}" -Version "${INSTALL_VERSION}" -IsApplication

# Download and install binaries
if (!(Test-Path "$($InstallEnv.InstallTarget)" -PathType Container)) {
	$BIN_ARCH_URI_AMD64 = Get-Amd64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_URI_ARM64 = Get-Arm64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_TMP_FILE = "$($InstallEnv.TempTarget).exe"
	Download-UriPerArch -Amd64Uri "${BIN_ARCH_URI_AMD64}" -Arm64Uri "${BIN_ARCH_URI_ARM64}" -OutputPath "${BIN_ARCH_TMP_FILE}"
	New-Directory2 -Path "$($InstallEnv.TempTarget)"
	Extract-InnoSetup -ArchivePath "${BIN_ARCH_TMP_FILE}" -DestinationPath "$($InstallEnv.TempTarget)"
	Remove-Item2 -Path "${BIN_ARCH_TMP_FILE}"
	Move-Item2 -From "$($InstallEnv.TempTarget)\{app}" -To "$($InstallEnv.InstallTarget)"
	Remove-Item2 -Path "$($InstallEnv.TempTarget)"
}

# Finalize install
Link-Item2 -From "$($InstallEnv.InstallTarget)" -To "$($InstallEnv.ActiveTarget)" -Overwrite
New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\runtime\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)\runtime" -Destination "$($InstallEnv.DesktopRoot)"
New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\runtime\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)\runtime" -Destination "$($InstallEnv.StartMenuRoot)"
Finalize-Install
