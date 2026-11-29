Imports System.ComponentModel
Imports System.Drawing
Imports System.Runtime.CompilerServices
Imports System.Windows.Forms

' ================================================================
'  AdaptationEcran.vb — le contenu des fenêtres suit la taille de l'écran
'  ─────────────────────────────────────────────────────────────
'  PROBLÈME : les écrans ont été dessinés en tailles fixes (≈ 1082 × 723 px). Agrandis en plein écran, le contenu
'  restait collé en haut à gauche et le reste de la fenêtre était vide.
'
'  PRINCIPE : quand une fenêtre est agrandie (ou restaurée), tout son contenu est mis à l'échelle de façon
'  PROPORTIONNELLE : facteur = min(largeur_dispo / largeur_conception, hauteur_dispo / hauteur_conception),
'  borné entre 1,0 et 1,8. Positions et tailles suivent la police de la fenêtre (AutoScaleMode.Font) ; les polices
'  posées explicitement sur des contrôles sont mises à l'échelle ici. L'espace restant sur l'axe le plus long est
'  absorbé par les composants ancrés (tableaux, onglets, groupes : Anchor posé dans les Designer).
'
'  • Aucune logique métier n'est touchée : seulement tailles, positions et polices.
'  • Mécanisme central (balayage de Application.OpenForms toutes les 250 ms) : il survit à la régénération
'    des fichiers *.Designer.vb par Visual Studio.
'  • Exclus : écrans de conduite (positions liées au dessin du synoptique), boîtes modales, petites fenêtres.
' ================================================================
Public NotInheritable Class AdaptationEcran

    Private Sub New()
    End Sub

    Private Const FACTEUR_MIN As Double = 1.0
    Private Const FACTEUR_MAX As Double = 1.8
    Private Const TOLERANCE As Double = 0.04
    Private Const FACTEUR_MIN_PETIT_ECRAN As Double = 0.85

    Private Shared ReadOnly _exclus As String() = {"Synoptique", "PanelMain", "Form_Test_Synoptique", "Assistance___PLC", "Dosage_manuel",
        "Frm_ParamEquipement", "LoginForm", "FrmLicence", "FrmRecherche", "Form_ConfirmationBL", "Form_ChoixImpressionBL",
        "Frm_Config_Case", "Frm_Config_Automate", "Frm_StockElement"}

    Private NotInheritable Class Etat
        Public Ignorer As Boolean
        Public GrillesAjustees As Boolean
        Public FontOrigine As Font
        Public ConceptionClient As Size
        Public Facteur As Double = 1.0
        Public EtatFenetre As FormWindowState
        Public FontsExplicites As New Dictionary(Of Control, Font)
        Public FontsGrilles As New Dictionary(Of DataGridView, Font)
    End Class

    Private Shared ReadOnly _etats As New ConditionalWeakTable(Of Form, Etat)()
    Private Shared _timer As Timer

    ''' <summary>À appeler une fois au démarrage (voir MyApplication.Adaptation.vb).</summary>
    Public Shared Sub Demarrer()
        If _timer IsNot Nothing Then Return
        _timer = New Timer() With {.Interval = 250}
        AddHandler _timer.Tick, AddressOf Balayer
        _timer.Start()
    End Sub

    Private Shared Sub Balayer(sender As Object, e As EventArgs)
        Try
            For Each f As Form In Application.OpenForms.Cast(Of Form).ToList()
                Charte.Surveiller(f)
                Surveiller(f)
            Next
        Catch ex As Exception
            Debug.WriteLine("AdaptationEcran.Balayer : " & ex.Message)
        End Try
    End Sub

    ''' <summary>Prend en charge une fenêtre (une seule fois) et applique la mise à l'échelle si besoin.</summary>
    Public Shared Sub Surveiller(f As Form)
        Try
            If f Is Nothing OrElse f.IsDisposed OrElse Not f.IsHandleCreated OrElse Not f.Visible Then Return
            Dim st As Etat = Nothing
            If Not _etats.TryGetValue(f, st) Then
                st = New Etat()
                _etats.Add(f, st)
                If Not Eligible(f) Then st.Ignorer = True : Return
                st.FontOrigine = f.Font
                st.EtatFenetre = f.WindowState
                ' taille de conception = taille « restaurée » de la fenêtre (valable même si elle s'ouvre agrandie)
                Dim nonClient As Size = f.Size - f.ClientSize
                Dim rb As Size = f.RestoreBounds.Size
                st.ConceptionClient = New Size(Math.Max(300, rb.Width - nonClient.Width), Math.Max(200, rb.Height - nonClient.Height))
                ' certains écrans ont du contenu au-delà de leur taille dessinée : on prend l'étendue réelle du contenu
                Dim ext As Size = Etendue(f)
                st.ConceptionClient = New Size(Math.Max(st.ConceptionClient.Width, ext.Width + 8), Math.Max(st.ConceptionClient.Height, ext.Height + 8))
                For Each c As Control In Descendants(f)
                    If TypeOf c Is DataGridView Then
                        st.FontsGrilles(DirectCast(c, DataGridView)) = c.Font
                    ElseIf PoliceExplicite(c) Then
                        st.FontsExplicites(c) = c.Font
                    End If
                Next
                AddHandler f.Resize, AddressOf SurRedimensionnement
            End If
            If st.Ignorer Then Return
            If Not st.GrillesAjustees Then st.GrillesAjustees = True : AjusterGrilles(st)
            Appliquer(f, st)
            VerifierDefilement(f)
        Catch ex As Exception
            Debug.WriteLine("AdaptationEcran.Surveiller : " & ex.Message)
        End Try
    End Sub

    Private Shared Sub SurRedimensionnement(sender As Object, e As EventArgs)
        Try
            Dim f As Form = CType(sender, Form)
            Dim st As Etat = Nothing
            If Not _etats.TryGetValue(f, st) OrElse st.Ignorer Then Return
            ' seulement lors d'un agrandissement / d'une restauration (pas pendant un redimensionnement à la souris)
            If f.WindowState <> st.EtatFenetre Then
                st.EtatFenetre = f.WindowState
                Appliquer(f, st)
            End If
            VerifierDefilement(f)
        Catch ex As Exception
            Debug.WriteLine("AdaptationEcran.SurRedimensionnement : " & ex.Message)
        End Try
    End Sub

    Private Shared Function Eligible(f As Form) As Boolean
        If TypeOf f Is PrintPreviewDialog Then Return False
        If _exclus.Contains(f.GetType().Name, StringComparer.OrdinalIgnoreCase) Then Return False
        If f.AutoScaleMode <> AutoScaleMode.Font AndAlso f.AutoScaleMode <> AutoScaleMode.None Then Return False
        If f.Modal OrElse f.MdiParent IsNot Nothing Then Return False
        Return True
    End Function

    Private Shared Sub Appliquer(f As Form, st As Etat)
        Dim fz As Double = FACTEUR_MIN
        If f.WindowState = FormWindowState.Maximized Then
            Dim cw As Double = f.ClientSize.Width, ch As Double = f.ClientSize.Height
            fz = Math.Min(cw / st.ConceptionClient.Width, ch / st.ConceptionClient.Height)
            ' petit écran (portable, 125 / 150 %) : on réduit légèrement plutôt que de couper ; au-delà, défilement
            fz = Math.Max(FACTEUR_MIN_PETIT_ECRAN, Math.Min(FACTEUR_MAX, fz))
        End If
        If Math.Abs(fz - st.Facteur) < TOLERANCE Then Return
        f.SuspendLayout()
        Try
            ' polices posées explicitement sur des contrôles (les autres suivent la police de la fenêtre)
            For Each kv In st.FontsExplicites
                If Not kv.Key.IsDisposed Then
                    kv.Key.Font = New Font(kv.Value.FontFamily, CSng(kv.Value.SizeInPoints * fz), kv.Value.Style, GraphicsUnit.Point)
                End If
            Next
            If f.AutoScaleMode = AutoScaleMode.None Then
                ' fenêtre sans mise à l'échelle automatique : on met chaque contrôle de premier niveau à l'échelle (rapport incrémental)
                Dim r As Single = CSng(fz / st.Facteur)
                For Each c As Control In f.Controls.Cast(Of Control).ToList()
                    c.Scale(New SizeF(r, r))
                Next
                f.Font = New Font(st.FontOrigine.FontFamily, CSng(st.FontOrigine.SizeInPoints * fz), st.FontOrigine.Style, GraphicsUnit.Point)
            Else
                ' police de la fenêtre : AutoScaleMode.Font met alors à l'échelle positions et tailles de tout le contenu
                f.Font = New Font(st.FontOrigine.FontFamily, CSng(st.FontOrigine.SizeInPoints * fz), st.FontOrigine.Style, GraphicsUnit.Point)
            End If
            ' tableaux : police d'origine conservée (le tableau grandit, pas le texte) -> colonnes jamais coupées
            For Each kv In st.FontsGrilles
                If Not kv.Key.IsDisposed Then kv.Key.Font = kv.Value
            Next
            st.Facteur = fz
        Finally
            f.ResumeLayout(True)
        End Try
        AjusterGrilles(st)
    End Sub

    ''' <summary>Tableaux en mode « Fill » : poids de colonne = largeur du contenu, pour qu'aucune colonne ne soit coupée ni démesurée.</summary>
    Private Shared Sub AjusterGrilles(st As Etat)
        For Each kv In st.FontsGrilles
            Try
                Dim g As DataGridView = kv.Key
                If g.IsDisposed OrElse g.AutoSizeColumnsMode <> DataGridViewAutoSizeColumnsMode.Fill Then Continue For
                For Each col As DataGridViewColumn In g.Columns
                    If Not col.Visible Then Continue For
                    Dim w As Integer = col.GetPreferredWidth(DataGridViewAutoSizeColumnMode.AllCells, True)
                    col.FillWeight = Math.Max(20, w)
                    col.MinimumWidth = Math.Min(Math.Max(40, w), 160)
                Next
            Catch ex As Exception
                Debug.WriteLine("AdaptationEcran.AjusterGrilles : " & ex.Message)
            End Try
        Next
    End Sub

    ''' <summary>Étendue du contenu : bord droit et bord bas les plus éloignés des contrôles visibles non ancrés au bord (Dock).</summary>
    Private Shared Function Etendue(f As Form) As Size
        Dim w As Integer = 0, h As Integer = 0
        For Each c As Control In f.Controls
            If Not c.Visible OrElse c.Dock <> DockStyle.None Then Continue For
            ' un contrôle étiré par ses ancrages (gauche + droite, haut + bas) suit la fenêtre : il ne compte que par son origine
            Dim etireL As Boolean = (c.Anchor And AnchorStyles.Left) <> 0 AndAlso (c.Anchor And AnchorStyles.Right) <> 0
            Dim etireH As Boolean = (c.Anchor And AnchorStyles.Top) <> 0 AndAlso (c.Anchor And AnchorStyles.Bottom) <> 0
            w = Math.Max(w, If(etireL, c.Left + Math.Min(c.Width, 200), c.Right) - f.AutoScrollPosition.X)
            h = Math.Max(h, If(etireH, c.Top + Math.Min(c.Height, 150), c.Bottom) - f.AutoScrollPosition.Y)
        Next
        Return New Size(w, h)
    End Function

    ''' <summary>Si le contenu ne tient pas dans la fenêtre (petit écran), une barre de défilement apparaît : rien n'est caché.</summary>
    Private Shared Sub VerifierDefilement(f As Form)
        Dim ext As Size = Etendue(f)
        Dim deborde As Boolean = ext.Width > f.ClientSize.Width + 2 OrElse ext.Height > f.ClientSize.Height + 2
        If deborde AndAlso Not f.AutoScroll Then
            f.AutoScroll = True
        ElseIf Not deborde AndAlso f.AutoScroll AndAlso f.AutoScrollPosition = Point.Empty AndAlso
               ext.Width <= f.ClientSize.Width - SystemInformation.VerticalScrollBarWidth AndAlso
               ext.Height <= f.ClientSize.Height - SystemInformation.HorizontalScrollBarHeight Then
            f.AutoScroll = False
        End If
    End Sub

    Private Shared Function Descendants(c As Control) As IEnumerable(Of Control)
        Dim l As New List(Of Control)
        For Each e As Control In c.Controls
            l.Add(e)
            l.AddRange(Descendants(e))
        Next
        Return l
    End Function

    ''' <summary>Vrai si la police du contrôle a été posée explicitement (et non héritée de la fenêtre).</summary>
    Private Shared Function PoliceExplicite(c As Control) As Boolean
        Try
            Dim p As PropertyDescriptor = TypeDescriptor.GetProperties(c)("Font")
            Return p IsNot Nothing AndAlso p.ShouldSerializeValue(c)
        Catch
            Return False
        End Try
    End Function

End Class
