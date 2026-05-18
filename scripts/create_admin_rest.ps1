# Creates admin@mail.com via Firebase Auth REST + Firestore REST (bootstrap rules required).
$ErrorActionPreference = "Stop"
$ProjectId = "nfc-attendance-4066f"
$ApiKey = "AIzaSyBOuzhNyrpe9tyXrDq0QZ-5BCZrjD2WT_M"
$Email = "admin@mail.com"
$Password = "admin1234"
$Role = "admin"

Write-Host "Creating Firebase Auth user..."
$signUpBody = @{ email = $Email; password = $Password; returnSecureToken = $true } | ConvertTo-Json
$signUpUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signUp?key=$ApiKey"

try {
  $auth = Invoke-RestMethod -Uri $signUpUrl -Method Post -ContentType "application/json" -Body $signUpBody
} catch {
  $err = $_.ErrorDetails.Message | ConvertFrom-Json
  if ($err.error.message -match "EMAIL_EXISTS") {
    Write-Host "User exists — signing in..."
    $signInBody = @{ email = $Email; password = $Password; returnSecureToken = $true } | ConvertTo-Json
    $signInUrl = "https://identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=$ApiKey"
    try {
      $auth = Invoke-RestMethod -Uri $signInUrl -Method Post -ContentType "application/json" -Body $signInBody
    } catch {
      Write-Host "Sign-in failed. Reset password in Firebase Console or use service account script."
      throw
    }
  } else {
    throw
  }
}

$uid = $auth.localId
$idToken = $auth.idToken
Write-Host "Auth UID: $uid"

Write-Host "Writing admins/$uid to Firestore..."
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
  Write-Host "Admin document created."
} catch {
  if ($_.Exception.Response.StatusCode -eq 409 -or $_.ErrorDetails.Message -match "ALREADY_EXISTS") {
    Write-Host "Admin document already exists — OK."
  } else {
    throw
  }
}

Write-Host ""
Write-Host "Admin account ready:"
Write-Host "  Email:    $Email"
Write-Host "  Password: $Password"
Write-Host "  Role:     $Role"
Write-Host "  UID:      $uid"
