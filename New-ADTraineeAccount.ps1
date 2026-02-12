# Importation du module Active Directory
Import-Module ActiveDirectory

Write-Host "Comment souhaitez-vous exécuter le script ?"
Write-Host "1. Manuellement"
Write-Host "2. Depuis un fichier CSV"
$choix = Read-Host "Votre choix (1 ou 2)"

if ($choix -eq 1) {
    # Mode manuel
    $ref_stage = Read-Host "Référence du stage"
    $date = Read-Host "Date de début (format jjmmaa)"
    
    # Assemblage de la date
    $d1 = $date.Substring(0,2)
    $d2 = $date.Substring(2,2)
    $d3 = $date.Substring(4,2)
    $date = "$d1/$d2/$d3"
    $date1 = Get-Date -Format "MM-dd" $date
    
    # Calcul de la date d'expiration
    $jour = Get-Date $date
    $fin = 1..7 | ForEach-Object { $jour.AddDays($_) } | Where-Object { $_.DayOfWeek -eq "Sunday" }
    $ref_stage = $ref_stage.ToLower()
    
    do {
        $nom = (Read-Host "Nom du stagiaire").ToLower()
        $prenom = (Read-Host "Prénom du stagiaire").ToLower()
        
        # Gestion des noms composés
        $nom = $nom -replace '\s','-'
        
        # Variables
        $ou = "OU=anydesk,OU=acces-rds,DC=orsys,DC=net"
        $domain = "orsys.net"
        $mdp = "any-$ref_stage"
        $description = "$date1 - $ref_stage"
        $expire = Get-Date -Format "dd/MM/yyyy" $fin
        
        # Calcul des initiales du prénom
        $split = $prenom.Split('-')
        $ini = ''
        $split | ForEach-Object { $ini += $_.Substring(0,1) }
        $login = "$ini`_$nom"
        
        try {
            # Création du compte
            New-ADUser -SamAccountName $login `
                -UserPrincipalName "$login@orsys.net" `
                -Name "$prenom $nom" `
                -GivenName $prenom `
                -Surname $nom `
                -Enabled $true `
                -DisplayName "$nom, $prenom" `
                -Path $ou `
                -AccountPassword (ConvertTo-SecureString $mdp -AsPlainText -Force) `
                -AccountExpirationDate $expire `
                -EmailAddress "$login@$domain" `
                -ChangePasswordAtLogon $false `
                -Description $description
            
            # Ajout au groupe
            Add-ADGroupMember -Identity "accès-rds" -Members $login
            
            # Création du fichier récapitulatif
            $recap = [PSCustomObject]@{
                Stagiaire = "$prenom $nom"
                'Identifiant web' = "$login@$domain"
                'MDP WEB' = $mdp
                'Code anydesk' = "À renseigner par l'équipe pro"
                'MDP anydesk' = $mdp
            }
            $recap | Export-Csv -Path "C:\scripts\userad.txt" -Append -NoTypeInformation -Encoding UTF8
            
            Write-Host "Utilisateur $login créé avec succès !" -ForegroundColor Green
            Write-Host "Fichier récapitulatif : C:\scripts\userad.txt"
        }
        catch {
            Write-Host "Erreur lors de la création de $login : $_" -ForegroundColor Red
        }
        
        $n = Read-Host "Avez-vous d'autres utilisateurs à ajouter ? (o/n)"
    }
    while ($n -like "o")
}
else {
    # Mode CSV
    Clear-Host
    try {
        $CalcAD = Import-Csv -Delimiter ";" -Path "C:\Scripts\Calc_powershell_script.csv"
        Write-Host "Importation du fichier CSV réussie" -ForegroundColor Green
        
        foreach ($user in $CalcAD) {
            $prenom = $user.prenom.ToLower()
            $nom = $user.nom.ToLower()
            $date_debut = $user.date_debut
            $ref_stage = $user.ref_stage.ToLower()
            
            # Variables
            $ou = "OU=anydesk,OU=acces-rds,DC=orsys,DC=net"
            $domain = "orsys.net"
            $mdp = "any-$ref_stage"
            $date1 = Get-Date -Format "MM-dd" $date_debut
            $description = "$date1 - $ref_stage"
            
            # Calcul de la date d'expiration
            $jour = Get-Date $date_debut
            $fin = 1..7 | ForEach-Object { $jour.AddDays($_) } | Where-Object { $_.DayOfWeek -eq "Sunday" }
            $expire = Get-Date -Format "dd/MM/yyyy" $fin
            
            # Gestion des noms composés
            $nom = $nom -replace '\s','-'
            
            # Calcul des initiales
            $split = $prenom.Split('-')
            $ini = ''
            $split | ForEach-Object { $ini += $_.Substring(0,1) }
            $login = "$ini`_$nom"
            
            Write-Host "Création de l'utilisateur $login..." -ForegroundColor Cyan
            
            try {
                New-ADUser -SamAccountName $login `
                    -UserPrincipalName "$login@orsys.net" `
                    -Name "$prenom $nom" `
                    -GivenName $prenom `
                    -Surname $nom `
                    -Enabled $true `
                    -DisplayName "$nom, $prenom" `
                    -Path $ou `
                    -AccountPassword (ConvertTo-SecureString $mdp -AsPlainText -Force) `
                    -AccountExpirationDate $expire `
                    -EmailAddress "$login@$domain" `
                    -ChangePasswordAtLogon $false `
                    -Description $description
                
                Add-ADGroupMember -Identity "accès-rds" -Members $login
                
                $recap = [PSCustomObject]@{
                    Stagiaire = "$prenom $nom"
                    'Identifiant web' = "$login@$domain"
                    'MDP WEB' = $mdp
                    'Code anydesk' = "À renseigner par l'équipe pro"
                    'MDP anydesk' = $mdp
                }
                $recap | Export-Csv -Path "C:\scripts\userad.txt" -Append -NoTypeInformation -Encoding UTF8
                
                Write-Host "? Utilisateur $login créé avec succès" -ForegroundColor Green
            }
            catch {
                Write-Host "? Erreur pour $login : $_" -ForegroundColor Red
            }
        }
    }
    catch {
        Write-Host "Erreur lors de l'importation du CSV : $_" -ForegroundColor Red
    }
}

Write-Host "`nFin du script" -ForegroundColor Yellow