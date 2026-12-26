"""Enable stock dependencies without removing existing OrcaSlicer selections."""
import json
import os
from pathlib import Path
import shutil
import sys
import tempfile

config = Path(sys.argv[1])
conf = config / "OrcaSlicer.conf"
settings = json.loads(conf.read_text(encoding="utf-8-sig"))
models = settings.setdefault("models", [])
filaments = settings.setdefault("filaments", [])
if not isinstance(models, list) or not isinstance(filaments, list):
    sys.exit("Unsupported OrcaSlicer configuration. No presets installed.")

resources = []
if sys.platform == "darwin":
    resources = [root / "OrcaSlicer.app/Contents/Resources/profiles"
                 for root in (Path("/Applications"), Path.home() / "Applications")]
elif os.name == "nt":
    resources = [Path(os.environ["ProgramFiles"]) / "OrcaSlicer/resources/profiles"]
else:
    resources = [Path("/usr/share/orca-slicer/profiles"), Path("/opt/OrcaSlicer/resources/profiles")]

system = config / "system"
bundles = {}
for vendor in ("Voron", "Flashforge", "OrcaFilamentLibrary"):
    if any((system / (vendor + ext)).is_file() for ext in (".opc", ".json")):
        continue
    source = next((p / (vendor + ".opc") for p in resources if (p / (vendor + ".opc")).is_file()), None)
    if not source:
        sys.exit(f"Missing {vendor}. Enable the printers and filaments in OrcaSlicer as described in the README, then quit and retry.")
    bundles[source] = system / source.name

changed = False
for vendor, model, diameters in [
    ("Voron", "Voron 2.4 250", ["0.2", "0.4"]),
    ("Flashforge", "Flashforge Adventurer 5M Pro", ["0.4", "0.6"]),
]:
    entry = next((m for m in models if m.get("model") == model and m.get("vendor") == vendor), None)
    if entry is None:
        entry = dict(vendor=vendor, model=model, nozzle_diameter="")
        models.append(entry)
    sizes = list(filter(None, entry["nozzle_diameter"].split(";")))
    for diameter in diameters:
        if diameter not in sizes:
            sizes.append(diameter)
            changed = True
    entry["nozzle_diameter"] = ";".join(sizes)

for group in ("System", "Flashforge"):
    for kind in ("PLA", "PETG", "ABS", "ASA", "TPU"):
        name = f"Generic {kind} @{group}"
        if name not in filaments:
            filaments.append(name)
            changed = True

system.mkdir(exist_ok=True)
for source, target in bundles.items():
    with tempfile.TemporaryDirectory(dir=system) as tmp:
        staged = Path(tmp) / source.name
        shutil.copyfile(source, staged)
        staged.replace(target)
if changed:
    with tempfile.TemporaryDirectory(dir=config) as tmp:
        staged = Path(tmp) / conf.name
        staged.write_text(json.dumps(settings, ensure_ascii=False, indent="\t") + "\n", encoding="utf-8")
        shutil.copymode(conf, staged)
        staged.replace(conf)
