param(
    [string]$TargetEncoding
)

$SelectedFiles = Join-Path $PSScriptRoot "selectedfiles.txt"

if (!(Test-Path $SelectedFiles))
{
    Write-Host "selectedfiles.txt not found."
    exit 1
}

$Files = Get-Content $SelectedFiles | Where-Object { $_.Trim() -ne "" }

if ($Files.Count -eq 0)
{
    Write-Host "No files selected."
    exit 0
}

$Success = 0
$Failed = 0
$Counter = 0

foreach ($File in $Files)
{
    $Counter++

    Write-Progress `
        -Activity "Converting Files" `
        -Status $File `
        -PercentComplete (($Counter / $Files.Count) * 100)

    try
    {
        $Content = [System.IO.File]::ReadAllText($File)

        switch ($TargetEncoding.ToLower())
        {
            "utf8nobom"
            {
                $Encoding = New-Object System.Text.UTF8Encoding($false)
            }

            "utf8bom"
            {
                $Encoding = New-Object System.Text.UTF8Encoding($true)
            }

            "utf16le"
            {
                $Encoding = [System.Text.Encoding]::Unicode
            }

            "utf16be"
            {
                $Encoding = [System.Text.Encoding]::BigEndianUnicode
            }

            "ascii"
            {
                $Encoding = [System.Text.Encoding]::ASCII
            }

            default
            {
                $Encoding = New-Object System.Text.UTF8Encoding($false)
            }
        }

        [System.IO.File]::WriteAllText(
            $File,
            $Content,
            $Encoding
        )

        Write-Host "SUCCESS : $File"

        $Success++
    }
    catch
    {
        Write-Host "FAILED  : $File"
        Write-Host $_.Exception.Message

        $Failed++
    }
}

Write-Progress `
    -Activity "Converting Files" `
    -Completed

Write-Host ""
Write-Host "================================="
Write-Host "Conversion Summary"
Write-Host "================================="
Write-Host "Target Encoding : $TargetEncoding"
Write-Host "Success         : $Success"
Write-Host "Failed          : $Failed"
Write-Host "Total           : $($Files.Count)"
Write-Host "================================="

@"
Success=$Success
Failed=$Failed
Total=$($Files.Count)
TargetEncoding=$TargetEncoding
"@ | Set-Content "$PSScriptRoot\conversion_status.txt"