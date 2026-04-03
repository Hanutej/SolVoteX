# SolVoteX - Push to GitHub Script
# Run this script in PowerShell from the SolVoteX folder

$ErrorActionPreference = "Stop"

$USERNAME = "Hanutej"
$REPO_NAME = "SolVoteX"
$EMAIL = "siddeshkunapareddy@gmail.com"

Write-Host "=== SolVoteX GitHub Push Script ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "Please generate a new token at: https://github.com/settings/tokens" -ForegroundColor Yellow
Write-Host "Make sure to check the 'repo' scope." -ForegroundColor Yellow
Write-Host ""
$TOKEN = Read-Host -Prompt "Paste your GitHub Personal Access Token here" -AsSecureString
$TOKEN = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($TOKEN))

# Step 1: Remove old broken .git if it exists
if (Test-Path ".git") {
    Write-Host "Removing existing .git directory..." -ForegroundColor Yellow
    Remove-Item -Recurse -Force ".git"
}

# Step 2: Initialize fresh git repo
Write-Host "Initializing git repository..." -ForegroundColor Green
git init -b main
git config user.email $EMAIL
git config user.name "Hanutej"

# Step 3: Create .gitignore if not present
if (-not (Test-Path ".gitignore")) {
    @"
node_modules/
backend/node_modules/
.next/
out/
backend/dist/
.env
.env.local
.env.production
backend/.env
backend/uploads/
.vscode/
.idea/
.DS_Store
Thumbs.db
npm-debug.log*
"@ | Out-File -FilePath ".gitignore" -Encoding utf8
}

# Step 4: Stage and commit all files
Write-Host "Staging files..." -ForegroundColor Green
git add -A
git commit -m "Initial commit: SolVoteX - Solana-based voting platform"

# Step 5: Create GitHub repository via API
Write-Host "Creating GitHub repository '$REPO_NAME'..." -ForegroundColor Green
$headers = @{
    "Authorization" = "token $TOKEN"
    "Accept" = "application/vnd.github.v3+json"
    "Content-Type" = "application/json"
}
$body = @{
    name = $REPO_NAME
    description = "Solana-based decentralized voting platform"
    private = $false
    auto_init = $false
} | ConvertTo-Json

try {
    $response = Invoke-RestMethod -Uri "https://api.github.com/user/repos" -Method POST -Headers $headers -Body $body
    Write-Host "Repository created: $($response.html_url)" -ForegroundColor Green
} catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    if ($statusCode -eq 422) {
        Write-Host "Repository '$REPO_NAME' already exists on GitHub, continuing..." -ForegroundColor Yellow
    } else {
        Write-Host "Error creating repo: $_" -ForegroundColor Red
        exit 1
    }
}

# Step 6: Set remote and push
Write-Host "Setting remote origin..." -ForegroundColor Green
$remoteUrl = "https://$TOKEN@github.com/$USERNAME/$REPO_NAME.git"
git remote add origin $remoteUrl
git branch -M main

Write-Host "Pushing to GitHub..." -ForegroundColor Green
git push -u origin main

Write-Host ""
Write-Host "SUCCESS! Your project is now on GitHub:" -ForegroundColor Cyan
Write-Host "https://github.com/$USERNAME/$REPO_NAME" -ForegroundColor Cyan
Write-Host ""
Write-Host "NOTE: For security, consider removing this script after use," -ForegroundColor Yellow
Write-Host "or regenerating your GitHub token." -ForegroundColor Yellow
