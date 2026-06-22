# Creates an exam with scheduleStatus ACTIVE (now -> +2 hours)
# Run: powershell -ExecutionPolicy Bypass -File tools/create_active_exam.ps1

$baseUrl = "https://nce-backend.aa-labs.tech"
$courseId = 8

function Invoke-Api {
    param([string]$Method, [string]$Path, [object]$Body, [string]$Token)
    $headers = @{ "Content-Type" = "application/json" }
    if ($Token) { $headers["Authorization"] = "Bearer $Token" }
    $params = @{ Uri = "$baseUrl$Path"; Method = $Method; Headers = $headers; TimeoutSec = 60 }
    if ($Body) { $params["Body"] = ($Body | ConvertTo-Json -Compress) }
    return Invoke-RestMethod @params
}

Write-Host "Logging in as Dean..." -ForegroundColor Cyan
$deanToken = (Invoke-Api -Method POST -Path "/auth/login" -Body @{
    nationalId = "50101010101"; password = "dean123"; role = "Dean"
}).data.token

$start = (Get-Date).ToUniversalTime().AddMinutes(-5).ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
$end   = (Get-Date).ToUniversalTime().AddHours(2).ToString("yyyy-MM-ddTHH:mm:ss.fffZ")

Write-Host "Creating exam ($start -> $end)..." -ForegroundColor Cyan
$exam = (Invoke-Api -Method POST -Path "/exam/create" -Token $deanToken -Body @{
    title          = "Live Test Exam"
    duration       = 60
    type           = "MIDTERM"
    courseId       = $courseId
    scheduledStart = $start
    scheduledEnd   = $end
}).data

Write-Host "Exam id=$($exam.id) status=$($exam.scheduleStatus)" -ForegroundColor Green

$questions = @(
    @{
        text = "What does CPU stand for?"
        correctAnswer = "Central Processing Unit"
        options = @("Central Processing Unit","Central Program Utility","Computer Processing Unit","Core Processing Unit")
    },
    @{
        text = "What does RAM stand for?"
        correctAnswer = "Random Access Memory"
        options = @("Random Access Memory","Read Access Memory","Run Access Module","Rapid Application Memory")
    },
    @{
        text = "What is 2 + 2?"
        correctAnswer = "4"
        options = @("4","5","22","3")
    }
)
foreach ($q in $questions) {
    Invoke-Api -Method POST -Path "/exam/$($exam.id)/question" -Token $deanToken -Body $q | Out-Null
    Write-Host "  + $($q.text)"
}

Write-Host "`nDone. Login as Student (30101010101 / student123) and hot-restart the app." -ForegroundColor Yellow
Write-Host "New exam id: $($exam.id)" -ForegroundColor Yellow
