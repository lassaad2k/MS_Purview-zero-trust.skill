#!/usr/bin/env python3
"""Vérifie un script PowerShell Purview. Usage : check_purview_ps.py script.ps1 [...]
Code de sortie 1 s'il y a au moins une ERREUR. Contrôle textuel, pas une preuve de bon fonctionnement."""
import re, sys

RETIRED = {
    "Get-DlpDetailReport": "Export-ActivityExplorerData", "Get-DlpDetectionsReport": "Export-ActivityExplorerData",
    "Get-DlpSiDetectionsReport": "Export-ActivityExplorerData", "Get-DlpIncidentDetailReport": "Export-ActivityExplorerData",
}
SCC = r"(?:New|Set|Remove)-(?:Dlp\w+|Label\w*|AutoSensitivityLabel\w+|RetentionCompliance\w+|ComplianceTag|AdaptiveScope)"

def strip_comments(t):
    t = re.sub(r"<#.*?#>", lambda m: "\n" * m.group().count("\n"), t, flags=re.S)
    return re.sub(r"(?m)(^|\s)#.*$", r"\1", t)

def check(path):
    raw = open(path, "rb").read()
    out = []
    text = strip_comments(raw.decode("utf-8-sig", "replace"))
    # Joindre les lignes continuées par un accent grave, sans décaler la numérotation.
    joined, pending, start = [], "", None
    for i, l in enumerate(text.splitlines(), 1):
        start = start or i
        if l.rstrip().endswith("`"):
            pending += l.rstrip()[:-1] + " "
            continue
        joined.append((start, pending + l)); pending, start = "", None
    if pending:
        joined.append((start, pending))
    if any(b > 127 for b in raw) and not raw.startswith(b"\xef\xbb\xbf"):
        out.append(("AVIS", 0, "Accents sans BOM UTF-8 : illisibles dans Windows PowerShell 5.1"))
    for n, line in joined:
        if re.search(r"\bGet-Command\b", line, re.I):
            continue
        if re.search(r"\bNew-(DlpCompliancePolicy|AutoSensitivityLabelPolicy)\s+@\w", line, re.I) and not re.search(r"\bMode\s*=\s*[^\n]*Test", text):
            out.append(("AVIS", n, "Paramètres groupés (@) : vérifier que Mode vaut une valeur Test*"))
        for old, new in RETIRED.items():
            if re.search(rf"\b{old}\b", line, re.I):
                out.append(("ERREUR", n, f"{old} est retirée : utiliser {new}"))
        if re.search(rf"\b{SCC}\b", line, re.I) and re.search(r"-WhatIf\b", line, re.I):
            out.append(("ERREUR", n, "-WhatIf ne fonctionne pas dans Security & Compliance PowerShell"))
        if re.search(r"\bNew-(DlpCompliancePolicy|AutoSensitivityLabelPolicy)\s+-", line, re.I):
            if not re.search(r"-Mode\b", line, re.I):
                out.append(("ERREUR", n, "-Mode absent : la politique serait active immédiatement"))
            elif re.search(r"-Mode\s+['\"]?Enable\b", line, re.I):
                out.append(("AVIS", n, "Création directe en mode Enable : simuler d'abord"))
        if re.search(r"RestrictiveRetention", line, re.I):
            out.append(("AVIS", n, "Verrou de conservation : irréversible"))
        if re.search(r"\bRemove-(Dlp|Label|Retention|ComplianceTag)", line, re.I):
            out.append(("AVIS", n, "Suppression : confirmer et exporter l'état avant"))
        if re.search(r"ConvertTo-SecureString\s+['\"]", line, re.I) or re.search(r"-?password\s*=?\s*['\"][^'\"]+['\"]", line, re.I):
            out.append(("ERREUR", n, "Secret possible en clair"))
    return out

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    bad = False
    for p in sys.argv[1:]:
        res = check(p)
        print(f"{p} : {'aucun problème' if not res else ''}")
        for lvl, n, msg in res:
            print(f"  {lvl} ligne {n} : {msg}")
            bad |= lvl == "ERREUR"
    sys.exit(bad)
