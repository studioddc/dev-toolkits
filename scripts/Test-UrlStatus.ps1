<#
.SYNOPSIS
    Validates HTTP status codes for a list of URLs.

.DESCRIPTION
    Reads a list of URLs (one per line, from a plain text file) and requests
    each one, reporting the final HTTP status code, the number of redirect
    hops followed, and the response time. Useful for quick Technical SEO
    checks such as confirming that key pages return HTTP 200, that legacy
    URLs redirect correctly, and that no unexpected 4xx or 5xx responses
    exist across a URL list exported from a crawler or a sitemap.

.PARAMETER InputFile
    Path to a plain text file containing one URL per line. Lines starting
    with "#" are treated as comments and skipped.

.PARAMETER TimeoutSeconds
    Request timeout in seconds. Defaults to 15.

.EXAMPLE
    ./Test-UrlStatus.ps1 -InputFile ../docs/examples/urls.txt

.NOTES
    Requires PowerShell 7+ (pwsh) for reliable cross-platform behaviour.
    No external services or paid APIs are used.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$InputFile,

    [int]$TimeoutSeconds = 15
)

# VALIDATE INPUT FILE EXISTS
if (-not (Test-Path -Path $InputFile)) {
    Write-Error "Input file not found: $InputFile"
    exit 1
}

$urls = @(Get-Content -Path $InputFile |
    Where-Object { $_.Trim() -ne '' -and -not $_.Trim().StartsWith('#') })

if ($urls.Count -eq 0) {
    Write-Warning "No URLs found in $InputFile."
    exit 0
}

$results = foreach ($url in $urls) {
    $url = $url.Trim()
    $stopwatch = [System.Diagnostics.Stopwatch]::StartNew()

    try {
        $response = Invoke-WebRequest -Uri $url `
            -MaximumRedirection 10 `
            -TimeoutSec $TimeoutSeconds `
            -UseBasicParsing `
            -ErrorAction Stop

        $stopwatch.Stop()

        [PSCustomObject]@{
            Url            = $url
            StatusCode     = [int]$response.StatusCode
            FinalUrl       = $response.BaseResponse.ResponseUri
            ElapsedMs      = $stopwatch.ElapsedMilliseconds
            Result         = 'OK'
        }
    }
    catch {
        $stopwatch.Stop()
        $statusCode = $null

        if ($_.Exception.Response) {
            $statusCode = [int]$_.Exception.Response.StatusCode
        }

        [PSCustomObject]@{
            Url            = $url
            StatusCode     = $statusCode
            FinalUrl       = $null
            ElapsedMs      = $stopwatch.ElapsedMilliseconds
            Result         = "ERROR: $($_.Exception.Message)"
        }
    }
}

$results | Format-Table -AutoSize

$failures = @($results | Where-Object { -not $_.StatusCode -or $_.StatusCode -ge 400 })

if ($failures.Count -gt 0) {
    Write-Host ""
    Write-Warning "$($failures.Count) URL(s) returned an error status or failed to resolve."
    exit 2
}

Write-Host ""
Write-Host "All URLs returned a successful status code." -ForegroundColor Green
