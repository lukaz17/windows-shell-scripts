################################################################################
#
#  install-source
#  Libraries to support *-install scripts
#
#  MIT License.
#  Copyright (C) 2025 Nguyen Nhat Tung.
#
################################################################################

Set-StrictMode -Version Latest

# ------------------------------------------------------------------------------
# Known program sources.
# ------------------------------------------------------------------------------
$Script:ProgramSourceTable = @{
	"7-Zip" = @{
		GithubOwner      = "ip7z"
		GithubRepo       = "7zip"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/ip7z/7zip/releases/download/${version}/7z$(${version}.Replace('.',''))-x64.exe" }
		Arm64Uri         = { param($version) "https://github.com/ip7z/7zip/releases/download/${version}/7z$(${version}.Replace('.',''))-arm64.exe" }
	}
	"Bifrost HTTP" = @{
		GithubOwner      = "maximhq"
		GithubRepo       = "bifrost"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://downloads.getmaxim.ai/bifrost/v${version}/windows/amd64/bifrost-http.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"btop4win" = @{
		GithubOwner      = "aristocratos"
		GithubRepo       = "btop4win"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-Btop4winUri -Version "${version}" }
		Arm64Uri         = { param($version) "" }
	}
	"Bun" = @{
		GithubOwner      = "oven-sh"
		GithubRepo       = "bun"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-windows-x64.zip" }
		Arm64Uri         = { param($version) "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-windows-aarch64.zip" }
	}
	"Circom" = @{
		GithubOwner      = "iden3"
		GithubRepo       = "circom"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/iden3/circom/releases/download/v${version}/circom-windows-amd64.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"CPU-Z" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://download.cpuid.com/cpu-z/cpu-z_${version}-en.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Fan Control" = @{
		GithubOwner      = "Rem0o"
		GithubRepo       = "FanControl.Releases"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-FanControlUri -Version "${version}" }
		Arm64Uri         = { param($version) Get-FanControlUri -Version "${version}" }
	}
	"FFmpeg" = @{
		GithubOwner      = "GyanD"
		GithubRepo       = "codexffmpeg"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/GyanD/codexffmpeg/releases/download/${version}/ffmpeg-${version}-full_build.7z" }
		Arm64Uri         = { param($version) "" }
	}
	"Floorp" = @{
		GithubOwner      = "Floorp-Projects"
		GithubRepo       = "Floorp"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-FloorpUri -Version "${version}" }
		Arm64Uri         = { param($version) "" }
	}
	"Foundry" = @{
		GithubOwner      = "foundry-rs"
		GithubRepo       = "foundry"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/foundry-rs/foundry/releases/download/v${version}/foundry_v${version}_win32_amd64.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Gitea" = @{
		GithubOwner      = "go-gitea"
		GithubRepo       = "gitea"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-GiteaUri -Version "${version}" -Arch "amd64" }
		Arm64Uri         = { param($version) Get-GiteaUri -Version "${version}" -Arch "arm64" }
	}
	"Go" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://go.dev/dl/go${version}.windows-amd64.zip" }
		Arm64Uri         = { param($version) "https://go.dev/dl/go${version}.windows-arm64.zip" }
	}
	"GolangCI Lint" = @{
		GithubOwner      = "golangci"
		GithubRepo       = "golangci-lint"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/golangci/golangci-lint/releases/download/v${version}/golangci-lint-${version}-windows-amd64.zip" }
		Arm64Uri         = { param($version) "https://github.com/golangci/golangci-lint/releases/download/v${version}/golangci-lint-${version}-windows-arm64.zip" }
	}
	"Hugo" = @{
		GithubOwner      = "gohugoio"
		GithubRepo       = "hugo"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/gohugoio/hugo/releases/download/v${version}/hugo_extended_withdeploy_${version}_windows-amd64.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"HWiNFO" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = "hwinfo"
		Amd64Uri         = { param($version) "https://sourceforge.net/projects/hwinfo/files/Windows_Portable/hwi_$(${version}.Replace('.','')).zip/download" }
		Arm64Uri         = { param($version) "" }
	}
	"HWMonitor" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://download.cpuid.com/hwmonitor/hwmonitor_${version}.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"innounp" = @{
		GithubOwner      = "jrathlev"
		GithubRepo       = "InnoUnpacker-Windows-GUI"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "" }
		Arm64Uri         = { param($version) "" }
	}
	"Jellyfin" = @{
		GithubOwner      = "jellyfin"
		GithubRepo       = "jellyfin"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://repo.jellyfin.org/files/server/windows/stable/v${version}/amd64/jellyfin_${version}-amd64.zip" }
		Arm64Uri         = { param($version) "https://repo.jellyfin.org/files/server/windows/stable/v${version}/arm64/jellyfin_${version}-arm64.zip" }
	}
	"KeePassXC" = @{
		GithubOwner      = "keepassxreboot"
		GithubRepo       = "keepassxc"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-KeePassXcUri -Version "${version}" -Arch "x64" }
		Arm64Uri         = { param($version) Get-KeePassXcUri -Version "${version}" -Arch "ARM64" }
	}
	"Kilo Code" = @{
		GithubOwner      = "Kilo-Org"
		GithubRepo       = "kilocode"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/Kilo-Org/kilocode/releases/download/v${version}/kilo-windows-x64.zip" }
		Arm64Uri         = { param($version) "https://github.com/Kilo-Org/kilocode/releases/download/v${version}/kilo-windows-arm64.zip" }
	}
	"LibreWolf" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-LibreWolfUri -Version "${version}" -Arch "x86_64" }
		Arm64Uri         = { param($version) Get-LibreWolfUri -Version "${version}" -Arch "arm64" }
	}
	"LocalAI" = @{
		GithubOwner      = "mudler"
		GithubRepo       = "LocalAI"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/mudler/LocalAI/releases/download/v${version}/local-ai-v${version}-windows-amd64.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"MariaDB" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-MariaDbUri -Version "${version}" }
		Arm64Uri         = { param($version) "" }
	}
	"MediaInfo" = @{
		GithubOwner      = "MediaArea"
		GithubRepo       = "MediaInfo"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://mediaarea.net/download/binary/mediainfo/${version}/MediaInfo_CLI_${version}_Windows_x64.zip" }
		Arm64Uri         = { param($version) "https://mediaarea.net/download/binary/mediainfo/${version}/MediaInfo_CLI_${version}_Windows_ARM64.zip" }
	}
	"MongoDB Compass" = @{
		GithubOwner      = "mongodb-js"
		GithubRepo       = "compass"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://downloads.mongodb.com/compass/mongodb-compass-${version}-win32-x64.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Mozilla Firefox" = @{
		GithubOwner      = "mozilla-firefox"
		GithubRepo       = "firefox"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://ftp.mozilla.org/pub/firefox/releases/${version}/win64/en-US/Firefox%20Setup%20${version}.exe" }
		Arm64Uri         = { param($version) "https://ftp.mozilla.org/pub/firefox/releases/${version}/win64-aarch64/en-US/Firefox%20Setup%20${version}.exe" }
	}
	"Mozilla Thunderbird" = @{
		GithubOwner      = "thunderbird"
		GithubRepo       = "thunderbird-desktop"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://ftp.mozilla.org/pub/thunderbird/releases/${version}/win64/en-US/Thunderbird%20Setup%20${version}.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"MSYS2" = @{
		GithubOwner      = "msys2"
		GithubRepo       = "msys2-installer"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/msys2/msys2-installer/releases/download/${version}/msys2-base-x86_64-$(${version}.Replace('-','')).tar.zst" }
		Arm64Uri         = { param($version) "" }
	}
	"NGINX" = @{
		GithubOwner      = "nginx"
		GithubRepo       = "nginx"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://nginx.org/download/nginx-${version}.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Nodejs" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://nodejs.org/dist/v${version}/node-v${version}-win-x64.zip" }
		Arm64Uri         = {
			param($version)
			# Windows ARM64 builds start at 19.9.0
			if (Test-VersionAtLeast -Version "${version}" -Anchor "19.9.0") {
				"https://nodejs.org/dist/v${version}/node-v${version}-win-arm64.zip"
			} else {
				""
			}
		}
	}
	"Notepad++" = @{
		GithubOwner      = "notepad-plus-plus"
		GithubRepo       = "notepad-plus-plus"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v${version}/npp.${version}.portable.x64.7z" }
		Arm64Uri         = { param($version) "https://github.com/notepad-plus-plus/notepad-plus-plus/releases/download/v${version}/npp.${version}.portable.arm64.zip" }
	}
	"NSSM" = @{
		GithubOwner      = "tforce-io"
		GithubRepo       = "nssm"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/tforce-io/nssm/releases/download/v${version}/nssm-${version}.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Ollama" = @{
		GithubOwner      = "ollama"
		GithubRepo       = "ollama"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/ollama/ollama/releases/download/v${version}/ollama-windows-amd64.zip" }
		Arm64Uri         = { param($version) "https://github.com/ollama/ollama/releases/download/v${version}/ollama-windows-arm64.zip" }
	}
	"OpenCode" = @{
		GithubOwner      = "anomalyco"
		GithubRepo       = "opencode"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-OpenCodeUri -Version "${version}" -Arch "x64" }
		Arm64Uri         = { param($version) Get-OpenCodeUri -Version "${version}" -Arch "arm64" }
	}
	"pgAdmin 4" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://ftp.postgresql.org/pub/pgadmin/pgadmin4/v${version}/windows/pgadmin4-${version}-x64.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"PHP" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-PhpUri -Version "${version}" }
		Arm64Uri         = { param($version) "" }
	}
	"pnpm" = @{
		GithubOwner      = "pnpm"
		GithubRepo       = "pnpm"
		SourceForgeProj  = ""
		Amd64Uri         = {
			param($version)
			if (Test-VersionAtLeast -Version "${version}" -Anchor "11") {
				"https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-win32-x64.zip"
			} else {
				"https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-win-x64.exe"
			}
		}
		Arm64Uri         = {
			param($version)
			if (Test-VersionAtLeast -Version "${version}" -Anchor "11") {
				"https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-win32-arm64.zip"
			} else {
				"https://github.com/pnpm/pnpm/releases/download/v${version}/pnpm-win-arm64.exe"
			}
		}
	}
	"PostgreSQL" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://get.enterprisedb.com/postgresql/postgresql-${version}-1-windows-x64-binaries.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Qdrant" = @{
		GithubOwner      = "qdrant"
		GithubRepo       = "qdrant"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/qdrant/qdrant/releases/download/v${version}/qdrant-x86_64-pc-windows-msvc.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"rustup" = @{
		GithubOwner      = "rust-lang"
		GithubRepo       = "rustup"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://static.rust-lang.org/rustup/archive/${version}/x86_64-pc-windows-msvc/rustup-init.exe" }
		Arm64Uri         = { param($version) "https://static.rust-lang.org/rustup/archive/${version}/aarch64-pc-windows-msvc/rustup-init.exe" }
	}
	"Sass" = @{
		GithubOwner      = "sass"
		GithubRepo       = "dart-sass"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/sass/dart-sass/releases/download/${version}/dart-sass-${version}-windows-x64.zip" }
		Arm64Uri         = { param($version) "https://github.com/sass/dart-sass/releases/download/${version}/dart-sass-${version}-windows-arm64.zip" }
	}
	"ShareX" = @{
		GithubOwner      = "ShareX"
		GithubRepo       = "ShareX"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/ShareX/ShareX/releases/download/v${version}/ShareX-${version}-portable-x64.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Standard Notes" = @{
		GithubOwner      = "standardnotes"
		GithubRepo       = "app"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/standardnotes/app/releases/download/%40standardnotes/desktop%40${version}/standard-notes-${version}-win-x64.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"Syncthing" = @{
		GithubOwner      = "syncthing"
		GithubRepo       = "syncthing"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/syncthing/syncthing/releases/download/v${version}/syncthing-windows-amd64-v${version}.zip" }
		Arm64Uri         = { param($version) "https://github.com/syncthing/syncthing/releases/download/v${version}/syncthing-windows-arm64-v${version}.zip" }
	}
	"Tabby" = @{
		GithubOwner      = "Eugeny"
		GithubRepo       = "tabby"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/Eugeny/tabby/releases/download/v${version}/tabby-${version}-portable-x64.zip" }
		Arm64Uri         = { param($version) "https://github.com/Eugeny/tabby/releases/download/v${version}/tabby-${version}-portable-arm64.zip" }
	}
	"Telegram" = @{
		GithubOwner      = "telegramdesktop"
		GithubRepo       = "tdesktop"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-TelegramUri -Version "${version}" -Arch "x64" }
		Arm64Uri         = { param($version) Get-TelegramUri -Version "${version}" -Arch "arm64" }
	}
	"TFunifiler" = @{
		GithubOwner      = "tforceaio"
		GithubRepo       = "tf-unifiler"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/tforceaio/tf-unifiler/releases/download/v${version}/unifiler-v${version}-windows-amd64.zip" }
		Arm64Uri         = { param($version) "https://github.com/tforceaio/tf-unifiler/releases/download/v${version}/unifiler-v${version}-windows-arm64.zip" }
	}
	"Unikey" = @{
		GithubOwner      = ""
		GithubRepo       = ""
		SourceForgeProj  = "unikey"
		Amd64Uri         = { param($version) "" }
		Arm64Uri         = { param($version) "" }
	}
	"uv" = @{
		GithubOwner      = "astral-sh"
		GithubRepo       = "uv"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/astral-sh/uv/releases/download/${version}/uv-x86_64-pc-windows-msvc.zip" }
		Arm64Uri         = { param($version) "https://github.com/astral-sh/uv/releases/download/${version}/uv-aarch64-pc-windows-msvc.zip" }
	}
	"Visual Studio Code" = @{
		GithubOwner      = "microsoft"
		GithubRepo       = "vscode"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://update.code.visualstudio.com/${version}/win32-x64-archive/stable" }
		Arm64Uri         = { param($version) "https://update.code.visualstudio.com/${version}/win32-arm64-archive/stable" }
	}
	"w64devkit" = @{
		GithubOwner      = "skeeto"
		GithubRepo       = "w64devkit"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/skeeto/w64devkit/releases/download/v${version}/w64devkit-x64-${version}.7z.exe" }
		Arm64Uri         = { param($version) "" }
	}
	"Waterfox" = @{
		GithubOwner      = "BrowserWorks"
		GithubRepo       = "Waterfox"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) Get-WaterfoxUri -Version "${version}" -Arch "x86_64" }
		Arm64Uri         = { param($version) Get-WaterfoxUri -Version "${version}" -Arch "aarch64" }
	}
	"WezTerm" = @{
		GithubOwner      = "wezterm"
		GithubRepo       = "wezterm"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/wezterm/wezterm/releases/download/${version}/WezTerm-windows-${version}.zip" }
		Arm64Uri         = { param($version) "" }
	}
	"Windows Terminal" = @{
		GithubOwner      = "microsoft"
		GithubRepo       = "terminal"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/microsoft/terminal/releases/download/v${version}/Microsoft.WindowsTerminal_${version}_x64.zip" }
		Arm64Uri         = { param($version) "https://github.com/microsoft/terminal/releases/download/v${version}/Microsoft.WindowsTerminal_${version}_arm64.zip" }
	}
	"yt-dlp" = @{
		GithubOwner      = "yt-dlp"
		GithubRepo       = "yt-dlp"
		SourceForgeProj  = ""
		Amd64Uri         = { param($version) "https://github.com/yt-dlp/yt-dlp/releases/download/${version}/yt-dlp.exe" }
		Arm64Uri         = { param($version) "https://github.com/yt-dlp/yt-dlp/releases/download/${version}/yt-dlp_arm64.exe" }
	}
}

