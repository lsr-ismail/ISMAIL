Imports System.Drawing
Imports System.Runtime.CompilerServices
Imports System.Windows.Forms

' ================================================================
'  Charte.vb — charte graphique unique de BETONIA (design system centralisé)
'  ─────────────────────────────────────────────────────────────
'  Toutes les couleurs, polices et dimensions communes sont définies ICI, une seule fois.
'  Pour changer l'apparence de tous les tableaux (ou de tous les boutons), modifier uniquement ce fichier.
'
'  • Aucune logique métier n'est touchée : seulement l'apparence.
'  • Couleurs fonctionnelles (alarmes, défauts, marche/arrêt, états des équipements) : NON gérées ici,
'    elles restent posées par chaque écran. Les couleurs posées sur une ligne ou une cellule précise
'    (ex. surbrillance d'une ligne en alerte) sont conservées.
'  • Appliquée automatiquement à toutes les fenêtres ouvertes (voir AdaptationEcran.Balayer),
'    y compris celles construites en code et les boîtes modales.
' ================================================================
Public NotInheritable Class Charte

    Private Sub New()
    End Sub

    ' ───── Palette (voir docs/UI_COLOR_PALETTE.md) ─────
    Public Shared ReadOnly FondFenetre As Color = ColorTranslator.FromHtml("#F0F0F0")
    Public Shared ReadOnly FondContenu As Color = ColorTranslator.FromHtml("#FFFFFF")
    Public Shared ReadOnly TexteNormal As Color = ColorTranslator.FromHtml("#1F1F1F")
    Public Shared ReadOnly TexteSecondaire As Color = ColorTranslator.FromHtml("#5A5A5A")
    Public Shared ReadOnly Bordure As Color = ColorTranslator.FromHtml("#A0A0A0")
    Public Shared ReadOnly Accent As Color = ColorTranslator.FromHtml("#0B3D5C")
    Public Shared ReadOnly EnteteTableau As Color = ColorTranslator.FromHtml("#404040")
    Public Shared ReadOnly EnteteTexte As Color = ColorTranslator.FromHtml("#FFFFFF")
    Public Shared ReadOnly LigneAlternee As Color = ColorTranslator.FromHtml("#F5F5F5")
    Public Shared ReadOnly LigneSelection As Color = ColorTranslator.FromHtml("#D9E2EC")
    Public Shared ReadOnly Grille As Color = ColorTranslator.FromHtml("#D0D0D0")
    Public Shared ReadOnly Desactive As Color = ColorTranslator.FromHtml("#8A8A8A")

    ' ───── Typographie (voir docs/UI_TYPOGRAPHY.md) ─────
    Public Const FamillePolice As String = "Segoe UI"
    Public Const TailleTexte As Single = 10.0F
    Public Const TailleEnteteTableau As Single = 10.0F
    Public Const HauteurLigneTableau As Integer = 26
    Public Const HauteurEnteteTableau As Integer = 30

    Private Shared ReadOnly _grilles As New ConditionalWeakTable(Of DataGridView, Object)()

    ''' <summary>Style commun de tous les tableaux. Idempotent ; peut être rappelé à tout moment.</summary>
    Public Shared Sub AppliquerTableau(g As DataGridView)
        If g Is Nothing OrElse g.IsDisposed Then Return
        g.SuspendLayout()
        Try
            g.EnableHeadersVisualStyles = False
            g.BorderStyle = BorderStyle.FixedSingle
            g.BackgroundColor = FondContenu
            g.GridColor = Grille
            g.CellBorderStyle = DataGridViewCellBorderStyle.Single
            g.ColumnHeadersBorderStyle = DataGridViewHeaderBorderStyle.Single
            g.RowHeadersBorderStyle = DataGridViewHeaderBorderStyle.Single
            g.ColumnHeadersHeightSizeMode = DataGridViewColumnHeadersHeightSizeMode.DisableResizing
            g.ColumnHeadersHeight = HauteurEnteteTableau

            With g.ColumnHeadersDefaultCellStyle
                .BackColor = EnteteTableau
                .ForeColor = EnteteTexte
                .SelectionBackColor = EnteteTableau
                .SelectionForeColor = EnteteTexte
                .Font = New Font(FamillePolice, TailleEnteteTableau, FontStyle.Bold, GraphicsUnit.Point)
                .Alignment = DataGridViewContentAlignment.MiddleLeft
                .WrapMode = DataGridViewTriState.False
            End With
            g.RowHeadersDefaultCellStyle.BackColor = FondFenetre
            g.RowHeadersDefaultCellStyle.SelectionBackColor = FondFenetre

            With g.DefaultCellStyle
                .BackColor = FondContenu
                .ForeColor = TexteNormal
                .SelectionBackColor = LigneSelection
                .SelectionForeColor = TexteNormal
            End With
            g.AlternatingRowsDefaultCellStyle.BackColor = LigneAlternee
            g.AlternatingRowsDefaultCellStyle.SelectionBackColor = LigneSelection
            g.AlternatingRowsDefaultCellStyle.SelectionForeColor = TexteNormal
            g.RowTemplate.Height = HauteurLigneTableau
            g.RowHeadersWidthSizeMode = DataGridViewRowHeadersWidthSizeMode.DisableResizing
            AjusterColonnes(g)
        Finally
            g.ResumeLayout(False)
        End Try
    End Sub

    ''' <summary>Colonnes à largeur fixe : jamais plus étroites que leur en-tête ; la dernière absorbe la largeur restante.</summary>
    Private Shared Sub AjusterColonnes(g As DataGridView)
        If g.AutoSizeColumnsMode <> DataGridViewAutoSizeColumnsMode.None Then Return
        Dim derniere As DataGridViewColumn = Nothing
        For Each col As DataGridViewColumn In g.Columns
            If Not col.Visible Then Continue For
            If col.AutoSizeMode = DataGridViewAutoSizeColumnMode.NotSet OrElse col.AutoSizeMode = DataGridViewAutoSizeColumnMode.None Then
                Dim w As Integer = col.GetPreferredWidth(DataGridViewAutoSizeColumnMode.ColumnHeader, True)
                If col.Width < w Then col.Width = w
                derniere = col
            End If
        Next
        If derniere IsNot Nothing Then
            derniere.MinimumWidth = Math.Max(derniere.MinimumWidth, derniere.Width)
            derniere.AutoSizeMode = DataGridViewAutoSizeColumnMode.Fill
        End If
    End Sub


    ' ───── Boutons : rectangle à coins arrondis (4 px), bordure fine, survol et appui ─────
    Public Const RayonBouton As Integer = 4
    Public Shared ReadOnly BoutonFond As Color = ColorTranslator.FromHtml("#FAFAFA")
    Public Shared ReadOnly BoutonSurvol As Color = ColorTranslator.FromHtml("#E6EBF0")
    Public Shared ReadOnly BoutonAppui As Color = ColorTranslator.FromHtml("#D9E2EC")
    Public Shared ReadOnly AccentSurvol As Color = ColorTranslator.FromHtml("#1A5278")
    Public Shared ReadOnly Destructif As Color = ColorTranslator.FromHtml("#8B1A1A")

    Private Shared ReadOnly _boutons As New ConditionalWeakTable(Of Button, Object)()
    Private Shared ReadOnly _rxPrincipal As New System.Text.RegularExpressions.Regex("^\s*(valider|enregistrer|nouveau|nouvelle|ajouter|créer|creer|ok|appliquer|lancer|démarrer|demarrer)\b", System.Text.RegularExpressions.RegexOptions.IgnoreCase)
    Private Shared ReadOnly _rxDestructif As New System.Text.RegularExpressions.Regex("^\s*(supprim|suppr\b|effacer)", System.Text.RegularExpressions.RegexOptions.IgnoreCase)

    ''' <summary>Vrai si la propriété a été posée explicitement par l'écran (couleur fonctionnelle à conserver).</summary>
    Private Shared Function Explicite(c As Control, propriete As String) As Boolean
        Try
            Dim p As System.ComponentModel.PropertyDescriptor = System.ComponentModel.TypeDescriptor.GetProperties(c)(propriete)
            Return p IsNot Nothing AndAlso p.ShouldSerializeValue(c)
        Catch
            Return False
        End Try
    End Function

    ''' <summary>Style commun des boutons. Les boutons à couleur posée par l'écran (états, commandes) gardent leur couleur.</summary>
    Public Shared Sub AppliquerBouton(b As Button)
        If b Is Nothing OrElse b.IsDisposed Then Return
        ' la couleur d'origine est lue une seule fois (après notre passage, BackColor est toujours « posée »)
        Dim marque As Object = Nothing
        If Not _boutons.TryGetValue(b, marque) Then
            marque = Explicite(b, "BackColor")
            _boutons.Add(b, marque)
        ElseIf Not CBool(marque) AndAlso b.BackColor.ToArgb() <> BoutonFond.ToArgb() AndAlso b.BackColor.ToArgb() <> Accent.ToArgb() Then
            ' l'écran a posé lui-même une couleur depuis (état marche/arrêt…) : elle devient fonctionnelle, on n'y touche plus
            marque = True
            _boutons.Remove(b) : _boutons.Add(b, marque)
        End If
        Dim couleurFonctionnelle As Boolean = CBool(marque)
        b.FlatStyle = FlatStyle.Flat
        b.FlatAppearance.BorderSize = 1
        If Not couleurFonctionnelle Then
            ' bouton désactivé : toujours l'apparence secondaire (texte grisé lisible sur fond clair)
            Dim principal As Boolean = _rxPrincipal.IsMatch(b.Text) AndAlso b.Enabled
            Dim destructif As Boolean = _rxDestructif.IsMatch(b.Text)
            b.UseVisualStyleBackColor = False
            If principal Then
                b.BackColor = Accent : b.ForeColor = Color.White
                b.FlatAppearance.BorderColor = Accent
                b.FlatAppearance.MouseOverBackColor = AccentSurvol
                b.FlatAppearance.MouseDownBackColor = Accent
            Else
                b.BackColor = BoutonFond
                b.ForeColor = If(destructif, Destructif, TexteNormal)
                b.FlatAppearance.BorderColor = If(destructif, Destructif, Bordure)
                b.FlatAppearance.MouseOverBackColor = BoutonSurvol
                b.FlatAppearance.MouseDownBackColor = BoutonAppui
            End If
        Else
            b.FlatAppearance.BorderColor = Bordure
        End If
        ArrondirBouton(b)
    End Sub

    Private Shared Sub ArrondirBouton(b As Button)
        If b.Width < 2 * RayonBouton OrElse b.Height < 2 * RayonBouton Then Return
        Using gp As New System.Drawing.Drawing2D.GraphicsPath()
            Dim d As Integer = RayonBouton * 2
            gp.AddArc(0, 0, d, d, 180, 90)
            gp.AddArc(b.Width - d, 0, d, d, 270, 90)
            gp.AddArc(b.Width - d, b.Height - d, d, d, 0, 90)
            gp.AddArc(0, b.Height - d, d, d, 90, 90)
            gp.CloseAllFigures()
            Dim ancienne As Region = b.Region
            b.Region = New Region(gp)
            If ancienne IsNot Nothing Then ancienne.Dispose()
        End Using
    End Sub

    Private Shared Iterator Function Boutons(c As Control) As IEnumerable(Of Button)
        For Each e As Control In c.Controls
            Dim b As Button = TryCast(e, Button)
            If b IsNot Nothing Then Yield b
            For Each x In Boutons(e)
                Yield x
            Next
        Next
    End Function
    ''' <summary>Prend en charge les tableaux d'une fenêtre (chacun une seule fois). Appelée par le balayage.</summary>
    Public Shared Sub Surveiller(f As Form)
        Try
            If f Is Nothing OrElse f.IsDisposed OrElse Not f.IsHandleCreated Then Return
            For Each g As DataGridView In Tableaux(f)
                Dim marque As Object = Nothing
                If _grilles.TryGetValue(g, marque) Then Continue For
                _grilles.Add(g, True)
                AppliquerTableau(g)
                ' le style est reposé après chaque chargement de données (certains écrans le modifient dans leur code)
                AddHandler g.DataBindingComplete, Sub(s, e) AppliquerTableau(DirectCast(s, DataGridView))
            Next
            For Each b As Button In Boutons(f)
                Dim marque As Object = Nothing
                If _boutons.TryGetValue(b, marque) Then Continue For
                AppliquerBouton(b)
                AddHandler b.SizeChanged, Sub(s, e) ArrondirBouton(DirectCast(s, Button))
                AddHandler b.TextChanged, Sub(s, e) AppliquerBouton(DirectCast(s, Button))
                AddHandler b.EnabledChanged, Sub(s, e) AppliquerBouton(DirectCast(s, Button))
            Next
        Catch ex As Exception
            Debug.WriteLine("Charte.Surveiller : " & ex.Message)
        End Try
    End Sub

    Private Shared Iterator Function Tableaux(c As Control) As IEnumerable(Of DataGridView)
        For Each e As Control In c.Controls
            Dim g As DataGridView = TryCast(e, DataGridView)
            If g IsNot Nothing Then Yield g
            For Each x In Tableaux(e)
                Yield x
            Next
        Next
    End Function

End Class
