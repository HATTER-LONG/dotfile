# Replace only managed JSONC values. Keep the spelling, comments and order of other settings.
function Merge-ZedSettingsObject($Current, $Managed, [int]$Depth = 0) {
    $raw = $Current.GetRawText()
    $result = [Text.StringBuilder]::new()
    $seen = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $cursor = 1
    $copied = 0
    foreach ($property in $Current.EnumerateObject()) {
        [void]$seen.Add($property.Name)
        $trivia = $jsonTrivia.Match($raw, $cursor)
        $start = $cursor + $trivia.Length
        $entry = $property.ToString()
        if ($raw.IndexOf($entry, $start, [StringComparison]::Ordinal) -ne $start) {
            throw 'Cannot safely locate a Zed setting in the existing JSONC.'
        }
        $cursor = $start + $entry.Length
        $desired = [Text.Json.JsonElement]::new()
        if (!$Managed.TryGetProperty($property.Name, [ref]$desired)) { continue }

        $old = $property.Value.GetRawText()
        if ($property.Value.ValueKind -eq 'Object' -and $desired.ValueKind -eq 'Object') {
            $new = Merge-ZedSettingsObject $property.Value $desired ($Depth + 1)
        } else {
            $new = $desired.GetRawText()
            $before = [Text.Json.Nodes.JsonNode]::Parse($old, $null, $jsonOptions)
            $after = [Text.Json.Nodes.JsonNode]::Parse($new, $null, $jsonOptions)
            if ([Text.Json.Nodes.JsonNode]::DeepEquals($before, $after)) { continue }
        }
        if ($old -ceq $new) { continue }
        [void]$result.Append($raw, $copied, $cursor - $old.Length - $copied).Append($new)
        $copied = $cursor
    }
    [void]$result.Append($raw, $copied, $raw.Length - $copied)

    $added = foreach ($property in $Managed.EnumerateObject()) {
        if (!$seen.Contains($property.Name)) { ('  ' * ($Depth + 1)) + $property.ToString() }
    }
    if ($added) {
        $suffix = if ($seen.Count) { ',' } else { $newline + ('  ' * $Depth) }
        [void]$result.Insert(1, $newline + ($added -join (',' + $newline)) + $suffix)
    }
    $result.ToString()
}
