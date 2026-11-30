Remove-Item .\destiny2-tracker.opk, .\destiny2-tracker.zip -ErrorAction Ignore
Write-Output "Compressing new version into archive, please hold on"
$destination = Join-Path $PWD "destiny2-tracker.opk"
$sourceList = Get-Content ".\package-source.lst"

$exclude = @('node_modules', 'src')

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

if (Test-Path $destination) {
    Remove-Item $destination -Force
}

$zip = [System.IO.Compression.ZipFile]::Open(
    $destination,
    [System.IO.Compression.ZipArchiveMode]::Create
)

try {
    foreach ($pattern in $sourceList) {
        if ([string]::IsNullOrWhiteSpace($pattern)) {
            continue
        }

        foreach ($item in (Get-Item $pattern)) {
            $files = if ($item.PSIsContainer) {
                Get-ChildItem $item.FullName -File -Recurse
            }
            else {
                $item
            }

            foreach ($file in $files) {
                $relativePath = $file.FullName.Substring($PWD.Path.Length).TrimStart('\')

                if ($relativePath -split '[\\/]' | Where-Object { $_ -in $exclude }) {
                    continue
                }

                [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                    $zip,
                    $file.FullName,
                    $relativePath.Replace('\', '/'),
                    [System.IO.Compression.CompressionLevel]::Optimal
                ) | Out-Null
            }
        }
    }
}
finally {
    $zip.Dispose()
}
Write-Output "New OPK generated"