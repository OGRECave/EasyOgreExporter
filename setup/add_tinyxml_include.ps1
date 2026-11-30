# Append tinyxml source dir to Release Max 2022 include paths (ExScene.h includes tinyxml.h)
$ErrorActionPreference = 'Stop'
$p = 'e:\MyProjects\EasyOgreExporter\EasyOgreExporter_vs15.vcxproj'
$t = [IO.File]::ReadAllText($p)

$marker = '<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Release Max 2022|x64''">'
$i = $t.IndexOf($marker)
if ($i -lt 0) { throw 'Release Max 2022 block not found' }
$endTag = '</ItemDefinitionGroup>'
$end = $t.IndexOf($endTag, $i) + $endTag.Length
$block = $t.Substring($i, $end - $i)

$incOld = [regex]::Match($block, '<AdditionalIncludeDirectories>[^<]*</AdditionalIncludeDirectories>').Value
if ($incOld.Contains('dependencies\tinyxml')) { throw 'tinyxml include already present' }
$incNew = $incOld.Replace(';%(AdditionalIncludeDirectories)', ';E:\dependencies\tinyxml;%(AdditionalIncludeDirectories)')
$block = $block.Replace($incOld, $incNew)

$t = $t.Substring(0, $i) + $block + $t.Substring($end)
[IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($true)))

$xml = New-Object System.Xml.XmlDocument
$xml.Load($p)
'XML OK'
'broken vdtx lines: ' + (Select-String -Path $p -Pattern '^vdtx').Count