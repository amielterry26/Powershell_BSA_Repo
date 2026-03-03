# new_user_provision.ps1
# Provision user in Entra ID with license, group, MFA registration, and mailbox

# Import variables
. ./global_vars.ps1

# Input user info
$FirstName = "Jordan"
$LastName = "Lee"
$UserPrincipalName = "$FirstName.$LastName@$Domain"
$PasswordProfile = New-Object -TypeName Microsoft.Open.AzureAD.Model.PasswordProfile
$PasswordProfile.Password = "SecureP@ss123!"

# Create user
New-AzureADUser -DisplayName "$FirstName $LastName" `
    -PasswordProfile $PasswordProfile `
    -UserPrincipalName $UserPrincipalName `
    -AccountEnabled $true `
    -MailNickname "$FirstName$LastName" `
    -GivenName $FirstName `
    -Surname $LastName

# Add to groups
Add-AzureADGroupMember -ObjectId $StandardUserGroup -RefObjectId (Get-AzureADUser -ObjectId $UserPrincipalName).ObjectId

# Assign license
Set-MsolUserLicense -UserPrincipalName $UserPrincipalName -AddLicenses $O365License

# Prompt MFA registration
Set-MsolUser -UserPrincipalName $UserPrincipalName -StrongAuthenticationRequirements @(@{RelyingParty="*"; State="Enabled"})