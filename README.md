# Windows Shell Scripts

Collection of cmd and ps1 for convenience.

## How to use

The scripts can be run from any folder, but must stay in this repository, because they load `shared` and the bundled 7-Zip from it.

Each script is a `.ps1` file with a `.cmd` wrapper of the same name, so it runs by name in both PowerShell and Command Prompt. The comment at the top of each `.ps1` file describes its usage.

The scripts run on Windows PowerShell 5.1, which comes with Windows 10 and 11. Downloads use `curl.exe` if available and PowerShell otherwise. Archives are extracted with `7z` from your `PATH` if available and the bundled 7-Zip otherwise. The only tool you may need to add is `git`, to check out and update this repository:

```
winget install --id Git.Git --exact --source winget
```

Windows 10 and 11 block PowerShell scripts by default, and that blocks the `.cmd` wrappers too. Allow scripts for your account:

```
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Check out this repository in the folder where you want to keep it, then run `cliinst-install` once to add it to your `PATH`:

```
git clone https://github.com/lukaz17/windows-shell-scripts.git D:\Bin\CliInst
D:\Bin\CliInst\cliinst-install
```

It asks for each of the [settings](#settings) in turn; press Enter at each prompt to keep the default. Open a new terminal to run the scripts by name. To update them later, run `cliinst-update`.

### Installing programs

Run an installer by name for the latest version, or pass a version, with or without the leading `v`:

```
go-install
go-install 1.27.1
```

These installers cannot look up the latest version, so the version is required: `cpuz-install`, `ffmpeg-install`, `firefox-install`, `hwinfo-install`, `hwmonitor-install`, `mariadb-install`, `php-install`, `postgresql-install`, `thunderbird-install`, and `unikey-install`.

`innounp-install` installs only the versions listed in `shared\install-source.ps1`, as innounp's releases are tagged with the version of its GUI. Pass a series, such as `innounp-install 2.67`, for its newest listed version.

Each version stays in its own `<Program>-v<version>` folder, and `active-release` next to it is the version in use. Run an installer with another version to switch to it. A version already on disk is not downloaded again. Some installers keep more than one `active-release`:

- `btop4win-install` keeps `active-release-plain` for its plain build and `active-release-lhm` for its LHM build.
- `mariadb-install`, `nodejs-install`, and `postgresql-install` keep one `active-release-v<major>` per major version.
- `php-install` keeps one `active-release-v<minor>`, such as `active-release-v8.4`, per minor version, plus `active-release-v<minor>-ts` for its Thread Safe build.

`btop4win-install`, `mariadb-install`, `nodejs-install`, `php-install`, and `postgresql-install` add nothing to `PATH` unless you pass `--default`, which makes that major version the default, that minor version for `php-install`, or that build for `btop4win-install`. `active-release` then points to its `active-release-v<major>`, `active-release-v<minor>`, or `active-release-<build>`, so later updates of that version carry over, and `active-release\bin` goes on `PATH`, or `active-release` itself for `btop4win-install`, `nodejs-install`, and `php-install`. Pass `--default` with another version to switch:

```
postgresql-install 17.7 --default
```

`btop4win-install` installs the plain build, which runs without administrator rights. Add `-lhm` to the version, such as `1.0.5-lhm`, or pass `-lhm` alone for the latest version, to install the LHM build side by side, in its own `btop4win-v<version>-lhm` folder: it also monitors the GPU and CPU temperatures, but runs only from an elevated terminal, and has no build for version 1.0.0. Both builds share `config\btop.conf` next to `active-release`, and every version gets a hard link to it as its own `btop.conf`, so your settings carry over to later updates and between builds. Most editors keep the link when saving, but one that saves by replacing the file breaks it. In a systemwide install, only btop4win running as administrator can save your settings.

`msys2-install` takes the date of an MSYS2 release, such as `2025-06-22`. It adds nothing to `PATH`, as MSYS2's tools clash with Windows commands of the same name, such as `find`, and sets `MSYS2_ROOT` to the version folder instead of `active-release`, as MSYS2 advises against links in its path. MSYS2 also needs a path without spaces or non-ASCII characters, so `msys2-install` stops in an elevated terminal unless you choose an install folder without them with `cliinst-install -UsrLocalShare`. Each version is a fresh MSYS2, without the packages you installed in another version with `pacman`.

`nginx-install` puts `active-release` on `PATH`, but nginx finds its files relative to the current folder, so run it from `active-release`, or pass that folder with `-p`. Every version shares the `conf` folder next to `active-release`, created from the `conf` of the first version you install, so your settings carry over to later updates, and the default files of a later version, such as `mime.types`, don't replace yours. `html` and `logs` stay in each version's folder, so stop nginx before you switch versions, as `nginx -s` reads the process ID from the `logs` folder of the version it runs from.

`nodejs-install --default` also sets `npm_config_cache` to `.Nodejs\cache` and `npm_config_prefix` to `.Nodejs` in the `CLIINST_USR_PROFILE` folder, and adds `.Nodejs` to `CLIINST_USR_PATH`, so the npm cache and global packages are shared by all major versions and stay in your account's folder, even for a systemwide install.

`pgadmin4-install` needs innounp to unpack the pgAdmin installer, which 7-Zip cannot open. Run `innounp-install` first, then open a new terminal.

`php-install` takes a minor version, such as `8.4`, for its newest build, or a full version, such as `8.4.27`. It installs the Non Thread Safe build, which runs `php` from the command line and `php-cgi` as a FastCGI server, as Windows has no `php-fpm`. Add `-ts` to the version, such as `8.4-ts` or `8.4.27-ts`, to install the Thread Safe build, which Apache `mod_php` needs, side by side with the Non Thread Safe build: it goes in its own `PHP-v<version>-ts` folder and `active-release-v<minor>-ts`, and `php-install 8.4-ts --default` puts it on `PATH`. Each minor version keeps its `php.ini` in `config-v<minor>` next to `active-release-v<minor>`, created from `php.ini-production` the first time, and its Thread Safe build keeps `php-ts.ini` there the same way. Every version gets a hard link to its build's file as its own `php.ini`, so your settings carry over to later updates. Most editors keep the link when saving, but one that saves by replacing the file breaks it.

`telegram-install` makes each version folder read-only for accounts without administrator rights, so Telegram keeps its data in the `%APPDATA%\Telegram Desktop` folder of the account running it, and you stay signed in when you switch versions. Removing a version folder installed systemwide needs administrator rights; you can remove one installed for your account yourself. It also turns off the built-in updater of Telegram 4.10.0 and later, as an update would replace the files of a version folder; run `telegram-install` to update.

Installers support AMD64 and ARM64, and stop with `Unsupported architecture` if a program has no build for your system.

### Visual C++ Redistributable

The programs of these installers need the Microsoft Visual C++ Redistributable, which the installers don't install: `keepassxc-install`, `pgadmin4-install`, and `php-install`. You can install it with the [Visual C++ Redistributable Runtimes All-in-One](https://www.techpowerup.com/download/visual-c-redistributable-runtime-package-all-in-one/) package.

### Install scope

Run a script by name to install for your account only. This installs into `%USERPROFILE%\.local\share\<Program>`, and adds command-line programs to `CLIINST_USR_PATH`, which is on your `PATH`.

To install systemwide, run the script from an elevated terminal, opened with Run as administrator. This installs into `%ProgramFiles%\<Program>`, and adds command-line programs to `CLIINST_PATH`, which is on the system `PATH`.

Every installer also creates `%USERPROFILE%\.local\bin` and adds it to `CLIINST_USR_PATH`, for both install scopes.

Open a new terminal to use a newly installed command. Desktop programs also get shortcuts on the Desktop and in the `Apps` folder of the Start Menu, for your account or for all users.

Some installers also set environment variables. The command decides where they go:

| Command | Installs | Environment variables go to |
|---------|----------|-----------------------------|
| `go-install` | For your account | Your account |
| `go-install` in an elevated terminal | Systemwide | System |
| `sudo go-install` | Systemwide | System |

Variables for data that belongs to an account, such as `GOPATH`, `RUSTUP_HOME`, and `CARGO_HOME`, always go to the account running the script, and the installer creates their folders.

To run the scripts by name from any administrator account, run `D:\Bin\CliInst\cliinst-install` once from an elevated terminal. This adds the repository to the system `PATH`. Scripts in this folder run as administrator, so keep it writable by trusted users only.

### Using sudo

`sudo` runs a command as administrator:

```
sudo go-install 1.27.1
```

In an elevated terminal, it runs the command in place. In a normal terminal, it shows the UAC prompt and runs the command in a new window. That window closes when the command ends, so use an elevated terminal if you need the output.

### Settings

`cliinst-install` stores these settings as environment variables, for your account or, from an elevated terminal, for the system. `CLIINST_USR_PROFILE` always goes to your account. Omit a parameter to keep its setting, or pass `""` to remove it.

```
cliinst-install -UsrLocalShare "D:\Bin" -UsrProfile "D:\Profile" -Tmp "E:\Workspace-CliInst"
```

Run `cliinst-install` without parameters to be asked for each setting in turn. Each prompt shows the current value: press Enter to keep it, type a path to set it, or type `-` to remove it.

| Environment variable | Parameter | Default | Purpose |
|----------------------|-----------|---------|---------|
| `CLIINST_USR_LOCAL_SHARE` | `-UsrLocalShare` | Depends on the install scope | Folder that programs install into, for both install scopes |
| `CLIINST_USR_PROFILE` | `-UsrProfile` | `%USERPROFILE%\.local` | Folder for data that belongs to an account, such as `GOPATH` |
| `CLIINST_TEMP` | `-Tmp` | `%TEMP%` | Folder for downloads and extraction |

### Repairing environment variables

After you delete a program's folder, its paths stay in the environment variables. `cliinst-repair` lists the variables set by the installers, and the entries of `CLIINST_PATH` and `CLIINST_USR_PATH`, that point to a path no longer on disk. An `active-release` junction to a deleted version counts as missing. Pass `-Apply` to remove what is listed:

```
cliinst-repair
cliinst-repair -Apply
```

Run `cliinst-repair -Apply` from an elevated terminal to repair system variables as well as those of your account. A path that cannot be checked, such as one on a drive that is not mounted, stays in place with a warning. The settings above are not repaired.

If a variable is removed for a program you still use, run its installer again to restore it. Open a new terminal to see the changes.

## License

Windows Shell Scripts is licensed under the MIT license. See LICENSE file for more details.

### 7-Zip

The 7-Zip 25.01 binaries in `7z-amd64` and `7z-arm64` are third-party software and are not covered by the MIT license. See the `License.txt` file in each folder for their license. Their [source code](https://www.7-zip.org/a/7z2501-src.7z) is available from the 7-Zip website.
