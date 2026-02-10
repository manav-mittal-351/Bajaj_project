
$baseUrl = "http://localhost:3000"
$email = "manav1317.be23@chitkarauniversity.edu.in"

function Test-Endpoint {
    param (
        [string]$Method,
        [string]$Uri,
        [hashtable]$Body,
        [string]$TestName
    )

    Write-Host "Running Test: $TestName" -ForegroundColor Cyan
    try {
        if ($Method -eq "GET") {
            $response = Invoke-RestMethod -Method Get -Uri "$baseUrl$Uri" -ErrorAction Stop
        } else {
            $jsonBody = $Body | ConvertTo-Json -Depth 5
            $response = Invoke-RestMethod -Method Post -Uri "$baseUrl$Uri" -Body $jsonBody -ContentType "application/json" -ErrorAction Stop
        }

        Write-Host "Response:" -ForegroundColor Gray
        $response | ConvertTo-Json -Depth 5 | Write-Host

        if ($response.is_success -eq $true) {
            Write-Host "[PASS] is_success is true" -ForegroundColor Green
        } else {
            Write-Host "[FAIL] is_success is false" -ForegroundColor Red
        }

        if ($response.official_email -eq $email) {
            Write-Host "[PASS] Email matches" -ForegroundColor Green
        } else {
            Write-Host "[FAIL] Email mismatch: $($response.official_email)" -ForegroundColor Red
        }
    } catch {
        Write-Host "[ERROR] Request failed: $_" -ForegroundColor Red
        if ($_.Exception.Response) {
             $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
             $errBody = $reader.ReadToEnd()
             Write-Host "Error Body: $errBody" -ForegroundColor Yellow
        }
    }
    Write-Host "--------------------------------------------------"
}

# 1. GET /health
Test-Endpoint -Method "GET" -Uri "/health" -TestName "GET /health"

# 2. Fibonacci
Test-Endpoint -Method "POST" -Uri "/bfhl" -Body @{ fibonacci = 7 } -TestName "Fibonacci (7)"

# 3. Prime
Test-Endpoint -Method "POST" -Uri "/bfhl" -Body @{ prime = @(2, 4, 7, 9, 11) } -TestName "Prime Filter"

# 4. LCM
Test-Endpoint -Method "POST" -Uri "/bfhl" -Body @{ lcm = @(12, 18, 24) } -TestName "LCM"

# 5. HCF
Test-Endpoint -Method "POST" -Uri "/bfhl" -Body @{ hcf = @(24, 36, 60) } -TestName "HCF"

# 6. AI
Test-Endpoint -Method "POST" -Uri "/bfhl" -Body @{ AI = "What is the capital city of Maharashtra?" } -TestName "AI Question"

# 7. Error: Invalid Key
Write-Host "Running Test: Error - Invalid Key" -ForegroundColor Cyan
try {
    Invoke-RestMethod -Method Post -Uri "$baseUrl/bfhl" -Body (@{ invalid = "data" } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    Write-Host "[FAIL] Should have failed with 400" -ForegroundColor Red
} catch {
    Write-Host "[PASS] Properly failed with error" -ForegroundColor Green
    # $_.Exception.Response.StatusCode
}
Write-Host "--------------------------------------------------"

# 8. Error: Multiple Keys
Write-Host "Running Test: Error - Multiple Keys" -ForegroundColor Cyan
try {
    Invoke-RestMethod -Method Post -Uri "$baseUrl/bfhl" -Body (@{ fibonacci = 7; prime = @(2) } | ConvertTo-Json) -ContentType "application/json" -ErrorAction Stop
    Write-Host "[FAIL] Should have failed with 400" -ForegroundColor Red
} catch {
    Write-Host "[PASS] Properly failed with error" -ForegroundColor Green
}
Write-Host "--------------------------------------------------"