$Script:ProgramUriTable = @{
	# Releases are tagged with the GUI version, the innounp version is in their release notes
	"innounp" = @{
		"2.71.4" = @{
			Amd64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/ui_2_2_14/innounp-2.zip"
			Arm64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/ui_2_2_14/innounp-2.zip"
		}
		"2.67.11" = @{
			Amd64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/oi_2_2_11/innounp-2.zip"
			Arm64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/oi_2_2_11/innounp-2.zip"
		}
		"2.67.9" = @{
			Amd64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/ui_2_2_9/innounp-2.zip"
			Arm64Uri = "https://github.com/jrathlev/InnoUnpacker-Windows-GUI/releases/download/ui_2_2_9/innounp-2.zip"
		}
	}
	"Unikey" = @{
		"4.6-rc2" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.6%20RC2/unikey46RC2-230919-win64.zip/download"
			Arm64Uri = ""
		}
		"4.6-rc1" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.6%20RC1/unikey46RC1-230912-win64.zip/download"
			Arm64Uri = ""
		}
		"4.3-rc5" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.3%20RC5/unikey43RC5-200929-win64.zip/download"
			Arm64Uri = ""
		}
		"4.3-rc4" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.3%20RC4/unikey43RC4-180714-win64.zip/download"
			Arm64Uri = ""
		}
		"4.3-rc3" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.3%20RC3/unikey43RC3-180702-win64.zip/download"
			Arm64Uri = ""
		}
		"4.3-rc1" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.3%20RC1/unikey43RC1-180623-win64.zip/download"
			Arm64Uri = ""
		}
		"4.2-rc4" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.2%20RC4/unikey42RC4-140823-win64.zip/download"
			Arm64Uri = ""
		}
		"4.2-rc3" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.2%20RC3/unikey42RC3-140427-win64.zip/download"
			Arm64Uri = ""
		}
		"4.2-rc1" = @{
			Amd64Uri = "https://sourceforge.net/projects/unikey/files/unikey-win/4.2%20RC1/unikey42RC1-131228-win64.zip/download"
			Arm64Uri = ""
		}
	}
}

