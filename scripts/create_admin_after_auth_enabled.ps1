# Run AFTER enabling Authentication in Firebase Console (Email/Password).
$ErrorActionPreference = "Stop"
$ApiKey = "AIzaSyBOuzhNyrpe9tyXrDq0QZ-5BCZrjD2WT_M"
$ProjectId = "nfc-attendance-4066f"
$Email = "admin@mail.com"
$Password = "admin1234"
$Role = "admin"

Write-Host "Creating admin account..."
$signUpBody = @{ email = $Email; password = $Password; returnSecureToken = $true } | ConvertTo-Json
$signUpUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$ApiKey"

try {
  $auth = Invoke-RestMethod -Uri $signUpUrl -Method Post -ContentType "application/json" -Body $signUpBody
} catch {
  $stream = $_.Exception.Response.GetResponseStream()
  $reader = New-Object System.IO.StreamReader($stream)
  $errJson = $reader.ReadToEnd() | ConvertFrom-Json
  if ($errJson.error.message -eq "EMAIL_EXISTS") {
    Write-Host "User exists - signing in..."
    $signInBody = @{ email = $Email; password = $Password; returnSecureToken = $true } | ConvertTo-Json
    $signInUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$ApiKey"
    $auth = Invoke-RestMethod -Uri $signInUrl -Method Post -ContentType "application/json" -Body $signInBody
  } elseif ($errJson.error.message -eq "CONFIGURATION_NOT_FOUND") {
    Write-Host ""
    Write-Host "ERROR: Firebase Authentication is not set up yet."
    Write-Host "1. Open: https://console.firebase.google.com/project/$ProjectId/authentication"
    Write-Host "2. Click Get started"
    Write-Host "3. Enable Email/Password provider"
    Write-Host "4. Run this script again"
    exit 1
  } else {
    throw $errJson.error.message
  }
}

$uid = $auth.localId
$idToken = $auth.idToken

$firestoreUrl = "https://firestore.googleapis.com/v1/projects/$ProjectId/databases/(default)/documents/admins?documentId=$uid"
$docBody = @{
  fields = @{
    email = @{ stringValue = $Email }
    role  = @{ stringValue = $Role }
  }
} | ConvertTo-Json -Depth 5

$headers = @{ Authorization = "Bearer $idToken" }
try {
  Invoke-RestMethod -Uri $firestoreUrl -Method Post -Headers $headers -ContentType "application/json" -Body $docBody | Out-Null
} catch {
  Write-Host "Admin doc may already exist (OK if re-running)."
}

Write-Host ""
Write-Host "SUCCESS - Admin account ready:"
Write-Host "  Email:    $Email"
Write-Host "  Password: $Password"
Write-Host "  Role:     $Role"
Write-Host "  UID:      $uid"
