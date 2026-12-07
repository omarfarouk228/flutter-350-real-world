#!/usr/bin/env python3
"""Rend phosphor_flutter 2.1.0 compatible avec Flutter 3.44+ (IconData est final).

Usage : python3 -I patch_phosphor.py <dossier_source_pub_cache> <dossier_destination>

- Les classes PhosphorIconData / PhosphorFlatIconData / PhosphorDuotoneIconData
  deviennent des alias de IconData (l'API publique ne change pas).
- Chaque constante générée devient un IconData(...) avec la même police.
- Pour le style Duotone, l'icône secondaire est retrouvée via une table.
"""
import re
import shutil
import sys
from pathlib import Path

src, dst = Path(sys.argv[1]), Path(sys.argv[2])
if dst.exists():
    shutil.rmtree(dst)
shutil.copytree(src, dst, ignore=shutil.ignore_patterns("example", "meta", "test"))
lib = dst / "lib" / "src"


def icon(code: str, style: str) -> str:
    # Mêmes paramètres que l'ancien constructeur PhosphorIconData
    return (f"IconData({code}, fontFamily: 'Phosphor{style}', "
            f"fontPackage: 'phosphor_flutter', matchTextDirection: true)")


# 1. Le type de base : des alias au lieu de sous-classes de IconData
(lib / "phosphor_icon_data.dart").write_text(
    "library phosphor_flutter;\n\n"
    "import 'package:flutter/widgets.dart';\n\n"
    "// Depuis Flutter 3.44, IconData est final : on ne peut plus en hériter.\n"
    "typedef PhosphorIconData = IconData;\n"
    "typedef PhosphorFlatIconData = IconData;\n"
    "typedef PhosphorDuotoneIconData = IconData;\n"
)

# 2. Styles « plats » : PhosphorFlatIconData(0x..., 'Style')
flat = re.compile(r"PhosphorFlatIconData\((0x[0-9a-fA-F]+),\s*'(\w+)'\)")
for name in ["regular", "thin", "light", "bold", "fill"]:
    f = lib / f"phosphor_icons_{name}.dart"
    text, n = flat.subn(lambda m: icon(m.group(1), m.group(2)), f.read_text())
    assert "PhosphorFlatIconData(" not in text, f
    f.write_text(text)
    print(f"{f.name}: {n} icônes")

# 3. Duotone : icône principale + table principale -> secondaire
duo = re.compile(
    r"PhosphorDuotoneIconData\(\s*(0x[0-9a-fA-F]+),\s*"
    r"PhosphorIconData\((0x[0-9a-fA-F]+),\s*'Duotone'\),?\s*\)")
f = lib / "phosphor_icons_duotone.dart"
pairs = []


def dup(m):
    pairs.append((m.group(1), m.group(2)))
    return icon(m.group(1), "Duotone")


text = duo.sub(dup, f.read_text())
# Quelques icônes Duotone n'ont pas de calque secondaire (ex. wifiNone)
text = flat.sub(lambda m: icon(m.group(1), m.group(2)), text)
for old in ("PhosphorDuotoneIconData(", "PhosphorIconData(", "PhosphorFlatIconData("):
    assert old not in text, old
table = "\n".join(f"  {p}: {icon(s, 'Duotone')}," for p, s in pairs)
text += ("\n/// Icône secondaire (calque à 20 %) de chaque icône Duotone.\n"
         "const Map<int, IconData> phosphorDuotoneSecondary = {\n"
         f"{table}\n}};\n")
f.write_text(text)
print(f"{f.name}: {len(pairs)} icônes")

# 4. Le widget : test du style Duotone via la police + la table
f = lib / "phosphor_icon.dart"
text = f.read_text()
old_if = ("    if (icon is PhosphorDuotoneIconData) {\n"
          "      final duotoneIcon = icon as PhosphorDuotoneIconData;\n")
new_if = ("    final secondary = icon?.fontFamily == 'PhosphorDuotone'\n"
          "        ? phosphorDuotoneSecondary[icon!.codePoint]\n"
          "        : null;\n"
          "    if (secondary != null) {\n")
assert old_if in text
text = text.replace(old_if, new_if).replace("duotoneIcon.secondary", "secondary")
text = text.replace(
    "import 'package:phosphor_flutter/phosphor_flutter.dart';",
    "import 'package:phosphor_flutter/src/phosphor_icons_duotone.dart';")
f.write_text(text)

# 5. Les typedef sur des types non fonctionnels demandent Dart 2.13+
f = dst / "pubspec.yaml"
f.write_text(f.read_text().replace('sdk: ">=2.12.0 <4.0.0"', 'sdk: ">=2.13.0 <4.0.0"')
             .replace("version: 2.1.0", "version: 2.1.0+flutter344"))
print("OK")
