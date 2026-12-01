$p = 'e:\MyProjects\EasyOgreExporter\source\ExMaterial.cpp'
$bytes = [IO.File]::ReadAllBytes($p)
$hasBom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
$start = if ($hasBom) { 3 } else { 0 }
$strict = New-Object System.Text.UTF8Encoding($false, $true)
$text = $strict.GetString($bytes, $start, $bytes.Length - $start)
"bom=$hasBom size=$($bytes.Length)"

$nl = "`r`n"
$t4 = "`t`t`t`t"
$t5 = "`t`t`t`t`t"
$pattern = '(?s)// Architectural material.*?\(pGameMaterial\);\r\n'
$m = [regex]::Matches($text, $pattern)
"matches: $($m.Count)"
if ($m.Count -ne 1) { throw "expected exactly one match" }

$clean = @(
  '// Architectural material'
  "${t4}// Class names are localized in non-English Max builds (a Chinese Max does not return `"Physical"
  "${t4}// Material`" but the translated name, and the string match used to fail silently, exporting an"
  "${t4}// empty pass) : match by class id, keep the names only as a fallback."
  "${t4}Mtl* pMaxMaterial = pGameMaterial->GetMaxMaterial();"
  "${t4}Class_ID matId = pMaxMaterial ? pMaxMaterial->ClassID() : Class_ID(0, 0);"
  '#ifndef PHYSICALMATERIAL_CLASS_ID'
  '// defined in the Max 2017+ plugapi.h, the value is stable across versions'
  '#define PHYSICALMATERIAL_CLASS_ID Class_ID(0x3d6b1cec, 0xdeadc001)'
  '#endif'
  '#ifndef ARCHITECTURALMATERIAL_CLASS_ID'
  '#define ARCHITECTURALMATERIAL_CLASS_ID Class_ID(0x13d11bbe, 0x691e3037)'
  '#endif'
  "${t4}if (matId == ARCHITECTURALMATERIAL_CLASS_ID || matClass == `"Architectural`")"
  "${t5}loadArchitectureMaterial(pGameMaterial);"
) -join $nl

$text = [regex]::Replace($text, $pattern, $clean.Replace('$', '$$'))
[IO.File]::WriteAllText($p, $text, (New-Object System.Text.UTF8Encoding($hasBom)))
"written: size=$((Get-Item $p).Length) bom=$hasBom"
