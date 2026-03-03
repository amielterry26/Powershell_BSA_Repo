# global_vars.ps1
# Reusable variables for user provisioning and policy scripting

$Domain = "yourcompany.com"
$O365License = "yourcompany:ENTERPRISEPACK"
$StandardUserGroup = "00000000-0000-0000-0000-000000000000" # Replace with real Group ObjectId

# Optional: service account
$AdminAccount = "admin@$Domain"