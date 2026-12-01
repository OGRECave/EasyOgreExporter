# Prepend rc_shim (afxres.h replacement, no MFC installed) to Release Max 2022 ResourceCompile includes
$ErrorActionPreference = 'Stop'
$p = 'e:\MyProjects\EasyOgreExporter\EasyOgreExporter_vs15.vcxproj'
$t = [IO.File]::ReadAllText($p)

$marker = '<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Release Max 2022|x64''">'
$i = $t.IndexOf($marker)
if ($i -lt 0) { throw 'Release Max 2022 block not found' }
$endTag = '</ItemDefinitionGroup>'
$end = $t.IndexOf($endTag, $i) + $endTag.Length
$block = $t.Substring($i, $end - $i)

$rcOld = [regex]::Match($block, '<ResourceCompile>[\s\S]*?</ResourceCompile>').Value
if ($rcOld.Contains('rc_shim')) { throw 'rc_shim already present' }
$rcNew = $rcOld.Replace('<AdditionalIncludeDirectories>.\ext\2022\include;', '<AdditionalIncludeDirectories>.\ext\2022\rc_shim;.\ext\2022\include;')
if ($rcNew -eq $rcOld) { throw 'RC include pattern not matched' }
$block = $block.Replace($rcOld, $rcNew)

$t = $t.Substring(0, $i) + $block + $t.Substring($end)
[IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($true)))

$xml = New-Object System.Xml.XmlDocument
$xml.Load($p)
'XML OK'
'broken vdtx lines: ' + (Select-String -Path $p -Pattern '^vdtx').Count