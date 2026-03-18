param()

Write-Host "Starting file size-based renaming process..."

for ($i=21; $i -le 26; $i++) {
    $dir = "d:\mihrab_al_baqarah\assets\part_$i"
    if (Test-Path $dir) {
        # Sort by file size so the smaller file (Quran) comes first, and the larger (Tafseer) comes second
        $files = Get-ChildItem -Path $dir -Filter "*.mp3" | Sort-Object Length
        if ($files.Count -eq 2) {
            
            $quranFile = $files[0]
            $tafseerFile = $files[1]
            
            # Don't rename if they are already named correctly
            if ($quranFile.Name -ne "quran_$i.mp3") {
                Rename-Item -Path $quranFile.FullName -NewName "quran_$i.mp3" -Force
                Write-Host "Renamed $($quranFile.Name) to quran_$i.mp3"
            }
            if ($tafseerFile.Name -ne "tafseer_$i.mp3") {
                Rename-Item -Path $tafseerFile.FullName -NewName "tafseer_$i.mp3" -Force
                Write-Host "Renamed $($tafseerFile.Name) to tafseer_$i.mp3"
            }
        } else {
            Write-Host "Folder part_$i does not have exactly 2 mp3 files."
        }
    }
}

Write-Host "Renaming completed."
