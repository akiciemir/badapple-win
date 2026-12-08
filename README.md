<a id="readme-top"></a>

[![Contributors][contributors-shield]][contributors-url]
[![Forks][forks-shield]][forks-url]
[![Stargazers][stars-shield]][stars-url]
[![Issues][issues-shield]][issues-url]
[![License][license-shield]][license-url]

<br />
<div align="center">
  <a href="https://github.com/akiciemir/badapple-win">
    <img src="assets/badapple.png" alt="Logo" width="240">
  </a>

  <h3 align="center">badapple-win</h3>

  <p align="center">
    Bad Apple!! as ASCII art at 30 fps in your Windows terminal. One line to install, then just type <code>badapple</code>.
    <br />
    <a href="#usage"><strong>Explore the docs »</strong></a>
    <br />
    <br />
    <a href="https://github.com/akiciemir/badapple-win/issues/new?labels=bug">Report Bug</a>
    &middot;
    <a href="https://github.com/akiciemir/badapple-win/issues/new?labels=enhancement">Request Feature</a>
    <br />
    English | <a href="README.tr.md">Türkçe</a>
  </p>
</div>

<details>
  <summary>Table of Contents</summary>
  <ol>
    <li><a href="#about-the-project">About The Project</a><ul><li><a href="#built-with">Built With</a></li></ul></li>
    <li><a href="#getting-started">Getting Started</a><ul><li><a href="#prerequisites">Prerequisites</a></li><li><a href="#installation">Installation</a></li></ul></li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#roadmap">Roadmap</a></li>
    <li><a href="#contributing">Contributing</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
    <li><a href="#acknowledgments">Acknowledgments</a></li>
  </ol>
</details>

<a id="about-the-project"></a>

## About The Project

### Features

- Plays the Bad Apple!! PV as ASCII art at 30 fps in the terminal. Press Ctrl+C to stop.
- One-line install. No admin rights, no restart, no manual PATH editing.
- Works in Windows PowerShell 5.1, PowerShell 7 and cmd.exe.
- Installs Python per-user if it is missing or too old; repairs pip and PATH; safe to run twice.
- Best with Windows Terminal and a monospace font like Cascadia Mono; maximize the window for a sharper picture.
- This repo is only the installer; the player is the `badapple` package on PyPI.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="built-with"></a>

### Built With

* [![PowerShell][PowerShell-badge]][PowerShell-url]
* [![Python][Python-badge]][Python-url]

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="getting-started"></a>

## Getting Started

<a id="prerequisites"></a>

### Prerequisites

- Windows 10 or Windows 11.
- Windows PowerShell 5.1 or PowerShell 7. No admin rights.
- Python 3.9+; the installer installs Python 3.13 per-user if none is found.
- ~600 MB free disk space; ~1 GB if Python must be installed.

<a id="installation"></a>

### Installation

Open **PowerShell** (Windows Terminal recommended) and paste:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | iex
```

Then:

```powershell
badapple
```

That's it. No admin rights, no restart, no manual PATH editing.

#### What the installer takes care of

You don't need anything installed beforehand. The script checks everything and fixes what it can:

| Situation | What happens |
|---|---|
| **No Python** | Offers to install Python 3.13 per-user via `winget`. Falls back to the official python.org installer and **verifies its digital signature** before running it |
| **Python too old** (< 3.9) | Tells you which one it found and installs a newer one |
| **Microsoft Store "python" shortcut** | Detected and ignored (it's only a shortcut that opens the Store) |
| **Python installed but not on PATH** | Finds it in the usual install folders anyway |
| **No pip** | Tries `ensurepip`, then the official `get-pip.py` |
| **`pip` / `python` not recognized** | Adds Python and its `Scripts` folders to your **user** PATH (without breaking existing `%VARIABLES%`) and notifies Windows, so new terminals see it immediately |
| **No internet** | Tells you whether you're offline (DNS fails) or blocked by a firewall/proxy |
| **Corporate proxy** | Uses the system proxy with your Windows credentials; honours `HTTPS_PROXY` |
| **Not enough disk space** | Checks free space on the install and TEMP drives first (~600 MB, ~1 GB if Python is needed). Skips the pip cache when space is tight |
| **Low RAM** | Warns you |
| **Permission errors** | Retries as a per-user install, then upgrades pip and retries once more |
| **Missing Visual C++ runtime** | Detects OpenCV DLL errors and gives you the download link |
| **Non-ASCII user name** (e.g. `Ömer`, `Şükrü`) | The command still works |
| **Restricted execution policy** | Doesn't matter: `badapple` is also a `.cmd` command, not only a PowerShell function |
| **Windows PowerShell 5.1 _and_ PowerShell 7** | The command works in both, plus `cmd.exe` |
| **Running it twice** | Safe. It updates instead of duplicating anything |
| **Something fails** | Shows a clear message. It never closes your window |

#### Update

Run the install line again. It upgrades the package and refreshes the command.

#### Uninstall

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Uninstall
```

This removes the `badapple` command, its PATH entry, the profile hook and the `badapple` PyPI package.
Python, numpy and opencv-python are left installed, because other programs may use them. To remove those too:

