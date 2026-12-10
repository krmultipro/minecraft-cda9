$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()

$preferences = 'HKEY_CURRENT_USER\Software\Minecraft-PortableMC'
$dernier = [Microsoft.Win32.Registry]::GetValue($preferences, 'Pseudo', '')
$form = New-Object Windows.Forms.Form
$form.Text = 'Minecraft'
$form.ClientSize = New-Object Drawing.Size(350, 124)
$form.FormBorderStyle = 'FixedDialog'
$form.StartPosition = 'CenterScreen'
$form.MaximizeBox = $false
$form.MinimizeBox = $false

$label = New-Object Windows.Forms.Label
$label.Text = 'Choisis ton pseudo (3 à 16 lettres A-Z, chiffres ou _).'
$label.AutoSize = $true
$label.Location = New-Object Drawing.Point(12, 14)

$champ = New-Object Windows.Forms.TextBox
$champ.Location = New-Object Drawing.Point(12, 40)
$champ.Width = 326
$champ.Text = [string]$dernier

$jouer = New-Object Windows.Forms.Button
$jouer.Text = 'Jouer'
$jouer.Location = New-Object Drawing.Point(178, 80)
$jouer.DialogResult = 'OK'
$valider = { $jouer.Enabled = $champ.Text -cmatch '\A[A-Za-z0-9_]{3,16}\z' }
$champ.Add_TextChanged($valider)
& $valider

$annuler = New-Object Windows.Forms.Button
$annuler.Text = 'Annuler'
$annuler.Location = New-Object Drawing.Point(263, 80)
$annuler.DialogResult = 'Cancel'
$form.Controls.AddRange(@($label, $champ, $jouer, $annuler))
$form.AcceptButton = $jouer
$form.CancelButton = $annuler
$form.ActiveControl = $champ
$champ.SelectAll()
try {
    if ($form.ShowDialog() -ne [Windows.Forms.DialogResult]::OK) { exit 0 }
    $pseudo = $champ.Text
} finally {
    $form.Dispose()
}

[Microsoft.Win32.Registry]::SetValue($preferences, 'Pseudo', $pseudo)

if (!(Get-Command docker.exe -ErrorAction SilentlyContinue)) {
    throw 'Installe Docker Desktop pour Windows, puis rouvre le lanceur.'
}
cmd.exe /d /c 'docker.exe info >nul 2>&1'
if ($LASTEXITCODE -ne 0) {
    Write-Host 'Démarrage de Docker Desktop…'
    docker.exe desktop start --timeout 120
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
$moteur = docker.exe info --format '{{.OSType}}'
if ($LASTEXITCODE -ne 0 -or $moteur -ne 'linux') {
    throw 'Dans Docker Desktop, sélectionne les conteneurs Linux, puis rouvre le lanceur.'
}

$nom = 'minecraft-cda-windows'
function Ouvrir-Bureau($idJeu) {
    $adresse = docker.exe port $idJeu 3000/tcp
    if ($LASTEXITCODE -ne 0 -or $adresse -notmatch '^127\.0\.0\.1:(\d+)$') {
        throw 'Docker ne fournit pas le port local du jeu.'
    }
    $url = "http://127.0.0.1:$($Matches[1])/"
    for ($i = 0; $i -lt 120; $i++) {
        try {
            $null = Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 2
            break
        } catch {
            if ($i -eq 119) {
                docker.exe logs --tail 15 $idJeu
                throw "Le bureau Minecraft ne répond pas sur $url"
            }
            Start-Sleep -Seconds 1
        }
    }
    Write-Host "Ouvre $url pour retrouver le jeu dans ton navigateur."
    Start-Process $url
}

$session = docker.exe ps -q --filter "name=^/${nom}$"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
if ($session) { Ouvrir-Bureau $session; exit 0 }

# Tester les prérequis sans afficher les erreurs internes de la distribution WSL par défaut.
if (Get-Command wsl.exe -ErrorAction SilentlyContinue) {
    cmd.exe /d /c 'wsl.exe --exec /bin/bash --version >nul 2>&1 && wsl.exe --exec test -S /mnt/wslg/.X11-unix/X0 >nul 2>&1 && wsl.exe --exec docker info >nul 2>&1'
    if ($LASTEXITCODE -eq 0) {
        wsl.exe --cd $PSScriptRoot --exec /bin/bash ./lancer.sh wsl $pseudo
        exit $LASTEXITCODE
    }
}

Write-Host 'Minecraft va démarrer dans ton navigateur. Garde ce terminal ouvert pendant la partie.'
$image = 'minecraft-cda-bureau:0.8.1'
cmd.exe /d /c "docker.exe image inspect ${image} >nul 2>&1"
if ($LASTEXITCODE -ne 0) {
    docker.exe build --platform linux/amd64 -t $image (Join-Path $PSScriptRoot 'macos')
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}
$idJeu = docker.exe run --platform linux/amd64 -d --rm --name $nom -p 127.0.0.1::3000 --shm-size=1g -e PUID=1000 -e PGID=1000 -e "MINECRAFT_PSEUDO=$pseudo" -v minecraft-donnees:/config $image
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
try {
    Ouvrir-Bureau $idJeu
    docker.exe exec --user abc $idJeu bash /usr/local/bin/minecraft-session --suivre
    $codeJeu = $LASTEXITCODE
} finally {
    $null = docker.exe stop $idJeu
}
exit $codeJeu
