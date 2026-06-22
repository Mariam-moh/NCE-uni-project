$baseUrl = "https://nce-backend.aa-labs.tech"

# Seed credentials from NCE_Backend_Production Postman collection
$accounts = @(
    @{ role = "Student"; nationalId = "30101010101"; password = "student123"; name = "Sara Mahmoud" },
    @{ role = "Student"; nationalId = "30101010102"; password = "student123"; name = "Omar Khaled" },
    @{ role = "Student"; nationalId = "30101010103"; password = "student123"; name = "Nour Ibrahim" },
    @{ role = "Monitor"; nationalId = "40101010101"; password = "monitor123"; name = "Monitor" },
    @{ role = "Dean";    nationalId = "50101010101"; password = "dean123";    name = "Dean" }
)

function Invoke-Api {
    param(
        [string]$Method = "GET",
        [string]$Path,
        [object]$Body = $null,
        [string]$Token = $null
    )

    $headers = @{ "Content-Type" = "application/json" }
    if ($Token) { $headers["Authorization"] = "Bearer $Token" }

    $params = @{
        Uri        = "$baseUrl$Path"
        Method     = $Method
        Headers    = $headers
        TimeoutSec = 45
    }
    if ($Body) { $params["Body"] = ($Body | ConvertTo-Json -Compress) }

    return Invoke-RestMethod @params
}

Write-Host "=== Health ===" -ForegroundColor Cyan
$health = Invoke-Api -Path "/health"
$health | ConvertTo-Json

$results = [ordered]@{
    fetchedAt   = (Get-Date).ToString("o")
    baseUrl     = $baseUrl
    credentials = $accounts
    logins      = @()
    data        = @{}
}

foreach ($acc in $accounts) {
    Write-Host "`n=== Login $($acc.role) / $($acc.nationalId) ===" -ForegroundColor Cyan
    try {
        $login = Invoke-Api -Method POST -Path "/auth/login" -Body @{
            nationalId = $acc.nationalId
            password   = $acc.password
            role       = $acc.role
        }

        $token = $login.data.token
        $user  = $login.data.user
        Write-Host "OK: $($user.name) (id=$($user.id), role=$($user.role))" -ForegroundColor Green

        $entry = [ordered]@{
            account = $acc
            user    = $user
            token   = $token
        }
        $results.logins += $entry

        # Store first successful token per role for data fetch
        $key = $acc.role.ToLower()
        if (-not $results.data.Contains($key)) {
            switch ($acc.role) {
                "Student" {
                    $results.data[$key] = [ordered]@{
                        profile   = (Invoke-Api -Path "/auth/me" -Token $token).data
                        myCourses = (Invoke-Api -Path "/courses/my" -Token $token).data
                        exams     = (Invoke-Api -Path "/exam/all" -Token $token).data
                    }
                }
                "Monitor" {
                    $results.data[$key] = [ordered]@{
                        profile         = (Invoke-Api -Path "/auth/me" -Token $token).data
                        activeSessions  = (Invoke-Api -Path "/monitor/active-sessions" -Token $token).data
                        courses         = (Invoke-Api -Path "/courses" -Token $token).data
                        exams           = (Invoke-Api -Path "/exam/all" -Token $token).data
                        cheatingMethods = (Invoke-Api -Path "/monitor/cheating-methods" -Token $token).data
                    }
                }
                "Dean" {
                    $results.data[$key] = [ordered]@{
                        profile = (Invoke-Api -Path "/auth/me" -Token $token).data
                        courses = (Invoke-Api -Path "/courses" -Token $token).data
                        exams   = (Invoke-Api -Path "/exam/all" -Token $token).data
                    }
                }
            }
        }
    } catch {
        Write-Host "FAILED: $($_.Exception.Message)" -ForegroundColor Red
        if ($_.ErrorDetails.Message) { Write-Host $_.ErrorDetails.Message }
    }
}

# Fetch course exams and reports if we have IDs
if ($results.data.dean -and $results.data.dean.courses.Count -gt 0) {
    $courseId = $results.data.dean.courses[0].id
    $deanToken = ($results.logins | Where-Object { $_.account.role -eq "Dean" })[0].token
    $monitorToken = ($results.logins | Where-Object { $_.account.role -eq "Monitor" })[0].token

    $results.data.courseId = $courseId
    $results.data.courseExams = (Invoke-Api -Path "/courses/$courseId/exams" -Token $deanToken).data

    if ($results.data.courseExams.Count -gt 0) {
        $examId = $results.data.courseExams[0].id
        $results.data.examId = $examId
        $results.data.examReport = (Invoke-Api -Path "/monitor/exam-report/$examId" -Token $monitorToken).data
        $results.data.studentsReport = (Invoke-Api -Path "/monitor/exam-report/$examId/students" -Token $monitorToken).data
        $results.data.violationsFeed = (Invoke-Api -Path "/monitor/exam-report/$examId/violations" -Token $monitorToken).data
        $results.data.aggregatedReport = (Invoke-Api -Path "/monitor/exam-report/$examId/report" -Token $monitorToken).data
    }
}

$outFile = Join-Path $PSScriptRoot "backend_test_data.json"
$results | ConvertTo-Json -Depth 20 | Set-Content -Path $outFile -Encoding UTF8
Write-Host "`nSaved to $outFile" -ForegroundColor Yellow
