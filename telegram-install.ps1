################################################################################
#
#  telegram-install
#
#  Install/Update Telegram for current user. This also works as a version manager.
#  If version is not specified, the latest version will be installed.
#
#  Homepage: https://desktop.telegram.org/
#
#  Usage:
#    telegram-install [<version>]
#
#  Example:
#    telegram-install
#    telegram-install 7.4.7
#    telegram-install v7.4.7
#
#  MIT License.
#  Copyright (C) 2025 Nguyen Nhat Tung.
#
################################################################################

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# Application info
$PROGRAM_ID = "Telegram"
$PROGRAM_NAME = "Telegram"
$PROGRAM_EXEC = "Telegram.exe"

# Shared library
. "${PSScriptRoot}\shared\install-common.ps1"
. "${PSScriptRoot}\shared\install-source.ps1"

# ------------------------------------------------------------------------------
# Turn off the built-in updater, which ships inside Telegram.exe, so no file can be removed.
# ------------------------------------------------------------------------------
function Disable-TelegramUpdater {
	param(
		[Parameter(Mandatory)] [string] $AppDir,
		[Parameter(Mandatory)] [string] $ExecPath
	)

	New-Directory2 -Path "${AppDir}\externalupdater.d"
	Write-Host "> Write File:   ${AppDir}\externalupdater.d\cliinst"
	Set-Content -Path "${AppDir}\externalupdater.d\cliinst" -Value ${ExecPath}.Replace("\", "/") -Encoding UTF8
}

# Prepare environment
$InstallArgs = Get-InstallArgument -Arguments ${args}
$InstallSrc = Get-InstallSource -ProgramId "${PROGRAM_ID}"
$INSTALL_VERSION = Get-InstallVersionFromGithub -Owner "$($InstallSrc.GithubOwner)" -Repo "$($InstallSrc.GithubRepo)" -FallbackVersion "$($InstallArgs.Version)"
$InstallEnv = Initialize-InstallEnv -ProgramId "${PROGRAM_ID}" -Version "${INSTALL_VERSION}" -IsApplication

# Download and install binaries
if (!(Test-Path "$($InstallEnv.InstallTarget)" -PathType Container)) {
	$BIN_ARCH_URI_AMD64 = Get-Amd64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_URI_ARM64 = Get-Arm64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_TMP_FILE = "$($InstallEnv.TempTarget).zip"
	Download-UriPerArch -Amd64Uri "${BIN_ARCH_URI_AMD64}" -Arm64Uri "${BIN_ARCH_URI_ARM64}" -OutputPath "${BIN_ARCH_TMP_FILE}"
	New-Directory2 -Path "$($InstallEnv.TempTarget)"
	Extract-Archive -ArchivePath "${BIN_ARCH_TMP_FILE}" -DestinationPath "$($InstallEnv.TempTarget)" -ScriptRoot "${PSScriptRoot}"
	Remove-Item2 -Path "${BIN_ARCH_TMP_FILE}"
	Disable-TelegramUpdater -AppDir "$($InstallEnv.TempTarget)\Telegram" -ExecPath "$($InstallEnv.ActiveTarget)\${PROGRAM_EXEC}"
	Move-Item2 -From "$($InstallEnv.TempTarget)\Telegram" -To "$($InstallEnv.InstallTarget)"
	Remove-Item2 -Path "$($InstallEnv.TempTarget)"
}

# Finalize install
Protect-Directory -Path "$($InstallEnv.InstallTarget)" -IsSystemWide $($InstallEnv.IsAdmin)
Link-Item2 -From "$($InstallEnv.InstallTarget)" -To "$($InstallEnv.ActiveTarget)" -Overwrite
New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)" -Destination "$($InstallEnv.DesktopRoot)"
New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)" -Destination "$($InstallEnv.StartMenuRoot)"
Finalize-Install