```powershell
python -m pip uninstall numpy opencv-python
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="usage"></a>

## Usage

```powershell
badapple            # play
badapple --help     # every option of the player
```

Press **Ctrl+C** to stop.

For the best result:

- Use **[Windows Terminal](https://aka.ms/terminal)** instead of the old console window
- Use a monospace font like **Cascadia Mono**
- Maximize the window. More columns give a sharper picture

### Options

If you run the script as a script block, you can pass switches:

```powershell
& ([scriptblock]::Create((irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1))) -Yes
```

| Switch | Environment variable | Effect |
|---|---|---|
| `-Yes` | `$env:BADAPPLE_YES = 1` | Answer "yes" to everything (unattended) |
| `-NoProfile` | `$env:BADAPPLE_NO_PROFILE = 1` | Don't touch PowerShell profile files |
| `-Uninstall` | `$env:BADAPPLE_UNINSTALL = 1` | Remove everything (see below) |
| | `$env:BADAPPLE_PYTHON_VERSION = '3.13.1'` | Python version for the python.org fallback |

The environment variables also work with the normal `irm ... | iex` line.

### What exactly does it change?

Piping a script from the internet into your shell deserves caution, so here is the full list:

1. **Python** (only if missing, only after you say yes), installed per-user
2. **`pip install badapple`**, which pulls in `numpy` and `opencv-python`
3. **User PATH**: adds the Python folder, its `Scripts` folders and `%LOCALAPPDATA%\badapple\bin`
4. **`%LOCALAPPDATA%\badapple\bin\badapple.cmd`**: a one-line launcher
5. **PowerShell profile** (`Documents\WindowsPowerShell\profile.ps1` and `Documents\PowerShell\profile.ps1`): a clearly marked `badapple` function block. Skipped with `-NoProfile`, or automatically when profiles can't load

Nothing else. No admin rights, no services, no telemetry.

Want to read it before running? Do that first:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 | more
```

Or download and run it as a file:

```powershell
irm https://raw.githubusercontent.com/akiciemir/badapple-win/main/install.ps1 -OutFile install.ps1
notepad install.ps1
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

### Troubleshooting

| Problem | Fix |
|---|---|
| `badapple` not recognized in an **already open** window | Open a new terminal. The window you installed from works right away |
| Picture looks broken or wraps around | Maximize the window, use Windows Terminal and a monospace font |
| `DLL load failed` (OpenCV) | Install the [Visual C++ Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe) |
| Errors with `SSL`/`certificate` | A firewall or antivirus is inspecting HTTPS. Try another network or ask your IT |
| Behind a proxy | `$env:HTTPS_PROXY = 'http://proxy:port'` and run the install line again |
| Download stopped halfway | Run the install line again. It continues where it can |
| Stutters / below 30 fps | Close heavy programs, use a smaller window, or use Windows Terminal instead of conhost |
| On ARM64 Windows | Use x64 Python. OpenCV may not have native ARM64 builds |

Still stuck? [Open an issue](https://github.com/akiciemir/badapple-win/issues) and paste the full output.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="roadmap"></a>

## Roadmap

- [x] One-line installer that sets up Python and PATH
- [x] Update and uninstall scripts

See the [open issues](https://github.com/akiciemir/badapple-win/issues) for a full list of proposed features (and known issues).

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="contributing"></a>

## Contributing

Contributions are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, then:

1. Fork the Project
2. Create your Feature Branch (`git checkout -b feature/AmazingFeature`)
3. Commit your Changes (`git commit -m 'feat: add AmazingFeature'`)
4. Push to the Branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Top contributors:

<a href="https://github.com/akiciemir/badapple-win/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=akiciemir/badapple-win" alt="contrib.rocks image" />
</a>

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="license"></a>

## License

Distributed under the MIT License. See [`LICENSE.md`](LICENSE.md) for more information.

The `badapple` package, the song and the video belong to their respective owners.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="contact"></a>

## Contact

Emir Akıcı - [akici.is-a.dev](https://akici.is-a.dev) - [@akiciemir](https://github.com/akiciemir)

Project Link: [https://github.com/akiciemir/badapple-win](https://github.com/akiciemir/badapple-win)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<a id="acknowledgments"></a>

## Acknowledgments

This repo is **only the installer**. The real work belongs to these people:

- **Player:** [`badapple` on PyPI](https://pypi.org/project/badapple/) from [bad-apple-lab/Bad-Apple](https://github.com/bad-apple-lab/Bad-Apple), which plays the video in the console as ASCII art
- **Song:** "Bad Apple!!" feat. nomico, by Alstroemeria Records
- **Shadow art PV:** Anira (あにら)
- **Original music:** ZUN / Team Shanghai Alice (Touhou Project)

The screenshot above is a frame from the Bad Apple!! PV, used for illustration.

* [Best-README-Template](https://github.com/othneildrew/Best-README-Template)
* [Img Shields](https://shields.io)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

[contributors-shield]: https://img.shields.io/github/contributors/akiciemir/badapple-win.svg?style=for-the-badge
[contributors-url]: https://github.com/akiciemir/badapple-win/graphs/contributors
[forks-shield]: https://img.shields.io/github/forks/akiciemir/badapple-win.svg?style=for-the-badge
[forks-url]: https://github.com/akiciemir/badapple-win/network/members
[stars-shield]: https://img.shields.io/github/stars/akiciemir/badapple-win.svg?style=for-the-badge
[stars-url]: https://github.com/akiciemir/badapple-win/stargazers
[issues-shield]: https://img.shields.io/github/issues/akiciemir/badapple-win.svg?style=for-the-badge
[issues-url]: https://github.com/akiciemir/badapple-win/issues
[license-shield]: https://img.shields.io/github/license/akiciemir/badapple-win.svg?style=for-the-badge
[license-url]: https://github.com/akiciemir/badapple-win/blob/main/LICENSE.md
[PowerShell-badge]: https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=windowsterminal&logoColor=white
[PowerShell-url]: https://learn.microsoft.com/powershell/
[Python-badge]: https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white
[Python-url]: https://www.python.org/
