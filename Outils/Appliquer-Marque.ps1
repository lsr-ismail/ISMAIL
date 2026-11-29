<#
  Appliquer-Marque.ps1 — marque BETONIA dans les fichiers *.Designer.vb :
    1. icone du logo dans la barre de titre de la fenetre   (Icon = My.Resources.LogoBetonia)
    2. titre de la fenetre « BETONIA — Nom de l'ecran »      (l'ecran principal : « BETONIA »)
    3. titre repete dans la page (etiquette en haut qui reprend le nom de la fenetre) : masque (Visible = False)
  Ne modifie ni nom de controle, ni logique, ni position. Idempotent.
  Usage : Appliquer-Marque.ps1 -Fichier "Clients.Designer.vb" [-Simulation]
#>
param([Parameter(Mandatory = $true)][string]$Fichier, [switch]$Simulation)
$ErrorActionPreference = "Stop"
$chemin = (Resolve-Path $Fichier).Path
$nomEcran = [IO.Path]::GetFileName($chemin) -replace '\.Designer\.vb$',''
$octets = [IO.File]::ReadAllBytes($chemin)
$bom = ($octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF)
$texte = [IO.File]::ReadAllText($chemin)
$sep = if ($texte.Contains("`r`n")) { "`r`n" } else { "`n" }
$lignes = [System.Collections.Generic.List[string]]::new()
foreach ($l in ($texte -split "`r?`n")) { $lignes.Add($l) }
if ($texte -notmatch 'InitializeComponent') { return }

function Normaliser([string]$s) {
    $d = $s.Normalize([Text.NormalizationForm]::FormD)
    $sb = New-Object Text.StringBuilder
    foreach ($c in $d.ToCharArray()) { if ([Globalization.CharUnicodeInfo]::GetUnicodeCategory($c) -ne 'NonSpacingMark' -and [char]::IsLetterOrDigit($c)) { [void]$sb.Append($c) } }
    return $sb.ToString().ToLower()
}
function Valeur-Texte([string]$v) { return ($v -replace '" & vbCrLf & "',' ' -replace '^"|"$','' -replace '"','').Trim() }

# ───── modele minimal : etiquettes, fenetre ─────
$rxNew = [regex]'^\s{8}(?:Me\.)?(\w+) = New (?:System\.Windows\.Forms\.)?(\w+)\('
$rxProp = [regex]'^\s{8}(?:Me\.)?(\w+)\.(Location|Size|Text|Font|Visible|Dock)\s*=\s*(.*)$'
$rxAdd = [regex]'^\s{8}(?:Me\.)?(?:(\w+)\.)?Controls\.Add\((?:Me\.)?(\w+)\)'
$lab = @{}
$idxFormText = -1; $idxIcon = -1
for ($i = 0; $i -lt $lignes.Count; $i++) {
    $l = $lignes[$i]
    if ($l -match '^\s{8}(?:Me\.)?Text = (.*)$') { $idxFormText = $i; continue }
    if ($l -match '^\s{8}(?:Me\.)?Icon = ') { $idxIcon = $i; continue }
    $m = $rxNew.Match($l); if ($m.Success) { if ($m.Groups[2].Value -eq 'Label') { $lab[$m.Groups[1].Value] = @{ Y = $null; Texte = ''; Taille = 9.0; LX = -1; LV = -1; Parent = '' } }; continue }
    $m = $rxProp.Match($l)
    if ($m.Success -and $lab.ContainsKey($m.Groups[1].Value)) {
        $c = $lab[$m.Groups[1].Value]; $v = $m.Groups[3].Value
        switch ($m.Groups[2].Value) {
            'Location' { if ($v -match '\((-?\d+),\s*(-?\d+)\)') { $c.Y = [int]$Matches[2]; $c.LX = $i } }
            'Text' { $c.Texte = Valeur-Texte $v }
            'Font' { if ($v -match 'Font\("[^"]+",\s*([0-9\.]+)') { $c.Taille = [double]::Parse($Matches[1], [Globalization.CultureInfo]::InvariantCulture) } }
            'Visible' { $c.LV = $i }
        }
        continue
    }
    $m = $rxAdd.Match($l); if ($m.Success -and $lab.ContainsKey($m.Groups[2].Value)) { $lab[$m.Groups[2].Value].Parent = $m.Groups[1].Value }
}
if ($idxFormText -lt 0) { Write-Host "[$nomEcran] pas de Text de fenetre : ignore"; return }

