' Démarre l'adaptation des fenêtres à la taille de l'écran (voir AdaptationEcran.vb).
Namespace My
    Partial Friend Class MyApplication
        Private Sub MyApplication_Startup_Adaptation(sender As Object, e As ApplicationServices.StartupEventArgs) Handles Me.Startup
            AdaptationEcran.Demarrer()
        End Sub
    End Class
End Namespace
