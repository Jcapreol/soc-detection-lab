# Mangrove Savings & Trust - fictional lab users
# Creates departments (OUs) and employee accounts in mangrove.local

Import-Module ActiveDirectory

$domain = "DC=mangrove,DC=local"
$base   = "OU=Mangrove,$domain"

# Departments
New-ADOrganizationalUnit -Name "Mangrove" -Path $domain -ProtectedFromAccidentalDeletion $false
$departments = "Tellers","Loan Officers","IT","Executives","Service Accounts"
foreach ($d in $departments) {
    New-ADOrganizationalUnit -Name $d -Path $base -ProtectedFromAccidentalDeletion $false
}

# Asks for a password at run time, so it is never saved in GitHub
$password = Read-Host "Enter a default password for lab users" -AsSecureString

$users = @(
    @{First="Maria";  Last="Lopez";  Sam="mlopez";     Dept="Tellers";          Title="Teller"},
    @{First="James";  Last="Carter"; Sam="jcarter";    Dept="Tellers";          Title="Teller"},
    @{First="Aisha";  Last="Brown";  Sam="abrown";     Dept="Tellers";          Title="Teller"},
    @{First="Kevin";  Last="Nguyen"; Sam="knguyen";    Dept="Tellers";          Title="Head Teller"},
    @{First="Daniel"; Last="Reyes";  Sam="dreyes";     Dept="Loan Officers";    Title="Loan Officer"},
    @{First="Emily";  Last="Watson"; Sam="ewatson";    Dept="Loan Officers";    Title="Senior Loan Officer"},
    @{First="Chris";  Last="Patel";  Sam="cpatel";     Dept="IT";               Title="IT Administrator"},
    @{First="Sam";    Last="Rivera"; Sam="srivera";    Dept="IT";               Title="Help Desk Technician"},
    @{First="Linda";  Last="Morgan"; Sam="lmorgan";    Dept="Executives";       Title="Chief Executive Officer"},
    @{First="Robert"; Last="Hayes";  Sam="rhayes";     Dept="Executives";       Title="Chief Financial Officer"},
    @{First="Backup"; Last="Service";Sam="svc_backup"; Dept="Service Accounts"; Title="Backup Service Account"}
)

foreach ($u in $users) {
    New-ADUser -Name "$($u.First) $($u.Last)" `
        -GivenName $u.First -Surname $u.Last `
        -SamAccountName $u.Sam `
        -UserPrincipalName "$($u.Sam)@mangrove.local" `
        -Title $u.Title -Department $u.Dept `
        -Path "OU=$($u.Dept),$base" `
        -AccountPassword $password -Enabled $true
    Write-Host "Created $($u.Sam)"
}

# The IT admin gets domain admin rights, like a real bank IT admin would
Add-ADGroupMember -Identity "Domain Admins" -Members "cpatel"

Write-Host "Done. Mangrove Savings & Trust is staffed."
