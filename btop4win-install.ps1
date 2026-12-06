################################################################################
#
#  btop4win-install
#
#  Install/Update btop4win for current user. This also works as a version manager.
#  If version is not specified, the latest version will be installed.
#
#  Homepage: https://github.com/aristocratos/btop4win
#
#  Usage:
#    btop4win-install [<version>][-lhm] [--default]
#
#    -lhm installs the LHM build, side by side with the plain build of the same version.
#    The LHM build also monitors the GPU and CPU temperatures, but runs only as administrator.
#    --default makes this build the one on PATH, later updates of it follow.
#
#  Example:
#    btop4win-install
#    btop4win-install 1.0.5
#    btop4win-install v1.0.5
#    btop4win-install --default
#    btop4win-install -lhm
#    btop4win-install 1.0.5-lhm
#    btop4win-install -lhm --default
#
#  MIT License.
#  Copyright (C) 2025 Nguyen Nhat Tung.
#
################################################################################

$ErrorActionPreference = "Stop"
Set-StrictMode -Version Latest

# Application info
$PROGRAM_ID = "btop4win"
$PROGRAM_NAME = "btop4win"
$PROGRAM_EXEC = "btop4win.exe"

# Shared library
. "${PSScriptRoot}\shared\install-common.ps1"
. "${PSScriptRoot}\shared\install-source.ps1"

# Prepare environment
$InstallArgs = Get-InstallArgument -Arguments ${args}
$InstallSrc = Get-InstallSource -ProgramId "${PROGRAM_ID}"
$LHM_SUFFIX = if ("$($InstallArgs.Version)" -match "-lhm$") { "-lhm" } else { "" }
$REQUESTED_VERSION = "$($InstallArgs.Version)" -replace "-lhm$", ""
$INSTALL_VERSION = Get-InstallVersionFromGithub -Owner "$($InstallSrc.GithubOwner)" -Repo "$($InstallSrc.GithubRepo)" -FallbackVersion "${REQUESTED_VERSION}"
$INSTALL_VERSION = "${INSTALL_VERSION}${LHM_SUFFIX}"
$ACTIVE_TAG = if ("${LHM_SUFFIX}" -ne "") { "lhm" } else { "plain" }
$InstallEnv = Initialize-InstallEnv -ProgramId "${PROGRAM_ID}" -Version "${INSTALL_VERSION}" -ActiveTag "${ACTIVE_TAG}"

# Download and install binaries
if (!(Test-Path "$($InstallEnv.InstallTarget)" -PathType Container)) {
	$BIN_ARCH_URI_AMD64 = Get-Amd64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_URI_ARM64 = Get-Arm64Uri -ProgramId "${PROGRAM_ID}" -InstallVersion "${INSTALL_VERSION}"
	$BIN_ARCH_TMP_FILE = "$($InstallEnv.TempTarget).zip"
	Download-UriPerArch -Amd64Uri "${BIN_ARCH_URI_AMD64}" -Arm64Uri "${BIN_ARCH_URI_ARM64}" -OutputPath "${BIN_ARCH_TMP_FILE}"
	New-Directory2 -Path "$($InstallEnv.TempTarget)"
	Extract-Archive -ArchivePath "${BIN_ARCH_TMP_FILE}" -DestinationPath "$($InstallEnv.TempTarget)" -ScriptRoot "${PSScriptRoot}"
	Remove-Item2 -Path "${BIN_ARCH_TMP_FILE}"
	Remove-Item2 -Path "$($InstallEnv.TempTarget)\btop4win\btop.conf"
	Move-Item2 -From "$($InstallEnv.TempTarget)\btop4win" -To "$($InstallEnv.InstallTarget)"
	Remove-Item2 -Path "$($InstallEnv.TempTarget)"
}

# Setup shared config
$CONFIG_TARGET = "$($InstallEnv.InstallRoot)\config"
$CONFIG_FILE = "${CONFIG_TARGET}\btop.conf"
New-Directory2 -Path "${CONFIG_TARGET}"
if (!(Test-Path "${CONFIG_FILE}" -PathType Leaf)) {
	Write-Host "> Create File:  ${CONFIG_FILE}"
	New-Item -ItemType File -Path "${CONFIG_FILE}" | Out-Null
}
if (!(Test-Path "$($InstallEnv.InstallTarget)\btop.conf")) {
	Link-Item2 -From "${CONFIG_FILE}" -To "$($InstallEnv.InstallTarget)\btop.conf" -Type "HardLink"
}

# Finalize install
Link-Item2 -From "$($InstallEnv.InstallTarget)" -To "$($InstallEnv.ActiveTarget)" -Overwrite
if ($($InstallArgs.IsDefault)) {
	Link-Item2 -From "$($InstallEnv.ActiveTarget)" -To "$($InstallEnv.DefaultTarget)" -Overwrite
	New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)" -Destination "$($InstallEnv.DesktopRoot)"
	New-AppShortcut -ProgramName "${PROGRAM_NAME}" -TargetExe "$($InstallEnv.ActiveTarget)\${PROGRAM_EXEC}" -WorkingDir "$($InstallEnv.ActiveTarget)" -Destination "$($InstallEnv.StartMenuRoot)"
	Update-CliinstPath -BinPath "$($InstallEnv.DefaultTarget)" -IsSystemWide $($InstallEnv.IsAdmin)
}
Finalize-Install
