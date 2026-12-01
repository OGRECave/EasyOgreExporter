# Adapt Release Max 2022 ItemDefinitionGroup to Ogre 14.6 SDK + nvtt 2.0.8 layout
$ErrorActionPreference = 'Stop'
$p = 'e:\MyProjects\EasyOgreExporter\EasyOgreExporter_vs15.vcxproj'
$t = [IO.File]::ReadAllText($p)

$marker = '<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Release Max 2022|x64''">'
$i = $t.IndexOf($marker)
if ($i -lt 0) { throw 'Release Max 2022 block not found' }
$endTag = '</ItemDefinitionGroup>'
$end = $t.IndexOf($endTag, $i) + $endTag.Length
$block = $t.Substring($i, $end - $i)

# --- include dirs: Ogre 14 layout (no Plugins/RenderSystems subdirs, no SCOL env) ---
$incOld = [regex]::Match($block, '<AdditionalIncludeDirectories>[^<]*</AdditionalIncludeDirectories>').Value
$incNew = '<AdditionalIncludeDirectories>.\Include;.\ext\2022\include;.\ext\2022\include\CS;.\ext\2022\include\IGame;ext\ogre3d_secure_scl\vs15\x64\include\OGRE;ext\nvdtx\src;ext\nvdtx\extern\poshlib;ext\nvdtx\sdk;%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>'
$block = $block.Replace($incOld, $incNew)

# --- lib dirs: drop non-existent 'opt' subdir ---
$block = $block.Replace('ext\ogre3d_secure_scl\vs15\x64\lib\Release\opt;', '')

# --- link deps: Ogre 14 import libs; drop static-only deps now internal to OgreMain.dll; nvthread merged into nvcore in 2.0.8 ---
$depOld = [regex]::Match($block, '<AdditionalDependencies>[^<]*</AdditionalDependencies>').Value
$depNew = '<AdditionalDependencies>OgreMain.lib;OgreMeshLodGenerator.lib;comctl32.lib;core.lib;geom.lib;gfx.lib;bmm.lib;mesh.lib;maxutil.lib;maxscrpt.lib;paramblk2.lib;msxml2.lib;igame.lib;biped.lib;Morpher.lib;assetmanagement.lib;nvtt.lib;nvcore.lib;nvimage.lib;nvmath.lib;squish.lib;posh.lib;%(AdditionalDependencies)</AdditionalDependencies>'
$block = $block.Replace($depOld, $depNew)

# --- resource compiler: needs max sdk headers for .rc ---
$rcOld = [regex]::Match($block, '<ResourceCompile>[\s\S]*?</ResourceCompile>').Value
$rcNew = $rcOld.Replace('<AdditionalIncludeDirectories>%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>', '<AdditionalIncludeDirectories>.\ext\2022\include;.\Include;%(AdditionalIncludeDirectories)</AdditionalIncludeDirectories>')
$block = $block.Replace($rcOld, $rcNew)

$t = $t.Substring(0, $i) + $block + $t.Substring($end)
[IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($true)))

$xml = New-Object System.Xml.XmlDocument
$xml.Load($p)
'XML OK'
'broken vdtx lines: ' + (Select-String -Path $p -Pattern '^vdtx').Count