# Wire Ogre runtime DLLs into Release Max 2022 output (plugin links Ogre 14.6 import libs)
$ErrorActionPreference = 'Stop'
$proj = 'e:\MyProjects\EasyOgreExporter'
$sdkBin = 'E:\MyProjects\CppSharp\CppBindingStudio\ogre-sdk-v14.6.0-msvc142-x64\bin'
$extBin = "$proj\ext\ogre3d_secure_scl\vs15\x64\bin"

# junction so the project references stay inside ext (same pattern as include/lib)
if (-not (Test-Path $extBin)) { New-Item -ItemType Junction -Path $extBin -Target $sdkBin | Out-Null }

# copy the two DLLs the .dle depends on next to the plugin
$out = "$proj\output\x64\vs12\Release Max 2022"
Copy-Item "$sdkBin\OgreMain.dll","$sdkBin\OgreMeshLodGenerator.dll" $out -Force

# add PostBuildEvent so future builds refresh the DLLs automatically
$p = "$proj\EasyOgreExporter_vs15.vcxproj"
$t = [IO.File]::ReadAllText($p)
$marker = '<ItemDefinitionGroup Condition="''$(Configuration)|$(Platform)''==''Release Max 2022|x64''">'
$i = $t.IndexOf($marker)
if ($i -lt 0) { throw 'Release Max 2022 block not found' }
$endTag = '</ItemDefinitionGroup>'
$end = $t.IndexOf($endTag, $i) + $endTag.Length
$block = $t.Substring($i, $end - $i)
if ($block.Contains('OgreMain.dll')) { throw 'post build already present' }
$old = "<PostBuildEvent>`r`n      <Command>`r`n      </Command>`r`n    </PostBuildEvent>"
if (-not $block.Contains($old)) { throw 'empty PostBuildEvent pattern not matched' }
$new = "<PostBuildEvent>`r`n      <Command>copy /y `"`$(ProjectDir)ext\ogre3d_secure_scl\vs15\x64\bin\OgreMain.dll`" `"`$(OutDir)`"`r`ncopy /y `"`$(ProjectDir)ext\ogre3d_secure_scl\vs15\x64\bin\OgreMeshLodGenerator.dll`" `"`$(OutDir)`"</Command>`r`n    </PostBuildEvent>"
$block = $block.Replace($old, $new)
$t = $t.Substring(0, $i) + $block + $t.Substring($end)
[IO.File]::WriteAllText($p, $t, (New-Object System.Text.UTF8Encoding($true)))

$xml = New-Object System.Xml.XmlDocument
$xml.Load($p)
'XML OK'
'broken vdtx lines: ' + (Select-String -Path $p -Pattern '^vdtx').Count
Get-ChildItem $out -Filter *.dll | Select-Object Name, Length