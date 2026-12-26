# OrcaSlicer profiles

We use [OrcaSlicer](https://github.com/OrcaSlicer/OrcaSlicer) as our slicer of choice at B4CKSP4CE. This repository contains printer, filament and process presets for our 3D printers.

[Download OrcaSlicer](https://github.com/OrcaSlicer/OrcaSlicer/releases/latest) · [Documentation](https://github.com/OrcaSlicer/OrcaSlicer/wiki) · [3D Printing Wiki](https://wiki.bksp.in/s/public/doc/3d-printing-PRgGzD2LbG)

## Printers

| Printer | Model | Nozzles | Configuration |
| --- | --- | --- | --- |
| [Mamont](https://wiki.bksp.in/s/public/doc/mamont-WFchH823Zv) | Voron 2.4 250 | 0.2, 0.4 mm | [Kalico](https://github.com/b4ck5p4c3/mamont-klipper-conf) |
| [Riko](https://wiki.bksp.in/s/public/doc/riko-EzcgcyUK1z) | Flashforge Adventurer 5M Pro | 0.4, 0.6 mm | [Flashforge](https://www.flashforge.com/blogs/download-document/adventurer-5m-pro) |

## Profiles

[Machines](machine) inherit OrcaSlicer's built-in printer settings. [Filament](filament) and [process](process) presets override the stock settings where needed.

| Printer | Nozzle | Default process | Filament |
| --- | --- | --- | --- |
| [Mamont](machine/Mamont%200.2%20mm.json) | 0.2 mm stainless steel | [0.08 mm Fine](process/0.08%20mm%20Fine%20%40Mamont%200.2%20mm.json) | Generic PLA |
| [Mamont](machine/Mamont%200.4%20mm.json) | 0.4 mm stainless steel | 0.20 mm Standard | [PLA, PETG, ABS, ASA, TPU](filament) |
| [Riko](machine/Riko%200.4%20mm.json) | 0.4 mm stainless steel | 0.20 mm Standard | Flashforge Generic |
| [Riko](machine/Riko%200.6%20mm.json) | 0.6 mm hardened steel | 0.30 mm Standard | Flashforge Generic |

<a id="install"></a>
## Installation

Tested with OrcaSlicer 2.5.4 on macOS.

1. Install [OrcaSlicer](https://github.com/OrcaSlicer/OrcaSlicer/releases/latest) and [Git](https://git-scm.com/downloads).
2. Open OrcaSlicer, finish the setup wizard and quit the application.
3. Run the commands below. With Python 3 available, the installer enables the models and nozzle sizes listed above and their Generic filaments. Existing selections are preserved.

**Manual setup** — If Python 3 is unavailable or the installer cannot locate a stock bundle, open **Printer → Select/Remove printers** and enable the models and nozzle sizes in [Printers](#printers). Under **Filament → Add/Remove filaments**, enable Generic PLA, PETG, ABS, ASA and TPU for the selected printers. Apply the changes and quit OrcaSlicer before running the installer.

**macOS · Linux · Windows (Git Bash)**

```sh
git clone https://github.com/b4ck5p4c3/orca-profiles.git ~/orca-profiles &&
bash ~/orca-profiles/install.sh
```

**Windows (PowerShell)**

```powershell
git clone https://github.com/b4ck5p4c3/orca-profiles.git "$HOME\orca-profiles"
if ($?) { & "$env:ProgramFiles\Git\bin\bash.exe" -c 'bash ~/orca-profiles/install.sh' }
```

Open OrcaSlicer and select the installed nozzle under **Printer → User presets**. Both printers use **Textured PEI Plate**.

## Updating

Quit OrcaSlicer before updating.

**macOS · Linux · Windows (Git Bash)**

```sh
bash ~/orca-profiles/install.sh --update
```

**Windows (PowerShell)**

```powershell
& "$env:ProgramFiles\Git\bin\bash.exe" -c 'bash ~/orca-profiles/install.sh --update'
```

Updates use `git pull --ff-only` and stop on locally modified presets. Save custom presets under a different name. Re-slice existing projects after updating.

### Profile location

The installer targets the [active OrcaSlicer account](https://github.com/OrcaSlicer/OrcaSlicer/wiki/user_profiles). For a custom data directory, use `install.sh [--update] <directory>` with the folder containing `OrcaSlicer.conf`.

## Connection

Select the preset for the installed nozzle. In the printer connection dialog, verify the host and click **Test**.

| Printer | Host type | Address |
| --- | --- | --- |
| Mamont | OctoPrint | `mamont.int.bksp.in` |
| Riko (Ethernet) | Flashforge | `riko.int.bksp.in` |
| Riko (Wi-Fi fallback) | Flashforge | `riko-wifi.int.bksp.in` |

The Riko presets currently use Wi-Fi. Select the Ethernet hostname once the cable is connected and the address resolves.

## Layer heights

Stock processes from [Voron](https://github.com/OrcaSlicer/OrcaSlicer/tree/v2.5.4/resources/profiles/Voron/process) and [Flashforge](https://github.com/OrcaSlicer/OrcaSlicer/tree/v2.5.4/resources/profiles/Flashforge/process), in millimetres.

| Preset | Extra Fine | Fine | Optimal | Standard | Draft | Extra Draft |
| --- | --- | --- | --- | --- | --- | --- |
| Mamont 0.2 mm | — | 0.06 | 0.08 | 0.10 | 0.12 | 0.14 |
| Mamont 0.4 mm | 0.08 | 0.12 | 0.15 | 0.20 | 0.24 | 0.28 |
| Riko 0.4 mm | — | 0.12 | — | 0.20 | 0.24 | — |
| Riko 0.6 mm | — | 0.18 | — | 0.30 | 0.42 | — |

Mamont 0.2 mm also includes **0.08 mm Fine @Mamont**. It uses a 0.12 mm first layer and four walls. The stock **0.08 mm Optimal** starts at 0.10 mm.