# ------------------------------------------------------------------------------
# Return btop4win binaries download URL, of its LHM build for a version with -lhm.
# ------------------------------------------------------------------------------
function Get-Btop4winUri {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	# LHM builds start at 1.0.1, 1.0.0 has an OHMR build instead
	$coreVersion = "${Version}" -replace "-lhm$", ""
	if ("${coreVersion}" -eq "${Version}") {
		$asset = "btop4win-x64.zip"
	} elseif (Test-VersionAtLeast -Version "${coreVersion}" -Anchor "1.0.1") {
		$asset = "btop4win-LHM-x64.zip"
	} else {
		return ""
	}

	return "https://github.com/aristocratos/btop4win/releases/download/v${coreVersion}/${asset}"
}

# ------------------------------------------------------------------------------
# Return FanControl binaries download URL.
# ------------------------------------------------------------------------------
function Get-FanControlUri {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	if (Test-VersionAtLeast -Version "${Version}" -Anchor "248") {
		$asset = "FanControl_${Version}_net_10_0.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "183") {
		$asset = "FanControl_${Version}_net_8_0.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "174") {
		$asset = "FanControl_net_8_0.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "137") {
		$asset = "FanControl_net_7_0.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "134") {
		$asset = "FanControl_net6.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "131") {
		$asset = "FanControlnet60.zip"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "128") {
		$asset = "FanControl-net6.0.zip"
	} else {
		$asset = "FanControl.zip"
	}

	return "https://github.com/Rem0o/FanControl.Releases/releases/download/V${Version}/${asset}"
}

