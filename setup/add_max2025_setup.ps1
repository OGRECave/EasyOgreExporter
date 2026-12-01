# add_max2025_setup.ps1
# Adds the 3ds Max 2025 component + file entries to setup\setup.iss.
# Byte-preserving (ISO-8859-1 round trip) so the script file's encoding is untouched.
# Idempotent: does nothing if Max2025x64 is already present.
$ErrorActionPreference = 'Stop'
$path = Join-Path $PSScriptRoot 'setup.iss'
$enc  = [Text.Encoding]::GetEncoding(28591)
$text = [IO.File]::ReadAllText($path, $enc)

if ($text.Contains('Max2025x64')) {
    Write-Output 'setup.iss already contains Max2025x64 - nothing to do'
    exit 0
}

$nl = [char]13 + [char]10

# [Files] 3ds Max : after the 2022 OgreMeshLodGenerator.dll entry
$a1 = 'Source: "..\output\x64\vs12\Release Max 2022\OgreMeshLodGenerator.dll"; DestDir: "{%ADSK_3DSMAX_x64_2022}\plugins"; Flags: ignoreversion 64bit; Components: Max2022x64'
$i1 = '; Max 2025 build has Ogre linked statically (single file, no runtime DLLs)' + $nl + `
      'Source: "..\output\x64\vs12\Release Max 2025\EasyOgreExporter.dle"; DestDir: "{%ADSK_3DSMAX_x64_2025}\plugins"; Flags: ignoreversion 64bit; Components: Max2025x64'

# [Files] 3ds Max Design : after the 2022 OgreMeshLodGenerator.dll entry
$a2 = 'Source: "..\output\x64\vs12\Release Max 2022\OgreMeshLodGenerator.dll"; DestDir: "{%ADSK_MAXDES_x64_2022}\plugins"; Flags: ignoreversion 64bit; Components: MaxDes2022x64'
$i2 = 'Source: "..\output\x64\vs12\Release Max 2025\EasyOgreExporter.dle"; DestDir: "{%ADSK_MAXDES_x64_2025}\plugins"; Flags: ignoreversion 64bit; Components: MaxDes2025x64'

# [Components]
$a3 = 'Name: "Max2022x64"; Description: "Install for 3dsMax 2022 64bit"; Types: custom full compact; Check: dirCheck(ExpandConstant(''{%ADSK_3DSMAX_x64_2022}''), True);'
$i3 = 'Name: "Max2025x64"; Description: "Install for 3dsMax 2025 64bit"; Types: custom full compact; Check: dirCheck(ExpandConstant(''{%ADSK_3DSMAX_x64_2025}''), True);'

$a4 = 'Name: "MaxDes2022x64"; Description: "Install for 3dsMax Design 2022 64bit"; Types: custom full compact; Check: dirCheck(ExpandConstant(''{%ADSK_MAXDES_x64_2022}''), True);'
$i4 = 'Name: "MaxDes2025x64"; Description: "Install for 3dsMax Design 2025 64bit"; Types: custom full compact; Check: dirCheck(ExpandConstant(''{%ADSK_MAXDES_x64_2025}''), True);'

foreach ($pair in @(@($a1, $i1), @($a2, $i2), @($a3, $i3), @($a4, $i4))) {
    $anchor = $pair[0]; $insert = $pair[1]
    $count = ([regex]::Matches($text, [regex]::Escape($anchor))).Count
    if ($count -ne 1) { throw ("anchor found {0} times (expected 1): {1}" -f $count, $anchor) }
    $text = $text.Replace($anchor, $anchor + $nl + $insert)
}

[IO.File]::WriteAllText($path, $text, $enc)

# verification
$bytes = [IO.File]::ReadAllBytes($path)
$t2 = [IO.File]::ReadAllText($path, $enc)
$nonAscii = @($bytes | Where-Object { $_ -gt 127 }).Count
Write-Output ("setup.iss written: {0} bytes, nonASCII bytes {1}, Max2025x64 x{2}, MaxDes2025x64 x{3}, CRLF lines {4}" -f `
    $bytes.Length, $nonAscii, `
    ([regex]::Matches($t2, 'Max2025x64')).Count, `
    ([regex]::Matches($t2, 'MaxDes2025x64')).Count, `
    ([regex]::Matches($t2, [regex]::Escape($nl))).Count)
