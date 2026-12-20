# Seeds the demo authorities with the fake users from users.json and one
# relying client per authority. Requires the demo stack to be running.
#
#   docker compose up --build
#   powershell -ExecutionPolicy Bypass -File seed/seed.ps1

$ErrorActionPreference = 'Stop'

$authorities = @{
    'idm:s1.demo' = @{ base = 'http://127.0.0.1:8082'; admin = 'demo-admin-corp' }
    'idm:s2.demo' = @{ base = 'http://127.0.0.1:8083'; admin = 'demo-admin-partner' }
    'idm:s3.demo' = @{ base = 'http://127.0.0.1:8084'; admin = 'demo-admin-lab' }
}

function Invoke-Admin {
    param($Authority, $Method, $Path, $Body)
    $headers = @{ 'X-Admin-Token' = $Authority.admin }
    $params = @{
        Method      = $Method
        Uri         = "$($Authority.base)$Path"
        Headers     = $headers
        ContentType = 'application/json'
    }
    if ($Body) { $params['Body'] = ($Body | ConvertTo-Json -Depth 5 -Compress) }
    return Invoke-RestMethod @params
}

$data = Get-Content (Join-Path $PSScriptRoot 'users.json') -Raw | ConvertFrom-Json

foreach ($user in $data.users) {
    $authority = $authorities[$user.home]
    if (-not $authority) { throw "unknown home $($user.home)" }
    $password = if ($user.password) { $user.password } else { 'demo-only-not-a-secret' }
    $body = @{
        username     = $user.username
        password     = $password
        display_name = $user.display_name
        email        = if ($user.email) { $user.email } else { '' }
    }
    try {
        $created = Invoke-Admin $authority 'Post' '/admin/v1/users' $body
        Write-Output "user  $($created.fqid)  ($($user.home))"
    } catch {
        Write-Output "user  $($user.username)@$($user.home)  already exists or failed: $($_.Exception.Message)"
    }
}

foreach ($name in $authorities.Keys) {
    $authority = $authorities[$name]
    $body = @{
        client_id     = 'demo-shop'
        name          = 'Demo shop'
        redirect_uris = @('http://localhost:9000/callback')
        scopes        = @('openid', 'profile', 'email')
        require_mfa   = $false
    }
    try {
        $client = Invoke-Admin $authority 'Post' '/admin/v1/clients' $body
        Write-Output "client demo-shop ($name): secret $($client.client_secret)"
    } catch {
        Write-Output "client demo-shop ($name) already exists or failed: $($_.Exception.Message)"
    }
}

Write-Output ''
Write-Output 'Demo users (fake credentials):'
Write-Output '  admin@idm:s1.demo / demo-only-not-a-secret'
Write-Output '  alice@idm:s1.demo / demo-only-not-a-secret'
Write-Output '  alice@idm:s2.demo / demo-only-not-a-secret'
Write-Output '  carol@idm:s3.demo / demo-only-not-a-secret'
