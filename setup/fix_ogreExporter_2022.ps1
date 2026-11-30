# Fix ogreExporter.cpp for Ogre 14.6 + Max 2022 SDK (user authorized direct disk edit;
# IDE save failed). Latin1 read/write preserves every original byte except the ASCII edits.
$ErrorActionPreference = 'Stop'
$p = 'e:\MyProjects\EasyOgreExporter\source\ogreExporter.cpp'
$enc = [Text.Encoding]::GetEncoding('ISO-8859-1')
$t = [IO.File]::ReadAllText($p, $enc)

# 1) Ogre 14 removed OldSkeletonManager
$old1 = 'Ogre::OldSkeletonManager skelMgr;'
if (([regex]::Matches($t, [regex]::Escape($old1))).Count -ne 1) { throw 'skelMgr line not unique' }
$t = $t.Replace($old1, 'Ogre::SkeletonManager skelMgr;')

# 2) Max 2022 SDK added pure virtual ClassDesc::NonLocalizedClassName()
$rx = [regex]'const TCHAR \*\s+ClassName\(\) \{ return _T\("OgreExporter"\); \}'
$ms = $rx.Matches($t)
if ($ms.Count -ne 1) { throw 'ClassName line not unique' }
$nl = if ($t.Contains("`r`n")) { "`r`n" } else { "`n" }
$ins = $ms[0].Value + $nl + '  const MCHAR*	NonLocalizedClassName() { return _T("OgreExporter"); } // pure virtual added in Max 2022 SDK; keep en-US name for MAXScript compat'
$t = $t.Substring(0, $ms[0].Index) + $ins + $t.Substring($ms[0].Index + $ms[0].Length)

[IO.File]::WriteAllText($p, $t, $enc)
'OK'
Select-String -Path $p -Pattern 'SkeletonManager skelMgr|NonLocalizedClassName' | ForEach-Object { "$($_.LineNumber): $($_.Line.Trim())" }