# ------------------------------------------------------------------------------
# Return Floorp binaries download URL.
# ------------------------------------------------------------------------------
function Get-FloorpUri {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	# Releases before 12 cannot be downloaded: their tags were deleted, so their assets return 404
	if (Test-VersionAtLeast -Version "${Version}" -Anchor "12.3.0") {
		$asset = "floorp-windows-x86_64.installer.exe"
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "12.0.5") {
		$asset = "floorp-win64.installer.exe"
	} else {
		$asset = "floorp-win64-installer.exe"
	}

	return "https://github.com/Floorp-Projects/Floorp/releases/download/v${Version}/${asset}"
}

# ------------------------------------------------------------------------------
# Return Gitea binaries download URL.
# ------------------------------------------------------------------------------
function Get-GiteaUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	if (Test-VersionAtLeast -Version "${Version}" -Anchor "28") {
		$asset = "gitea-${Version}-windows-${Arch}.exe.xz"
	} else {
		$asset = "gitea-${Version}-windows-4.0-${Arch}.exe.xz"
	}

	return "https://github.com/go-gitea/gitea/releases/download/v${Version}/${asset}"
}

# ------------------------------------------------------------------------------
# Return KeePassXC binaries download URL.
# ------------------------------------------------------------------------------
function Get-KeePassXcUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	# Windows ARM64 builds start at 2.8.0; earlier releases name their AMD64 build Win64
	if (Test-VersionAtLeast -Version "${Version}" -Anchor "2.8") {
		$asset = "KeePassXC-${Version}-${Arch}.zip"
	} elseif ("${Arch}" -ne "x64") {
		return ""
	} elseif (Test-VersionAtLeast -Version "${Version}" -Anchor "2.7") {
		$asset = "KeePassXC-${Version}-Win64.zip"
	} else {
		$asset = "KeePassXC-${Version}-Win64-portable.zip"
	}

	return "https://github.com/keepassxreboot/keepassxc/releases/download/${Version}/${asset}"
}

