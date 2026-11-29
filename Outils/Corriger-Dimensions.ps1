<#
  Corriger-Dimensions.ps1 — applique la charte de dimensions (docs/AUDIT_DIMENSIONS.md § 4) aux fichiers *.Designer.vb.

  Ne modifie QUE : Location, Size, Anchor, WindowState (fenetre principale). Jamais un nom, un texte, un code metier.
  Regles :
    - boutons d'action : 120 x 32 (140 / 160 si le texte l'exige), centre vertical conserve, espacement 8 px par rangee
    - boutons d'icone (+, -, fleches, ...) : 32 x 32 centre sur l'ancien emplacement
    - libelles centres verticalement sur le champ de leur ligne
    - grands composants ancres aux bords de la fenetre, boutons de droite ancres a droite, fenetres principales ouvertes agrandies
  Securite : tout changement qui provoquerait un chevauchement avec un voisin est ANNULE (et signale).
  Usage :  Corriger-Dimensions.ps1 -Fichier "Clients.Designer.vb" [-Simulation]
#>
param(
    [Parameter(Mandatory = $true)][string]$Fichier,
    [switch]$Simulation,
    [switch]$SansFenetre          # n'ajoute pas WindowState = Maximized
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Windows.Forms, System.Drawing

$H_BOUTON = 32; $L_STD = 120; $ESPACE = 8; $ICONE = 32
$policeMesure = New-Object System.Drawing.Font("Segoe UI", 10.2)
$exclusions = 'Synoptique','panelmain','Form_Test_Synoptique','Assistance - PLC','Dosage manuel','Frm_ParamEquipement'
$modales = 'FrmRecherche','FrmLicence','Form_ConfirmationBL','LoginForm','Form_ChoixImpressionBL','Frm_Config_Case','Frm_Config_Automate','Frm_StockElement'

$chemin = (Resolve-Path $Fichier).Path
$nomEcran = [IO.Path]::GetFileName($chemin) -replace '\.Designer\.vb$',''
if ($exclusions -contains $nomEcran) { Write-Host "[$nomEcran] exclu (ecran de conduite / boite modale)"; return }

$octets = [IO.File]::ReadAllBytes($chemin)
$bom = ($octets.Length -ge 3 -and $octets[0] -eq 0xEF -and $octets[1] -eq 0xBB -and $octets[2] -eq 0xBF)
$texte = [IO.File]::ReadAllText($chemin)
$sep = if ($texte.Contains("`r`n")) { "`r`n" } else { "`n" }
$lignes = [System.Collections.Generic.List[string]]::new()
foreach ($l in ($texte -split "`r?`n")) { $lignes.Add($l) }

# ───── lecture du modele ─────
$ctl = @{}                       # nom -> @{ Type; X; Y; W; H; Parent; Anchor; Texte; LX; LS; LA; Dock }
$rxNew  = [regex]'^\s{8}(?:Me\.)?(\w+) = New (?:System\.Windows\.Forms\.)?(\w+)\('
$rxProp = [regex]'^\s{8}(?:Me\.)?(\w+)\.(Location|Size|Anchor|Text|Dock|Font|AutoSize)\s*=\s*(.*)$'
$rxAdd  = [regex]'^\s{8}(?:Me\.)?(?:(\w+)\.)?Controls\.Add\((?:Me\.)?(\w+)\)'
$rxPt   = [regex]'New (?:System\.Drawing\.)?(?:Point|Size)\((-?\d+),\s*(-?\d+)\)'
$formW = 0; $formH = 0; $idxClient = -1; $idxFormText = -1
for ($i = 0; $i -lt $lignes.Count; $i++) {
    $l = $lignes[$i]
    if ($l -match '^\s{8}(?:Me\.)?ClientSize = New (?:System\.Drawing\.)?Size\((\d+),\s*(\d+)\)') { $formW = [int]$Matches[1]; $formH = [int]$Matches[2]; $idxClient = $i; continue }
    if ($l -match '^\s{8}(?:Me\.)?Text = ') { $idxFormText = $i; continue }
    $m = $rxNew.Match($l)
    if ($m.Success) { $ctl[$m.Groups[1].Value] = @{ Type = $m.Groups[2].Value; Police = $null; LAU = -1; AutoSize = ''; Parent = ''; X = $null; Y = $null; W = $null; H = $null; Anchor = $null; Texte = ''; LX = -1; LS = -1; LA = -1; Dock = '' }; continue }
    $m = $rxProp.Match($l)
    if ($m.Success -and $ctl.ContainsKey($m.Groups[1].Value)) {
        $c = $ctl[$m.Groups[1].Value]; $v = $m.Groups[3].Value
        switch ($m.Groups[2].Value) {
            'Location' { $p = $rxPt.Match($v); if ($p.Success) { $c.X = [int]$p.Groups[1].Value; $c.Y = [int]$p.Groups[2].Value; $c.LX = $i } }
            'Size'     { $p = $rxPt.Match($v); if ($p.Success) { $c.W = [int]$p.Groups[1].Value; $c.H = [int]$p.Groups[2].Value; $c.LS = $i } }
            'Anchor'   { $c.Anchor = $v; $c.LA = $i }
            'Text'     { $c.Texte = ($v -replace '^"|"$','' -replace '" & vbCrLf & "',' ' -replace '"',''); }
            'Dock'     { $c.Dock = $v }
            'AutoSize' { $c.AutoSize = $v.Trim(); $c.LAU = $i }
            'Font'     { $pf = [regex]::Match($v, 'Font\("([^"]+)",\s*([0-9\.]+)F?(?:,\s*(?:System\.Drawing\.)?FontStyle\.(\w+))?'); if ($pf.Success) { $c.Police = @{ Nom = $pf.Groups[1].Value; Taille = [double]::Parse($pf.Groups[2].Value, [Globalization.CultureInfo]::InvariantCulture); Style = $pf.Groups[3].Value } } }
        }
        continue
    }
    $m = $rxAdd.Match($l)
    if ($m.Success -and $ctl.ContainsKey($m.Groups[2].Value)) { $ctl[$m.Groups[2].Value].Parent = $m.Groups[1].Value; continue }
    if ($l -match '^\s{8}(?:Me\.)?ClientSize = New (?:System\.Drawing\.)?Size\((\d+),\s*(\d+)\)') { $formW = [int]$Matches[1]; $formH = [int]$Matches[2]; $idxClient = $i }
    if ($l -match '^\s{8}(?:Me\.)?Text = ') { $idxFormText = $i }
}
if ($formW -eq 0) { Write-Host "[$nomEcran] ClientSize introuvable : ignore"; return }

function Taille-Parent([string]$nom) {
    if ($nom -eq '') { return @($formW, $formH) }
    $p = $ctl[$nom]; if (-not $p -or $null -eq $p.W) { return @($formW, $formH) }
    if ($p.Type -eq 'TabControl') { return @(($p.W - 8), ($p.H - 34)) }
    return @($p.W, $p.H)
}
$journal = New-Object System.Collections.Generic.List[string]
$nouv = @{}                       # nom -> @{X;Y;W;H;Anchor}
function Rect($n) { $o = $ctl[$n]; if ($nouv.ContainsKey($n)) { $q = $nouv[$n]; return @($q.X, $q.Y, $q.W, $q.H) }; return @($o.X, $o.Y, $o.W, $o.H) }
function Chevauche($a, $b) { return ($a[0] -lt $b[0] + $b[2] - 2) -and ($b[0] -lt $a[0] + $a[2] - 2) -and ($a[1] -lt $b[1] + $b[3] - 2) -and ($b[1] -lt $a[1] + $a[3] - 2) }
function Voisins([string]$parent, [string[]]$exclus) {
    $ctl.Keys | Where-Object { $ctl[$_].Parent -eq $parent -and $exclus -notcontains $_ -and $null -ne $ctl[$_].X -and $null -ne $ctl[$_].W -and $ctl[$_].Type -notin 'PictureBox' -and $ctl[$_].Dock -eq '' }
}
function Hauteur-Std($c) {
    if (-not $c.Police) { return $H_BOUTON }
    $st = if ($c.Police.Style -match 'Bold') { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }
    try { $f = New-Object System.Drawing.Font($c.Police.Nom, [single]$c.Police.Taille, $st); $h = [int][math]::Ceiling($f.GetHeight()) + 14 } catch { return $H_BOUTON }
    return [math]::Min(44, [math]::Max($H_BOUTON, $h))
}
function Largeur-Std($c) {
    $t = ($c.Texte -replace '\s+',' ').Trim()
    $f = $policeMesure
    if ($c.Police) { $st = if ($c.Police.Style -match 'Bold') { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }; try { $f = New-Object System.Drawing.Font($c.Police.Nom, [single]$c.Police.Taille, $st) } catch { $f = $policeMesure } }
    $w = [System.Windows.Forms.TextRenderer]::MeasureText($t, $f).Width + 28
    if ($w -le $L_STD) { return $L_STD } elseif ($w -le 140) { return 140 } elseif ($w -le 160) { return 160 } else { return [math]::Min(240, [int]([math]::Ceiling($w / 20) * 20)) }
}
function Est-Icone($c) {
    $t = $c.Texte.Trim()
    return ($t -match '^[\s+\-–−◄►◀▶<>…\.\^]{1,3}$') -or ($null -ne $c.W -and $c.W -le 48 -and $t.Length -le 2)
}

function Grand($c) {
    if ($c.Type -in 'DataGridView','ListView','TreeView','ListBox','TabControl','RichTextBox') { return $true }
    if ($c.Type -in 'GroupBox','Panel') { return ($c.W -ge 250 -and $c.H -ge 120) }
    return $false
}

# ───── 1) boutons : rangees d'actions et boutons d'icone ─────
$dynamiques = 'btnModeDemarrage','btnModeAuto','btnVidangeBeton'
$boutons = $ctl.Keys | Where-Object { $dynamiques -notcontains $_ -and $ctl[$_].Type -eq 'Button' -and $null -ne $ctl[$_].X -and $null -ne $ctl[$_].W } | Sort-Object
$icones = $boutons | Where-Object { Est-Icone $ctl[$_] }
$std = $boutons | Where-Object { -not (Est-Icone $ctl[$_]) -and $ctl[$_].W -ge 60 }
$groupes = $std | Group-Object { $ctl[$_].Parent }
foreach ($g in $groupes) {
    $reste = @($g.Group | Sort-Object { $ctl[$_].Y + $ctl[$_].H / 2 })
    $deja = @{}
    foreach ($b in $reste) {
        if ($deja[$b]) { continue }
        $cy = $ctl[$b].Y + $ctl[$b].H / 2
        $rangee = @($reste | Where-Object { -not $deja[$_] -and [math]::Abs(($ctl[$_].Y + $ctl[$_].H / 2) - $cy) -le 20 } | Sort-Object { $ctl[$_].X })
        $rangee | ForEach-Object { $deja[$_] = $true }
        $parent = $g.Name
        $pt = Taille-Parent $parent
        $xDebut = ($rangee | ForEach-Object { $ctl[$_].X } | Measure-Object -Minimum).Minimum
        $xFin   = ($rangee | ForEach-Object { $ctl[$_].X + $ctl[$_].W } | Measure-Object -Maximum).Maximum
        $cyMoy  = [int](($rangee | ForEach-Object { $ctl[$_].Y + $ctl[$_].H / 2 } | Measure-Object -Average).Average)
        $largeurs = $rangee | ForEach-Object { Largeur-Std $ctl[$_] }
        $total = ($largeurs | Measure-Object -Sum).Sum + $ESPACE * ($rangee.Count - 1)
        $aDroite = ($xFin -ge $pt[0] - 48) -and ($xDebut -gt $pt[0] / 2)
        $x = if ($aDroite) { $xFin - $total } else { $xDebut }
        if ($rangee.Count -eq 1 -and $ctl[$rangee[0]].W -gt 160) { $x = [int]($ctl[$rangee[0]].X + $ctl[$rangee[0]].W / 2 - $largeurs[0] / 2) }
        $essai = @{}; $k = 0
        foreach ($n in $rangee) { $hb = Hauteur-Std $ctl[$n]; $essai[$n] = @{ X = $x; Y = ($cyMoy - [int]($hb / 2)); W = $largeurs[$k]; H = $hb }; $x += $largeurs[$k] + $ESPACE; $k++ }
        # sortie du conteneur ?
        $hors = $false; foreach ($n in $rangee) { $e = $essai[$n]; if ($e.X -lt 0 -or ($e.X + $e.W) -gt $pt[0] -or $e.Y -lt 0) { $hors = $true } }
        # collision avec les voisins (hors boutons de la rangee)
        $coll = $null
        if (-not $hors) { foreach ($v in (Voisins $parent $rangee)) { $rv = Rect $v; foreach ($n in $rangee) { $e = $essai[$n]; if (Chevauche @($e.X,$e.Y,$e.W,$e.H) $rv) { $coll = "$n x $v" } } } }
        if ($hors -or $coll) { $journal.Add("NON APPLIQUE rangee [$($rangee -join ', ')] : $(if ($hors) { 'sortirait du conteneur' } else { "collision $coll" })"); continue }
        foreach ($n in $rangee) {
            $e = $essai[$n]; $o = $ctl[$n]
            if ($e.X -ne $o.X -or $e.Y -ne $o.Y -or $e.W -ne $o.W -or $e.H -ne $o.H) {
                $nouv[$n] = @{ X = $e.X; Y = $e.Y; W = $e.W; H = $e.H; Anchor = $(if ($aDroite) { 'DROITE' } else { $null }) }
                $journal.Add(("bouton {0} : {1}x{2} @({3},{4}) -> {5}x{6} @({7},{8})" -f $n, $o.W, $o.H, $o.X, $o.Y, $e.W, $e.H, $e.X, $e.Y))
            }
        }
    }
}
foreach ($n in $icones) {
    $o = $ctl[$n]; $cx = $o.X + $o.W / 2; $cy = $o.Y + $o.H / 2
    $e = @{ X = [int]($cx - $ICONE / 2); Y = [int]($cy - $ICONE / 2); W = $ICONE; H = $ICONE }
    if ($e.X -eq $o.X -and $e.Y -eq $o.Y -and $e.W -eq $o.W -and $e.H -eq $o.H) { continue }
    $coll = $null; foreach ($v in (Voisins $o.Parent @($n))) { if (Chevauche @($e.X,$e.Y,$e.W,$e.H) (Rect $v)) { $coll = $v } }
    $pt = Taille-Parent $o.Parent
    if ($coll -or $e.X -lt 0 -or $e.Y -lt 0 -or ($e.X + $e.W) -gt $pt[0]) { $journal.Add("NON APPLIQUE icone $n : $(if ($coll) { "collision $coll" } else { 'hors conteneur' })"); continue }
    $nouv[$n] = @{ X = $e.X; Y = $e.Y; W = $e.W; H = $e.H; Anchor = $null }
    $journal.Add(("icone  {0} : {1}x{2} -> 32x32" -f $n, $o.W, $o.H))
}

# ───── 1 bis) Valider / Annuler / Fermer isoles : en bas a droite de la fenetre ─────
$rxValid = '^(valider|enregistrer|confirmer|ok|activer)'; $rxAnnul = '^(annuler|abandonner)'; $rxFerm = '^(fermer|quitter)'
$vb = @($std | Where-Object { $ctl[$_].Parent -eq '' -and $ctl[$_].Texte.Trim() -match "$rxValid|$rxAnnul|$rxFerm" })
# seulement s'ils ne font pas partie d'une barre d'actions (rangee de 3 boutons ou plus)
$vb = @($vb | Where-Object { $n = $_; $cy = $ctl[$n].Y + $ctl[$n].H / 2; @($std | Where-Object { $ctl[$_].Parent -eq '' -and [math]::Abs(($ctl[$_].Y + $ctl[$_].H / 2) - $cy) -le 20 }).Count -lt 3 })
if ($vb.Count -ge 1 -and ($formW * $formH) -ge (600 * 400)) {
    $rang = { param($n) $tx = $ctl[$n].Texte.Trim().ToLower(); if ($tx -match $rxFerm) { 0 } elseif ($tx -match $rxAnnul) { 1 } else { 2 } }
    $ordre = @($vb | Sort-Object { & $rang $_ })
    $x = $formW - 16; $essai = @{}
    for ($k = $ordre.Count - 1; $k -ge 0; $k--) {
        $n = $ordre[$k]; $w = Largeur-Std $ctl[$n]; $h = Hauteur-Std $ctl[$n]
        $x -= $w; $essai[$n] = @{ X = $x; Y = ($formH - 16 - $h); W = $w; H = $h; Anchor = 'AnchorStyles.Bottom Or AnchorStyles.Right' }; $x -= $ESPACE
    }
    $coll = $null
    foreach ($n in $ordre) { $e = $essai[$n]; foreach ($v in (Voisins '' $ordre)) { if (Chevauche @($e.X,$e.Y,$e.W,$e.H) (Rect $v)) { $coll = "$n x $v" } } }
    if ($coll -or ($essai.Values | Where-Object { $_.X -lt 0 })) { $journal.Add("NON APPLIQUE validation [$($ordre -join ', ')] : $(if ($coll) { "collision $coll" } else { 'hors conteneur' })") }
    else { foreach ($n in $ordre) { $nouv[$n] = $essai[$n]; $journal.Add("validation $n -> bas droite ($($essai[$n].X),$($essai[$n].Y))") } }
}

# ───── 1 ter) groupes / panneaux trop petits pour leur contenu : agrandis ─────
foreach ($n in ($ctl.Keys | Where-Object { $ctl[$_].Type -in 'GroupBox','Panel' -and $null -ne $ctl[$_].W })) {
    $enf = @($ctl.Keys | Where-Object { $ctl[$_].Parent -eq $n -and $null -ne $ctl[$_].X -and $null -ne $ctl[$_].W -and $ctl[$_].Dock -eq '' })
    if ($enf.Count -eq 0) { continue }
    $maxB = ($enf | ForEach-Object { $r = Rect $_; $r[1] + $r[3] } | Measure-Object -Maximum).Maximum
    $maxR = ($enf | ForEach-Object { $r = Rect $_; $r[0] + $r[2] } | Measure-Object -Maximum).Maximum
    $o = Rect $n; $hNeed = [math]::Max($o[3], $maxB + 10); $wNeed = [math]::Max($o[2], $maxR + 10)
    if ($hNeed -eq $o[3] -and $wNeed -eq $o[2]) { continue }
    $pt = Taille-Parent $ctl[$n].Parent
    if (($o[1] + $hNeed) -gt $pt[1] -or ($o[0] + $wNeed) -gt $pt[0]) { $journal.Add("NON APPLIQUE groupe $n : agrandissement hors conteneur"); continue }
    $essai = @($o[0], $o[1], $wNeed, $hNeed); $coll = $null
    foreach ($v in (Voisins $ctl[$n].Parent @($n))) { if (Chevauche $essai (Rect $v)) { $coll = $v } }
    if ($coll) { $journal.Add("NON APPLIQUE groupe $n : collision $coll"); continue }
    $nouv[$n] = @{ X = $o[0]; Y = $o[1]; W = $wNeed; H = $hNeed; Anchor = $null }
    $journal.Add("groupe $n : $($o[2])x$($o[3]) -> ${wNeed}x$hNeed (contenu depassait)")
}

# ───── 2) libelles centres sur leur champ ─────
$paires = New-Object System.Collections.Generic.List[object]
$champs = $ctl.Keys | Where-Object { $ctl[$_].Type -in 'TextBox','ComboBox','DateTimePicker','NumericUpDown','MaskedTextBox' -and $null -ne $ctl[$_].X -and $null -ne $ctl[$_].H }
foreach ($n in ($ctl.Keys | Where-Object { $ctl[$_].Type -eq 'Label' -and $null -ne $ctl[$_].H -and $null -ne $ctl[$_].X -and $ctl[$_].Texte.Trim() -ne '' })) {
    $l = $ctl[$n]
    $cible = $champs | Where-Object { $ctl[$_].Parent -eq $l.Parent -and $ctl[$_].X -ge ($l.X + $l.W - 8) -and ($ctl[$_].X - ($l.X + $l.W)) -lt 160 -and [math]::Abs(($ctl[$_].Y + $ctl[$_].H / 2) - ($l.Y + $l.H / 2)) -le 18 } | Sort-Object { $ctl[$_].X } | Select-Object -First 1
    if (-not $cible) { continue }
    $f = $ctl[$cible]; $yNouv = [int]($f.Y + ($f.H - $l.H) / 2)
    $paires.Add(@{ Label = $n; Parent = $l.Parent; ColX = $f.X })
    if ($yNouv -eq $l.Y) { continue }
    $nouv[$n] = @{ X = $l.X; Y = $yNouv; W = $l.W; H = $l.H; Anchor = $null }
    $journal.Add(("libelle {0} : Y {1} -> {2} (centre sur {3})" -f $n, $l.Y, $yNouv, $cible))
}

# ───── 2 bis) libelles plus larges que leur texte et qui recouvrent un voisin : cadre raccourci ─────
# REGLE DESACTIVEE : un libelle a largeur fixe se coupe quand la fenetre est agrandie (AdaptationEcran). Les libelles gardent AutoSize.
foreach ($n in ($ctl.Keys | Where-Object { $false -and $ctl[$_].Type -eq 'Label' })) {
    $l = $ctl[$n]; $r = Rect $n
    $f = $policeMesure; if ($l.Police) { $st = if ($l.Police.Style -match 'Bold') { [System.Drawing.FontStyle]::Bold } else { [System.Drawing.FontStyle]::Regular }; try { $f = New-Object System.Drawing.Font($l.Police.Nom, [single]$l.Police.Taille, $st) } catch { } }
    $tw = [System.Windows.Forms.TextRenderer]::MeasureText(($l.Texte -replace '\s+',' ').Trim(), $f).Width + 18
    if ($r[2] -le $tw + 8) { continue }
    $over = $null; foreach ($v in (Voisins $l.Parent @($n))) { if ($ctl[$v].Type -ne 'Label' -and (Chevauche $r (Rect $v))) { $over = $v } }
    if (-not $over) { continue }
    $essai = @($r[0], $r[1], $tw, $r[3]); $coll = $null
    foreach ($v in (Voisins $l.Parent @($n))) { if ($ctl[$v].Type -ne 'Label' -and (Chevauche $essai (Rect $v))) { $coll = $v } }
    if ($coll) { continue }
    $nouv[$n] = @{ X = $r[0]; Y = $r[1]; W = $tw; H = $r[3]; Anchor = $null; AutoSizeFaux = $true }
    $journal.Add("libelle $n : largeur $($r[2]) -> $tw (ne recouvre plus $over)")
}
# ───── 2 ter) un grand composant cede la place aux libelles / champs qui le recouvrent a gauche ou en haut ─────
foreach ($g in ($ctl.Keys | Where-Object { $null -ne $ctl[$_].W -and $ctl[$_].Dock -eq '' -and (Grand $ctl[$_]) })) {
    $rg = Rect $g
    foreach ($a in (Voisins $ctl[$g].Parent @($g))) {
        if (Grand $ctl[$a]) { continue }
        $ra = Rect $a; if (-not (Chevauche $ra $rg)) { continue }
        $pt = Taille-Parent $ctl[$g].Parent
        if ($ra[0] -lt $rg[0] -and ($ra[0] + $ra[2]) -gt $rg[0] -and ($ra[0] + $ra[2] - $rg[0]) -le 60) {
            $d = $ra[0] + $ra[2] - $rg[0] + 8; $nouv[$g] = @{ X = $rg[0] + $d; Y = $rg[1]; W = $rg[2] - $d; H = $rg[3]; Anchor = $null }; $rg = Rect $g
            $journal.Add("grand composant $g : decale de $d px a droite (ne recouvre plus $a)")
        } elseif ($ra[1] -lt $rg[1] -and ($ra[1] + $ra[3]) -gt $rg[1] -and ($ra[1] + $ra[3] - $rg[1]) -le 60) {
            $d = $ra[1] + $ra[3] - $rg[1] + 6; $nouv[$g] = @{ X = $rg[0]; Y = $rg[1] + $d; W = $rg[2]; H = $rg[3] - $d; Anchor = $null }; $rg = Rect $g
            $journal.Add("grand composant $g : descendu de $d px (ne recouvre plus $a)")
        }
    }
}
# colonnes de libelles : meme bord gauche pour les libelles dont les champs sont dans la meme colonne
foreach ($grp in ($paires | Group-Object { "$($_.Parent)|$($_.ColX)" })) {
    if ($grp.Count -lt 2) { continue }
    $minX = ($grp.Group | ForEach-Object { (Rect $_.Label)[0] } | Measure-Object -Minimum).Minimum
    foreach ($e in $grp.Group) {
        $r = Rect $e.Label
        if ($r[0] -eq $minX) { continue }
        $essai = @($minX, $r[1], $r[2], $r[3]); $coll = $null
        foreach ($v in (Voisins $ctl[$e.Label].Parent @($e.Label))) { if (Chevauche $essai (Rect $v)) { $coll = $v } }
        if ($coll) { continue }
        $nouv[$e.Label] = @{ X = $minX; Y = $r[1]; W = $r[2]; H = $r[3]; Anchor = $null }
        $journal.Add("libelle $($e.Label) : X $($r[0]) -> $minX (colonne alignee a gauche)")
    }
}

# ───── 3) ancrages des grands composants / composants de droite ─────
function Ancrage([string]$parent) {
    $pt = Taille-Parent $parent
    foreach ($n in ($ctl.Keys | Where-Object { $ctl[$_].Parent -eq $parent -and $null -ne $ctl[$_].X -and $null -ne $ctl[$_].W })) {
        $c = $ctl[$n]; if ($c.Dock -ne '') { continue }
        $r = Rect $n
        $procheD = ($pt[0] - ($r[0] + $r[2])) -le 48; $procheB = ($pt[1] - ($r[1] + $r[3])) -le 48
        $a = $null
        if (Grand $c) {
            $flags = @('Top','Left'); if ($procheD) { $flags += 'Right' }; if ($procheB) { $flags += 'Bottom' }
            if ($flags.Count -gt 2) { $a = ($flags | ForEach-Object { "AnchorStyles.$_" }) -join ' Or ' }
        } elseif ($c.Type -eq 'Button' -and $nouv.ContainsKey($n) -and $nouv[$n].Anchor -eq 'DROITE') { $a = 'AnchorStyles.Top Or AnchorStyles.Right' }
        elseif ($c.Type -in 'Button' -and $procheD -and $r[0] -gt $pt[0] / 2) { $a = 'AnchorStyles.Top Or AnchorStyles.Right' }
        $memeAncrage = $false; if ($a -and $c.Anchor) { $memeAncrage = ((($c.Anchor -replace 'AnchorStyles\.','' -split ' Or ' | ForEach-Object { $_.Trim() } | Sort-Object) -join ',') -eq (($a -replace 'AnchorStyles\.','' -split ' Or ' | ForEach-Object { $_.Trim() } | Sort-Object) -join ',')) }
        if ($a -and -not $memeAncrage) {
            if (-not $nouv.ContainsKey($n)) { $nouv[$n] = @{ X = $c.X; Y = $c.Y; W = $c.W; H = $c.H; Anchor = $null } }
            $nouv[$n].Anchor = $a
            $journal.Add("ancrage $n : $a")
        }
        if ($c.Type -in 'GroupBox','Panel','TabControl','TabPage') { Ancrage $n }
    }
}
Ancrage ''

# ───── ecriture ─────
$ind = '        '
$anchorsAInserer = @{}; $autoAInserer = @{}
foreach ($n in $nouv.Keys) {
    $o = $ctl[$n]; $q = $nouv[$n]
    if ($o.LX -ge 0) { $lignes[$o.LX] = "$ind$n.Location = New Point($($q.X), $($q.Y))" }
    if ($o.LS -ge 0) { $lignes[$o.LS] = "$ind$n.Size = New Size($($q.W), $($q.H))" }
    if ($q.AutoSizeFaux) { if ($o.LAU -ge 0) { $lignes[$o.LAU] = "$ind$n.AutoSize = False" } elseif ($o.LX -ge 0) { $autoAInserer[$n] = "$ind$n.AutoSize = False" } }
    if ($q.Anchor) {
        $a = if ($q.Anchor -eq 'DROITE') { 'AnchorStyles.Top Or AnchorStyles.Right' } else { $q.Anchor }
        if ($o.LA -ge 0) { $lignes[$o.LA] = "$ind$n.Anchor = $a" } else { $anchorsAInserer[$n] = "$ind$n.Anchor = $a" }
    }
}
$nbModifs = $nouv.Count
$fenetre = (-not $SansFenetre) -and ($modales -notcontains $nomEcran) -and (($formW * $formH) -ge (600 * 400)) -and ($idxFormText -ge 0) -and (-not (($lignes -join "`n") -match 'WindowState = '))
if ($fenetre) { $journal.Add("fenetre : WindowState = Maximized (ouverture a la taille de l'ecran)") }
if ($Simulation) { $journal | ForEach-Object { Write-Host "  $_" }; Write-Host "[$nomEcran] simulation : $nbModifs composant(s), fenetre agrandie : $fenetre"; return }
# insertions de la fin vers le debut (les indices restent valides)
if ($fenetre) { $lignes.Insert($idxFormText + 1, "${ind}WindowState = FormWindowState.Maximized") }
$posLoc = @{}; for ($i = 0; $i -lt $lignes.Count; $i++) { if ($lignes[$i] -match '^\s{8}(\w+)\.Location = ') { $posLoc[$Matches[1]] = $i } }
$ordre = @($anchorsAInserer.Keys | Where-Object { $posLoc.ContainsKey($_) } | Sort-Object { $posLoc[$_] } -Descending)
foreach ($n in $ordre) { $lignes.Insert($posLoc[$n], $anchorsAInserer[$n]) }
$posLoc = @{}; for ($i = 0; $i -lt $lignes.Count; $i++) { if ($lignes[$i] -match '^\s{8}(\w+)\.Location = ') { $posLoc[$Matches[1]] = $i } }
foreach ($n in @($autoAInserer.Keys | Where-Object { $posLoc.ContainsKey($_) } | Sort-Object { $posLoc[$_] } -Descending)) { $lignes.Insert($posLoc[$n], $autoAInserer[$n]) }
[IO.File]::WriteAllText($chemin, ($lignes -join $sep), (New-Object System.Text.UTF8Encoding($bom)))
$journal | ForEach-Object { Write-Host "  $_" }
Write-Host "[$nomEcran] $nbModifs composant(s) modifie(s)"