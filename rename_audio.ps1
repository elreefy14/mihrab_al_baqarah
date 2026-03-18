param()

Write-Host "Starting renaming process..."

for ($i=2; $i -le 20; $i++) {
    $dir = "d:\mihrab_al_baqarah\assets\part_$i"
    if (Test-Path $dir) {
        $files = Get-ChildItem -Path $dir -Filter "*.mp3"
        foreach ($file in $files) {
            # Extract name to match
            if ($file.Name -match "تفسير") {
                Rename-Item -Path $file.FullName -NewName "tafseer_$i.mp3" -ErrorAction SilentlyContinue
                Write-Host "Renamed $($file.Name) to tafseer_$i.mp3"
            }
            elseif ($file.Name -match "سورة") {
                Rename-Item -Path $file.FullName -NewName "quran_$i.mp3" -ErrorAction SilentlyContinue
                Write-Host "Renamed $($file.Name) to quran_$i.mp3"
            }
        }
    }
}

Write-Host "Renaming completed."