# ------------------------------------------------------------------------------
# Return LibreWolf binaries download URL.
# ------------------------------------------------------------------------------
function Get-LibreWolfUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	# Releases moved from GitLab to dl.librewolf.net; 147.0-1 to 147.0.3-2 are on neither, so they return 404
	if (Test-VersionAtLeast -Version "${Version}" -Anchor "147.0.4-1") {
		$baseUri = "https://dl.librewolf.net/librewolf/${Version}"
	} else {
		$baseUri = "https://gitlab.com/api/v4/projects/librewolf-community%2Fbrowser%2Fbsys6/packages/generic/librewolf/${Version}"
	}

	return "${baseUri}/librewolf-${Version}-windows-${Arch}-package.zip"
}

# ------------------------------------------------------------------------------
# Return MariaDB binaries download URL.
# ------------------------------------------------------------------------------
function Get-MariaDbUri {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	# The URL follows a pattern, but only the API tells whether a release has a Windows ZIP, so it must not be built from the version
	$apiResponse = Invoke-WebRequest -UseBasicParsing "https://downloads.mariadb.org/rest-api/mariadb/${Version}" | ConvertFrom-Json
	$matchedFile =$($apiResponse.release_data.${Version}.files) | Where-Object {
		$_.package_type -eq "ZIP file" -and
		$_.os -eq "Windows" -and
		$_.cpu -eq "x86_64" -and
		$_.file_name -notmatch "debugsymbols"
	} | Select-Object -First 1
	if ($null -eq ${matchedFile}) {
		Write-Output "Get-MariaDbUri: No matching file found for version ${Version}"
		exit 1
	}

	return $($matchedFile.file_download_url)
}

