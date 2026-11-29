' Démarre l'adaptation des fenêtres à la taille de l'écran (voir AdaptationEcran.vb).
Namespace My
    Partial Friend Class MyApplication
        Private Sub MyApplication_Startup_Adaptation(sender As Object, e As ApplicationServices.StartupEventArgs) Handles Me.Startup
            AdaptationEcran.Demarrer()
        End Sub

        ' Texte net à 125 % / 150 % : l'application gère elle-même le DPI de chaque écran (au lieu d'un étirement par Windows)
        Private Sub MyApplication_ApplyApplicationDefaults(sender As Object, e As ApplicationServices.ApplyApplicationDefaultsEventArgs) Handles Me.ApplyApplicationDefaults
            e.HighDpiMode = HighDpiMode.PerMonitorV2
        End Sub
    End Class
End Namespace
