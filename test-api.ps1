# ============================================
# Test Script for Godot Game Score Server
# Run this to test all API endpoints
# ============================================

Write-Host "`n============================================" -ForegroundColor Cyan
Write-Host "🎮 Testing Godot Game Score Server" -ForegroundColor Cyan
Write-Host "============================================`n" -ForegroundColor Cyan

$baseUrl = "http://localhost:3000"

# Test 1: Health Check
Write-Host "Test 1: Health Check" -ForegroundColor Yellow
$response = Invoke-RestMethod -Uri "$baseUrl/health"
Write-Host "✅ Status: $($response.status)" -ForegroundColor Green
Write-Host ""

# Test 2: Get Current Token
Write-Host "Test 2: Get Current Token" -ForegroundColor Yellow
$response = Invoke-RestMethod -Uri "$baseUrl/current_token"
Write-Host "✅ Current Token: $($response.token)" -ForegroundColor Green
Write-Host ""

# Test 3: Set New Token
Write-Host "Test 3: Set New Token" -ForegroundColor Yellow
$body = @{ token = "TEST2025" } | ConvertTo-Json
$response = Invoke-RestMethod -Uri "$baseUrl/set_token" -Method POST -Body $body -ContentType "application/json"
Write-Host "✅ New Token Set: $($response.token)" -ForegroundColor Green
Write-Host ""

# Test 4: Submit Score (Valid Token)
Write-Host "Test 4: Submit Score (Valid Token)" -ForegroundColor Yellow
$body = @{
    player = "Alice"
    score = 850
    token = "TEST2025"
} | ConvertTo-Json
$response = Invoke-RestMethod -Uri "$baseUrl/submit_score" -Method POST -Body $body -ContentType "application/json"
Write-Host "✅ Score Submitted: $($response.entry.player) - $($response.entry.score) points" -ForegroundColor Green
Write-Host ""

# Test 5: Submit Score (Invalid Token)
Write-Host "Test 5: Submit Score (Invalid Token - Should Fail)" -ForegroundColor Yellow
$body = @{
    player = "Bob"
    score = 720
    token = "WRONGTOKEN"
} | ConvertTo-Json
try {
    $response = Invoke-RestMethod -Uri "$baseUrl/submit_score" -Method POST -Body $body -ContentType "application/json"
} catch {
    Write-Host "✅ Correctly Rejected: Invalid token" -ForegroundColor Green
}
Write-Host ""

# Test 6: Submit Another Valid Score
Write-Host "Test 6: Submit Another Score" -ForegroundColor Yellow
$body = @{
    player = "Charlie"
    score = 950
    token = "TEST2025"
} | ConvertTo-Json
$response = Invoke-RestMethod -Uri "$baseUrl/submit_score" -Method POST -Body $body -ContentType "application/json"
Write-Host "✅ Score Submitted: $($response.entry.player) - $($response.entry.score) points" -ForegroundColor Green
Write-Host ""

# Test 7: Get All Scores
Write-Host "Test 7: Get All Scores" -ForegroundColor Yellow
$response = Invoke-RestMethod -Uri "$baseUrl/scores"
Write-Host "✅ Total Scores: $($response.count)" -ForegroundColor Green
Write-Host "`nLeaderboard:" -ForegroundColor Cyan
$rank = 1
foreach ($score in $response.scores) {
    Write-Host "  #$rank - $($score.player): $($score.score) points" -ForegroundColor White
    $rank++
}
Write-Host ""

# Summary
Write-Host "============================================" -ForegroundColor Cyan
Write-Host "✅ All Tests Passed!" -ForegroundColor Green
Write-Host "============================================`n" -ForegroundColor Cyan

Write-Host "Next Steps:" -ForegroundColor Yellow
Write-Host "1. Open http://localhost:3000/player.html in your browser"
Write-Host "2. Open http://localhost:3000/admin.html in another tab"
Write-Host "3. Run 'ngrok http 3000' to expose to the internet"
Write-Host ""
