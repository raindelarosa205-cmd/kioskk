Add-Type -AssemblyName System.Speech

try {
    $recognizer = New-Object System.Speech.Recognition.SpeechRecognitionEngine
    $recognizer.SetInputToDefaultAudioDevice()
    
    $choices = New-Object System.Speech.Recognition.Choices
    
    # ===== SCHEDULE =====
    $choices.Add("BSIT three one")
    $choices.Add("BSIT three two")
    $choices.Add("BSIT two one")
    $choices.Add("BSIT two two")
    $choices.Add("BSIT one one")
    $choices.Add("BSIT one two")
    $choices.Add("BSCS three one")
    $choices.Add("BSCS three two")
    $choices.Add("BSCS two one")
    $choices.Add("BSCS two two")
    $choices.Add("BSCS one one")
    $choices.Add("BSCS one two")
    $choices.Add("BSECED three")
    $choices.Add("BSECED two")
    $choices.Add("BSECED one")
    $choices.Add("schedule")
    
    # ===== LOCATION =====
    $choices.Add("classroom one")
    $choices.Add("classroom two")
    $choices.Add("classroom three")
    $choices.Add("classroom four")
    $choices.Add("classroom five")
    $choices.Add("classroom six")
    $choices.Add("MAC lab")
    $choices.Add("location")
    
    # ===== EVENTS =====
    $choices.Add("events")
    
    # ===== ABOUT =====
    $choices.Add("about")
    $choices.Add("dean of administrator")
    $choices.Add("dean administrator")
    $choices.Add("dean of BSIT")
    $choices.Add("dean BSIT")
    $choices.Add("dean of BSCS")
    $choices.Add("vision mission")
    $choices.Add("vision and mission")
    $choices.Add("core values")
    
    # ===== NAVIGATION =====
    $choices.Add("back")
    $choices.Add("exit")
    
    $grammarBuilder = New-Object System.Speech.Recognition.GrammarBuilder($choices)
    $grammar = New-Object System.Speech.Recognition.Grammar($grammarBuilder)
    $recognizer.LoadGrammar($grammar)
    
    $recognizer.InitialSilenceTimeout = [System.TimeSpan]::FromSeconds(5)
    
    Write-Output "READY"
    [Console]::Out.Flush()
    
    while ($true) {
        try {
            $result = $recognizer.Recognize([System.TimeSpan]::FromSeconds(10))
            
            if ($result -and $result.Text) {
                $text = $result.Text.Trim()
                $confidence = [math]::Round($result.Confidence * 100, 0)
                Write-Output "$text|$confidence"
                [Console]::Out.Flush()
            }
        } catch {}
    }
} catch {
    Write-Output "FATAL: $($_.Exception.Message)"
    [Console]::Out.Flush()
} finally {
    if ($recognizer) { $recognizer.Dispose() }
}
