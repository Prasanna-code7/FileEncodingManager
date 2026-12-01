param(
    [string]$Folder,
    [string]$Filter,
    [int]$IncludeSubFolders
)

$OutputFile = Join-Path $PSScriptRoot "scan_results.csv"

if (Test-Path $OutputFile)
{
    Remove-Item $OutputFile -Force
}

$Patterns = $Filter.Split(";") |
            ForEach-Object { $_.Trim() } |
            Where-Object { $_ -ne "" }

$Results = @()

foreach($Pattern in $Patterns)
{
    if($IncludeSubFolders -eq 1)
    {
        $Files = Get-ChildItem `
            -Path $Folder `
            -Filter $Pattern `
            -File `
            -Recurse `
            -ErrorAction SilentlyContinue
    }
    else
    {
        $Files = Get-ChildItem `
            -Path $Folder `
            -Filter $Pattern `
            -File `
            -ErrorAction SilentlyContinue
    }

    foreach($File in $Files)
    {
        try
        {
            $Bytes = [System.IO.File]::ReadAllBytes($File.FullName)

            $Encoding = "ANSI"

            if($Bytes.Length -ge 3)
            {
                if(
                    $Bytes[0] -eq 239 -and
                    $Bytes[1] -eq 187 -and
                    $Bytes[2] -eq 191
                )
                {
                    $Encoding = "UTF8-BOM"
                }
            }

            if($Encoding -eq "ANSI" -and $Bytes.Length -ge 2)
            {
                if(
                    $Bytes[0] -eq 255 -and
                    $Bytes[1] -eq 254
                )
                {
                    $Encoding = "UTF16-LE"
                }
                elseif(
                    $Bytes[0] -eq 254 -and
                    $Bytes[1] -eq 255
                )
                {
                    $Encoding = "UTF16-BE"
                }
            }

            if($Encoding -eq "ANSI")
            {
                try
                {
                    $Text = [System.Text.Encoding]::UTF8.GetString($Bytes)
                    $RoundTrip = [System.Text.Encoding]::UTF8.GetBytes($Text)

                    if($RoundTrip.Length -eq $Bytes.Length)
                    {
                        $Encoding = "UTF8"
                    }
                }
                catch
                {
                }
            }

            $Results += [PSCustomObject]@{
                FileName     = $File.Name
                Encoding     = $Encoding
                SizeKB       = [Math]::Round($File.Length / 1KB,2)
                ModifiedDate = $File.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
                FullPath     = $File.FullName
            }
        }
        catch
        {
            Write-Host "Failed : $($File.FullName)"
        }
    }
}

$Results |
Export-Csv `
    -Path $OutputFile `
    -NoTypeInformation `
    -Encoding UTF8

Write-Host ""
Write-Host "Scan Complete"
Write-Host "Results saved to:"
Write-Host $OutputFile
Write-Host ""

$Results |
Group-Object Encoding |
Sort-Object Name |
Format-Table Name,Count -AutoSize