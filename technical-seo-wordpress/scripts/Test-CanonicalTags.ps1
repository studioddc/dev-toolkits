<#
.SYNOPSIS
    Validates canonical tags for a list of URLs.

.DESCRIPTION
    Fetches each URL and extracts the <link rel="canonical"> tag from the
    HTML head. Flags pages that are missing a canonical tag, pages whose
    canonical points to a different URL than expected, and pages with more
    than one canonical tag declared, which is invalid and can cause
    indexation issues.

.PARAMETER InputFile
    Path to a plain text file containing one URL per line. Lines starting
    with "#" are treated as comments and skipped.

.EXAMPLE
    ./Test-CanonicalTags.ps1 -InputFile ../docs/examples/urls.txt
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$InputFile
)

if (-not (Test-Path -Path $InputFile)) {
    Write-Error "Input file not found: $InputFile"
    exit 1
}

$urls = @(Get-Content -Path $InputFile |
    Where-Object { $_.Trim() -ne '' -and -not $_.Trim().StartsWith('#') })

$results = foreach ($url in $urls) {
    $url = $url.Trim()

    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
        $matches = [regex]::Matches($response.Content, '<link[^>]+rel=["'']canonical["''][^>]*>')

        if ($matches.Count -eq 0) {
            [PSCustomObject]@{
                Url        = $url
                Canonical  = $null
                Status     = 'MISSING'
            }
            continue
        }

        if ($matches.Count -gt 1) {
            [PSCustomObject]@{
                Url        = $url
                Canonical  = ($matches | ForEach-Object { $_.Value }) -join ' | '
                Status     = 'MULTIPLE'
            }
            continue
        }

        $hrefMatch = [regex]::Match($matches[0].Value, 'href=["'']([^"'']+)["'']')
        $canonicalUrl = if ($hrefMatch.Success) { $hrefMatch.Groups[1].Value } else { $null }

        $status = if ($canonicalUrl -eq $url) { 'SELF-REFERENCING' } else { 'POINTS ELSEWHERE' }

        [PSCustomObject]@{
            Url        = $url
            Canonical  = $canonicalUrl
            Status     = $status
        }
    }
    catch {
        [PSCustomObject]@{
            Url        = $url
            Canonical  = $null
            Status     = "ERROR: $($_.Exception.Message)"
        }
    }
}

$results | Format-Table -AutoSize

$issues = @($results | Where-Object { $_.Status -in @('MISSING', 'MULTIPLE') -or $_.Status -like 'ERROR*' })

if ($issues.Count -gt 0) {
    Write-Host ""
    Write-Warning "$($issues.Count) URL(s) require review: missing, duplicated, or unreachable canonical tags."
    exit 2
}

Write-Host ""
Write-Host "All URLs have a valid, single canonical tag." -ForegroundColor Green
