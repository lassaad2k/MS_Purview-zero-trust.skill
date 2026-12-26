#!/usr/bin/env python3
"""Valide le skill et crée dist/purview-zero-trust.skill."""
import pathlib, re, sys, zipfile

root = pathlib.Path(__file__).resolve().parent.parent
skill = root / "skills" / "purview-zero-trust"
text = (skill / "SKILL.md").read_text(encoding="utf-8")
errors = []
m = re.match(r'---\nname: ([a-z0-9-]+)\ndescription: "(.*)"\n---\n', text)
if not m:
    errors.append("En-tête de SKILL.md invalide")
else:
    if m[1] != skill.name:
        errors.append("Le nom diffère du dossier")
    if len(m[2]) > 1024 or re.search("[<>]", m[2]):
        errors.append("Description de plus de 1024 caractères ou avec < >")
for ref in set(re.findall(r"`((?:references|scripts)/[\w.-]+)`", text)):
    if not (skill / ref).is_file():
        errors.append(f"Fichier manquant : {ref}")
for f in skill.rglob("*.ps1"):
    if not f.read_bytes().startswith(b"\xef\xbb\xbf"):
        errors.append(f"BOM UTF-8 absent : {f.name}")
if errors:
    sys.exit("\n".join(errors))
out = root / "dist" / "purview-zero-trust.skill"
out.parent.mkdir(exist_ok=True)
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for f in sorted(skill.rglob("*")):
        if f.is_file() and "__pycache__" not in f.parts:
            z.write(f, f.relative_to(skill.parent).as_posix())
print(f"Créé : {out.relative_to(root)}")
