<#
.SYNOPSIS
    Reads a git project and combines all code into a single text file for AI context.
.DESCRIPTION
    1. Respects .gitignore (via git ls-files).
    2. Skips binary files (images, exe, etc).
    3. formats output with file paths so the AI understands structure.
#>

param(
    [Parameter(Mandatory = $true)]
    [string]$SourcePath,

    [Parameter(Mandatory = $false)]
    [string]$OutputFile = ".\FullProjectContext.txt"
)

$ErrorActionPreference = "Stop"

# --- 1. Setup ---
if (-not (Get-Command "git" -ErrorAction SilentlyContinue)) {
    Write-Error "Git is required to parse .gitignore files correctly."
    return
}

$absSource = Convert-Path $SourcePath
$absOut = [System.IO.Path]::GetFullPath($OutputFile)
$binaryExtensions = @(".png", ".jpg", ".jpeg", ".gif", ".ico", ".pdf", ".exe", ".dll", ".bin", ".zip", ".tar", ".gz", ".mp4", ".mp3")

Write-Host "Scanning: $absSource"

# --- 2. Get File List via Git ---
try {
    # -c (cached/tracked), -o (others/untracked), --exclude-standard (apply .gitignore)
    $gitOutput = git -C "$absSource" ls-files -c -o --exclude-standard -z
    if (-not $gitOutput) { Write-Warning "No files found."; return }
    $fileList = $gitOutput -split "`0" | Where-Object { $_ -ne "" }
}
catch {
    Write-Error "Failed to run git. Is '$absSource' a git repository or folder?"
    return
}

# --- 3. Create the Context File ---
$sb = [System.Text.StringBuilder]::new()
$count = 0

foreach ($relPath in $fileList) {
    $fullPath = Join-Path $absSource $relPath
    $ext = [System.IO.Path]::GetExtension($fullPath).ToLower()

    # Skip known binary files or the output file itself
    if ($binaryExtensions -contains $ext) { continue }
    if ($fullPath -eq $absOut) { continue }
    # Skip lock files (optional, usually junk for AI)
    if ($ext -eq ".lock" -or $relPath -like "*-lock.json") { continue }

    $count++
    Write-Host "Processing: $relPath"

    try {
        # Read file content
        $content = Get-Content -LiteralPath $fullPath -Raw -ErrorAction SilentlyContinue
        
        # --- FORMATTING FOR AI ---
        # We use a clear delimiter so the AI knows where files start/end
        $sb.AppendLine("================================================================================") | Out-Null
        $sb.AppendLine("FILE PATH: $relPath")
        $sb.AppendLine("================================================================================") | Out-Null
        $sb.AppendLine($content) | Out-Null
        $sb.AppendLine("") | Out-Null # Extra newline for spacing
    }
    catch {
        Write-Warning "Could not read $relPath. Skipping."
    }
}

# --- 4. Write to Disk ---
Set-Content -Path $absOut -Value $sb.ToString() -Encoding UTF8
Write-Host "--------------------------------------------------"
Write-Host "Done! Processed $count files."
Write-Host "Context file created at: $absOut" -ForegroundColor Green