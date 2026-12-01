# Clone Max 2020 ItemDefinitionGroups into Max 2022 for EasyOgreExporter_vs15.vcxproj
$ErrorActionPreference = 'Stop'
$p = 'e:\MyProjects\EasyOgreExporter\EasyOgreExporter_vs15.vcxproj'
$t = [IO.File]::ReadAllText($p)

function Get-Block([string]$text, [string]$cfg) {
    $marker = '<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''' + $cfg + '|x64''">'
    $i = $text.IndexOf($marker)
    if ($i -lt 0) { throw "marker not found: $cfg" }
    $endTag = '</ItemDefinitionGroup>'
    $end = $text.IndexOf($endTag, $i)
    if ($end -lt 0) { throw "end tag not found: $cfg" }
    return @{ Start = $i; Text = $text.Substring($i, $end + $endTag.Length - $i) }
}

$hybrid  = Get-Block $t 'Hybrid Max 2020'
$release = Get-Block $t 'Release Max 2020'

# sanity: not already added
if ($t.Contains('<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Release Max 2022')) { throw '2022 ItemDefinitionGroup already present' }

$hybrid22  = $hybrid.Text.Replace('Hybrid Max 2020', 'Hybrid Max 2022').Replace('\ext\2020\', '\ext\2022\')
$release22 = $release.Text.Replace('Release Max 2020', 'Release Max 2022').Replace('\ext\2020\', '\ext\2022\')

# insert right after the Release Max 2020 block
$insertAt = $release.Start + $release.Text.Length
$new = $t.Substring(0, $insertAt) + "`r`n" + $hybrid22 + "`r`n" + $release22 + $t.Substring($insertAt)

[IO.File]::WriteAllText($p, $new, (New-Object System.Text.UTF8Encoding($true)))

# verify well-formed XML
$xml = New-Object System.Xml.XmlDocument
$xml.Load($p)
'XML OK'
'Select-String Max 2022 count: ' + (Select-String -Path $p -Pattern 'Max 2022').Count
'broken vdtx lines: ' + (Select-String -Path $p -Pattern '^vdtx').Count