# ------------------------------------------------------------------------------
# Return OpenCode binaries download URL.
# ------------------------------------------------------------------------------
function Get-OpenCodeUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	if (Test-VersionAtLeast -Version "${Version}" -Anchor "2") {
		$baseUri = "https://opencode.ai/files/bin/${Version}"
	} else {
		$baseUri = "https://github.com/anomalyco/opencode/releases/download/v${Version}"
	}

	return "${baseUri}/opencode-windows-${Arch}.zip"
}

# ------------------------------------------------------------------------------
# Return PHP binaries download URL.
# ------------------------------------------------------------------------------
function Get-PhpUri {
	param(
		[Parameter(Mandatory)] [string] $Version
	)

	$uri = (Get-PhpArchiveUri)[${Version}]
	if ($null -eq ${uri}) {
		Write-Output "Get-PhpUri: No matching file found for version ${Version}"
		exit 1
	}

	return ${uri}
}

# ------------------------------------------------------------------------------
# Return the download URL of every PHP build in the archive, keyed by version.
# ------------------------------------------------------------------------------
function Get-PhpArchiveUri {
	# The archive holds every build, the current one included; releases/ drops a build once superseded
	$archiveUri = "https://windows.php.net/downloads/releases/archives"
	$listing = (Invoke-WebRequest -UseBasicParsing "${archiveUri}/").Content

	# NTS build keyed by version: thread safety serves only Apache mod_php, CLI and FastCGI run one request per process
	# TS build keyed by version and -ts, such as 8.4.27-1-ts, for Apache mod_php
	# The compiler in the file name changes between series, so the name is read, not built from the version
	$uris = @{}
	foreach ($fileMatch in [regex]::Matches(${listing}, "php-(\d+\.\d+\.\d+(?:-\d+)?)-(nts-)?Win32-[A-Za-z0-9]+-x64\.zip")) {
		$threadSafeSuffix = if ($fileMatch.Groups[2].Success) { "" } else { "-ts" }
		$uris["$($fileMatch.Groups[1].Value)${threadSafeSuffix}"] = "${archiveUri}/$($fileMatch.Value)"
	}

	return ${uris}
}

# ------------------------------------------------------------------------------
# Return Telegram binaries download URL.
# ------------------------------------------------------------------------------
function Get-TelegramUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	# Windows AMD64 builds start at 2.6.1 and ARM64 builds at 5.7.2, earlier releases have 32-bit builds only
	$firstVersion = if ("${Arch}" -eq "arm64") { "5.7.2" } else { "2.6.1" }
	if (!(Test-VersionAtLeast -Version "${Version}" -Anchor "${firstVersion}")) {
		return ""
	}

	# Assets are renamed from 7.2.6, such as tportable-arm64.7.2.5.zip to td-portable-win-arm-7.2.6.zip
	if (Test-VersionAtLeast -Version "${Version}" -Anchor "7.2.6") {
		$assetArch = if ("${Arch}" -eq "arm64") { "arm" } else { "${Arch}" }
		$asset = "td-portable-win-${assetArch}-${Version}.zip"
	} else {
		$asset = "tportable-${Arch}.${Version}.zip"
	}

	return "https://github.com/telegramdesktop/tdesktop/releases/download/v${Version}/${asset}"
}