# ───── 1) titre de la fenetre ─────
$brut = Valeur-Texte ($lignes[$idxFormText] -replace '^\s{8}(?:Me\.)?Text = ','')
$base = $brut
if ($nomEcran -eq 'panelmain') { $nouveauTitre = 'BETONIA' }
elseif ($brut -match '^BETONIA') { $nouveauTitre = $brut }
else {
    $base = ($base -replace '_',' ').Trim()
    if ($base -eq '') { $base = $nomEcran }
    $nouveauTitre = "BETONIA — $base"
}
$journal = New-Object System.Collections.Generic.List[string]
$ligneTitre = "        Text = `"$nouveauTitre`""
if ($lignes[$idxFormText].Trim() -ne $ligneTitre.Trim() -and $lignes[$idxFormText] -notmatch 'Me\.') { $lignes[$idxFormText] = $ligneTitre; $journal.Add("titre : $nouveauTitre") }
elseif ($lignes[$idxFormText] -match 'Me\.') { $lignes[$idxFormText] = "        Me.Text = `"$nouveauTitre`""; $journal.Add("titre : $nouveauTitre") }

# ───── 2) titre repete dans la page : masque ─────
$ref = Normaliser $(if ($nomEcran -eq 'panelmain') { 'BETONIA' } else { $base })
$aMasquer = @()
foreach ($n in $lab.Keys) {
    $c = $lab[$n]
    if ($c.Parent -ne '' -or $null -eq $c.Y -or $c.Y -gt 70 -or $c.Texte -eq '') { continue }
    $t = Normaliser $c.Texte
    if ($t.Length -ge 4 -and $ref.Length -ge 4 -and ($t -eq $ref -or ($c.Taille -ge 11 -and ($ref.StartsWith($t) -or $t.StartsWith($ref))))) { $aMasquer += $n }
}
foreach ($n in $aMasquer) {
    $c = $lab[$n]
    if ($c.LV -ge 0) { if ($lignes[$c.LV] -match 'Visible = False') { continue }; $lignes[$c.LV] = "        $n.Visible = False" }
    $c.Insert = $true
    $journal.Add("titre de page masque : $n (« $($c.Texte) »)")
}

if ($Simulation) { $journal | ForEach-Object { Write-Host "  $_" }; Write-Host "[$nomEcran] simulation"; return }
# insertions (de la fin vers le debut)
$ins = @()
foreach ($n in $aMasquer) { $c = $lab[$n]; if ($c.LV -lt 0 -and $c.LX -ge 0) { $ins += [pscustomobject]@{ I = $c.LX; L = "        $n.Visible = False" } } }
if ($idxIcon -ge 0) { $lignes[$idxIcon] = "        Icon = My.Resources.LogoBetonia" } else { $ins += [pscustomobject]@{ I = $idxFormText + 1; L = "        Icon = My.Resources.LogoBetonia" } ; $journal.Add("icone du logo ajoutee") }
foreach ($x in ($ins | Sort-Object I -Descending)) { $lignes.Insert($x.I, $x.L) }
[IO.File]::WriteAllText($chemin, ($lignes -join $sep), (New-Object System.Text.UTF8Encoding($bom)))
$journal | ForEach-Object { Write-Host "  $_" }
Write-Host "[$nomEcran] marque appliquee"