# ------------------------------------------------------------------------------
# Return Waterfox binaries download URL.
# ------------------------------------------------------------------------------
function Get-WaterfoxUri {
	param(
		[Parameter(Mandatory)] [string] $Version,
		[Parameter(Mandatory)] [string] $Arch
	)

	# Releases before 6.5.0 are tagged with a G, such as G6.0.20
	if (Test-VersionAtLeast -Version "${Version}" -Anchor "6.5.0") {
		$tag = "${Version}"
	} else {
		$tag = "G${Version}"
	}

	return "https://cdn.waterfox.com/waterfox/releases/${tag}/WINNT_${Arch}/Waterfox%20Setup%20${tag}.exe"
}

# ------------------------------------------------------------------------------
# Return source info for a Program ID.
# ------------------------------------------------------------------------------
function Get-InstallSource {
	param(
		[Parameter(Mandatory)] [string] $ProgramId
	)

	$entry = $Script:ProgramSourceTable[${ProgramId}]
	if ($null -eq ${entry}) {
		Write-Output "Get-InstallSource: Unknown Program ID ${ProgramId}"
		exit 1
	}

	return @{
		GithubOwner = $($entry.GithubOwner)
		GithubRepo  = $($entry.GithubRepo)
	}
}

# ------------------------------------------------------------------------------
# Return the download URI for AMD64 for a Program ID.
# ------------------------------------------------------------------------------
function Get-Amd64Uri {
	param(
		[Parameter(Mandatory)] [string] $ProgramId,
		[Parameter(Mandatory)] [string] $InstallVersion
	)

	$uriEntry = $Script:ProgramUriTable[$ProgramId]
	if ($null -ne $uriEntry) {
		$versionEntry = $uriEntry[$InstallVersion]
		if ($null -ne $versionEntry -and ![string]::IsNullOrEmpty($versionEntry.Amd64Uri)) {
			return $versionEntry.Amd64Uri
		}
	}

	$entry = $Script:ProgramSourceTable[${ProgramId}]
	if ($null -eq ${entry}) {
		Write-Output "Get-Amd64Uri: Unknown Program ID ${ProgramId}"
		exit 1
	}
	if ($null -eq $($entry.Amd64Uri)) {
		Write-Output "Get-Amd64Uri: No AMD64 URI configured for ${ProgramId}"
		exit 1
	}

	return & $entry.Amd64Uri ${InstallVersion}
}

# ------------------------------------------------------------------------------
# Return the download URI for ARM64 for a Program ID.
# ------------------------------------------------------------------------------
function Get-Arm64Uri {
	param(
		[Parameter(Mandatory)] [string] $ProgramId,
		[Parameter(Mandatory)] [string] $InstallVersion
	)

	$uriEntry = $Script:ProgramUriTable[$ProgramId]
	if ($null -ne $uriEntry) {
		$versionEntry = $uriEntry[$InstallVersion]
		if ($null -ne $versionEntry -and ![string]::IsNullOrEmpty($versionEntry.Arm64Uri)) {
			return $versionEntry.Arm64Uri
		}
	}

	$entry = $Script:ProgramSourceTable[${ProgramId}]
	if ($null -eq ${entry}) {
		Write-Output "Get-Arm64Uri: Unknown Program ID ${ProgramId}"
		exit 1
	}
	if ($null -eq $($entry.Arm64Uri)) {
		Write-Output "Get-Arm64Uri: No ARM64 URI configured for ${ProgramId}"
		exit 1
	}

	return & $entry.Arm64Uri ${InstallVersion}
}

# ------------------------------------------------------------------------------
# Return the versions with a mapped download URI for a Program ID.
# ------------------------------------------------------------------------------
function Get-MappedVersion {
	param(
		[Parameter(Mandatory)] [string] $ProgramId
	)

	$uriEntry = $Script:ProgramUriTable[${ProgramId}]
	if ($null -eq ${uriEntry}) {
		return @()
	}

	return @(${uriEntry}.Keys)
}
