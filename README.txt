/**********************************/
/*     EASY OGRE MAX EXPORTER     */
/**********************************/

/**********************************************************/
/* Author       : Bastien BOURINEAU                       */
/* Start Date   : January 13, 2012                        */
/* Licence      : LGPL V2 or later                        */
/* Contributors : Nir Benda (BJoe) for UNICODE conversion */
/**********************************************************/
////////////////////////////////////

Ogre wiki page : http://www.ogre3d.org/tikiwiki/Easy+Ogre+Exporter
Ogre forum thread : http://www.ogre3d.org/forums/viewtopic.php?f=8&t=68688

Documentation (docs/ directory) :
 - docs/使用说明.md       : user guide - install, export dialog reference, Ogre version choice, FAQ (Chinese)
 - docs/使用说明.md, section 6 : 3ds Max 2022 support - dependency layout, source adaptations, build & verification notes (Chinese)
 
#Version 3.2.5 : November 30 2026

	- (EasyOgreExporter.dle for 3ds max 2025)Add support for physical material and glft material
	- (EasyOgreExporter.dle for 3ds max 2025)Add support for physical material and glft material
	
	December 1 2026 (Max 2022 build)
	- the Max 2022 configuration now links the Ogre 13.6.5 SDK (official prebuilt, msvc141-x64, dynamic) instead of 14.6.
	  The source tree was refreshed on November 30 with the 3.2.5 code line, which still uses the Ogre 1.x era skeleton
	  API (OldSkeletonManager / OldBone / OldNodeAnimationTrack, removed in Ogre 13) and morphChannel::Points(), which
	  the Max 2022 SDK no longer exposes. Re-applied adaptations : Old* classes -> SkeletonManager / Bone /
	  NodeAnimationTrack in ExSkeleton.cpp and ogreExporter.cpp (the modern names also exist in Ogre 1.x, so no version
	  guard is needed) ; morphChannel::Points() -> mPoints behind MAX_VERSION_MAJOR >= 24 in ExMesh.cpp. The two
	  Ogre 14 only items of 3.2.4 (single-arg reorganiseBuffers, enablePre1_8Formats) are no longer needed with 13.6.5
	- ext\ogre3d_secure_scl\vs15\x64 (include, lib\Release, bin) are junctions, now pointing at F:\Ogre\ogre-sdk-v13.6.5-msvc141-x64 ;
	  the project file itself is unchanged (the 14.6 SDK is still on disk, switching back = re-point the junctions)
	- output\x64\vs12\Release Max 2022 : EasyOgreExporter.dle 584,192 bytes + the 13.6.5 OgreMain.dll / OgreMeshLodGenerator.dll
	  (copied by the PostBuild step, hash-identical to the SDK). Build : 0 errors, imports = OgreMain.dll,
	  OgreMeshLodGenerator.dll, Max DLLs, modern SkeletonManager symbols
	- Physical Material on Max 2022 : materials were dispatched by IGame IsEntitySupported() and by the ENGLISH class name ;
	  GetClassName() returns the localized name on a non-English Max ("Physical Material" never matches on a Chinese UI),
	  so the Physical Material fell through and was written with default values only. It is now dispatched by
	  PHYSICALMATERIAL_CLASS_ID before those checks ; refl_weight (absent in 2022, present in newer SDKs) falls back to
	  reflectivity ; the missing return paths of loadManualTexture (C4715) are closed
	- NOT yet verified : runtime in Max 2022 for this build (skeletal animation, morph targets and the Physical Material fix)

#Version 3.2.4 : November 30 2026

 - Native 3ds Max 2022 (x64) support : new "Release Max 2022|x64" configuration in EasyOgreExporter_vs15.vcxproj,
   built with Visual Studio 2022 (v143) against the 3ds Max 2022 SDK and the Ogre 14.6 SDK
 - Ogre 14.x API adaptation (Old* compatibility classes removed, BufferUsageList made private, legacy mesh
   write formats gated) - all changes are guarded so that the older configurations still compile
 - Fix : exporting with the "Ogre 1.7 / 1.4 / 1.0" mesh version failed with
   "Cannot find serializer implementation for specified version" when built against Ogre 14.x.
   The exporter now enables the pre-1.8 write formats before constructing the serializer
 - Max 2022 build links Ogre DYNAMICALLY : OgreMain.dll and OgreMeshLodGenerator.dll must sit next to
   EasyOgreExporter.dle in the Max plugins folder (older configurations still link Ogre statically and
   ship as a single .dle). See "Build" below for the reason
 - Max 2022 SDK adaptation : ClassDesc::NonLocalizedClassName(), GetMasterUnitInfo -> GetSystemUnitInfo
 - Installer (setup\setup.iss) : Inno Setup 6 compatibility (MinVersion 6.1sp1, {commonpf}, removed the
   replacesameversion flags), 2021 component reuses the 2020 binary, 2022 component installs .dle + 2 Ogre DLLs,
   new 2025 component (3ds Max / 3ds Max Design) installs output\x64\vs12\Release Max 2025\EasyOgreExporter.dle
 - 3ds Max 2025 (x64) : the .dle in output\x64\vs12\Release Max 2025 was built OUTSIDE this repository (there is
   no "Release Max 2025" project configuration here). dumpbin : Ogre linked statically (no OgreMain.dll import),
   linked with VS2022 14.44, depends on the VC++ 2015-2022 runtime (VCRUNTIME140_1.dll)
 - Verified on Max 2022 : plugin loads, export runs and produces .scene / .material / .mesh (Latest format)
   NOT yet verified : Ogre 1.4 export after the fix, skeletal animation, DDS conversion, CG programs,
   camera / light export, installer end-to-end run
 - Note (December 1 2026) : the Max 2022 build has since moved to the Ogre 13.6.5 SDK and the source adaptations
   above were superseded, see 3.2.5

#Version 3.2.0 : September 25 2018

 - Ogre Scene file
 - meshs
 - materials :
  - converted from the max standard materials, with colors, textures, multi uv and transparency
  - converted from the Architecture materials, with colors, diffuse texture, multi uv and transparency
  - converted from the Mentalray Archi / Design materials, with colors, diffuse texture, multi uv and transparency
  - Automatic Shader creation for pixel lighting and normal / specular maps with a standard technique for non supported hardware
  - Convert texures to DDS format
 - biped skeletons
 - skeletons animation from the main track or from the biped mixer clips if available
 - Nodes animations included in the Ogre Scene file (from the main animation track)
 - Mesh Poses
 - Mesh Poses Animations
 - Mesh morph animations
 - animations from the motion mixer 
 - animations clips from track tags
 - Manage units convertion from max to meter
 - Export interface with options
   - resources subdirs
   - material prefix
   - Ogre version
   - advanced configuration
   - automatic LOD generation

Available object user properties
This attributes can be added from the Object property dialog in Max
 - renderingDistance, this attribute is exporter in the ogre scene file, it define the visibility distance of a mesh 
  * ex : renderingDistance=10.5
 - noLOD, override the LOD generation for the specified object
  * ex : noLOD=false

Materials use :
 - disable "PreMultiplied Alpha" option on diffuse textures with an alpha channel to use alpha_rejection (usefull for folliages)

Ogre version selector (export dialog) :
 - Latest / 1.10 -> [MeshSerializer_v1.100], 1.8 -> v1.8, 1.7 -> v1.41, 1.4 -> v1.40, 1.0 -> v1.30
 - pick the lowest version your target engine can read; newer engines read older formats
 - .skeleton files are always written as SKELETON_VERSION_1_0 regardless of this choice
 - materials with a diffuse texture are exported with ambient / diffuse = 1 1 1 1 on purpose :
   the fixed function pipeline multiplies texture x diffuse, while in Max a 100 % map replaces the color swatch


Install
-------

Automatic : run setup\release\EOEMax.exe (built from setup\setup.iss with Inno Setup 6, about 50 MB, all Max versions).
 Only the Max installations detected through the ADSK_3DSMAX_x64_<year> / ADSK_MAXDES_x64_<year> environment
 variables are listed in the components page; the installer also runs the matching VC++ redistributable.

Manual : close 3ds Max first (otherwise the .dle is locked), then copy the files from
 output\x64\vs12\Release Max <year>\ into <Max install dir>\plugins\
 - Max 9 .. 2020 (and 2021, which reuses the 2020 build - setup.iss points the 2021 component at the 2020 .dle) : EasyOgreExporter.dle only (Ogre linked statically)
 - Max 2022 : EasyOgreExporter.dle + OgreMain.dll + OgreMeshLodGenerator.dll (Ogre 13.6.5 linked dynamically)
 - Max 2025 : EasyOgreExporter.dle only (Ogre linked statically; built outside this repository)
 - VC++ runtime : the v143 builds (2022 / 2025) need a VC++ 2015-2022 runtime that ships VCRUNTIME140_1.dll.
   The redist bundled with the installer is 14.16 (no such DLL); 3ds Max 2022+ installs a newer one itself.

Check : Customize > Plug-in Manager > EasyOgreExporter.dle should read "Loaded".
Export settings are stored in <PlugCFG dir>\EasyOgreExporter\config.xml, the export log is written as
easyOgreExporter.log next to the .scene file (Ogre.log goes to the Max process current directory).

Steps to switch to MAX.Legacy in 3ds Max 2022：
Top menu: Customize → Custom UI & Defaults Switcher (Autodesk)
Find MAX.Legacy in the [Initial settings for tool options] list on the left
Note: This option may be missing in some streamlined versions or update packages; it is only available in the original full installation package.
Keep the UI scheme on the right as DefaultUI
Click Set → close the window
Fully shut down 3ds Max and reopen it for changes to take effect
After activation: The default renderer for new scenes will be Scanline, and the default material will be Standard (Legacy), consistent with Max 2022.

Build
-----

Baseline project file : EasyOgreExporter_vs15.vcxproj (EasyOgreExporter_vs15.sln), Visual Studio 2022.
The vs9 / vs10 / vs12 project files are legacy and only cover the older Max versions.

Create an "ext" directory in the project directory. What goes there depends on the configuration :

A) Legacy configurations (Max 9 .. 2020) : Ogre linked STATICALLY
 - These configurations link OgreMainStatic.lib (+ OgreMeshLodGeneratorStatic.lib) together with
   FreeImage.lib, cg.lib, freetype.lib, zlib.lib, zziplib.lib, i.e. an OGRE_STATIC build of Ogre and of its
   dependencies with _SECURE_SCL=0. The original author used the prebuilt "ogre3d_secure_scl" dependency
   set from OpenSpace3D. The official Ogre SDKs do NOT contain these static libs (see "Why the difference").
 - rebuild all Ogre dependencies with _SECURE_SCL=0 in preprocessor
 - rebuild ogre with _SECURE_SCL=0 in preprocessor
 - layout expected by the project files (each with include/ and lib/Release/, bin/ for the dll tools) :
     vs9 / vs10 projects : ext/ogre3d_secure_scl/sdk/static (32 bit), ext/ogre3d_secure_scl/sdk_x64/static (64 bit)
     vs12 / vs15 projects : ext/ogre3d_secure_scl/vs10/x32, vs10/x64, vs11/x64, vs14/x64 (one per toolset)
   Exact paths : AdditionalIncludeDirectories / AdditionalLibraryDirectories of the configuration.

B) Max 2022 configuration ("Release Max 2022|x64") : Ogre linked DYNAMICALLY
 - Ogre 13.6.5 SDK (official prebuilt, msvc141-x64, dynamic build) under ext/ogre3d_secure_scl/vs15/x64 :
   include/, lib\Release\ and bin\ are junctions to the SDK (F:\Ogre\ogre-sdk-v13.6.5-msvc141-x64 since December 1 2026,
   the 14.6 SDK before). Switching the SDK = re-point the three junctions, the project file does not change
   Note : ext/ogre3d_secure_scl/vs15/x64/lib/Release is shared with the vs15 "Release Max 2020" configuration.
   With the official SDK in place that configuration does NOT link (it needs the *Static.lib set).
 - 3ds Max 2022 SDK : include/ (plus CS/, IGame/, the Morpher sample headers and wm3.h) in ext/2022/include,
   lib/x64/Release (+ Morpher.lib) in ext/2022/libx64
 - NVIDIA Texture Tools 2.0.8 sources + static libs in ext/nvdtx (libs under ext/nvdtx/sdkx64vs15/lib/static)
 - TinyXML sources compiled directly by the project (E:\dependencies\tinyxml in the current project file)
 - no MFC on the build machine : ext/2022/rc_shim/afxres.h is a minimal replacement used by the .rc
 - Source adaptations for this configuration : Old* skeleton classes -> modern Ogre names (removed in Ogre 13),
   morphChannel::Points() -> mPoints (Max 2022 SDK, guarded by MAX_VERSION_MAJOR >= 24), GetMasterUnitInfo ->
   GetSystemUnitInfo, ClassDesc::NonLocalizedClassName()

   msbuild EasyOgreExporter_vs15.vcxproj /t:Build /p:Configuration="Release Max 2022" /p:Platform=x64 /m

 The PostBuild step copies OgreMain.dll and OgreMeshLodGenerator.dll next to the produced .dle.
 A full rebuild takes a few minutes (the nvtt / nvdtx / squish sources are compiled into the .dle) and produces
output\x64\vs12\Release Max 2022\EasyOgreExporter.dle (570 KB) plus the two Ogre DLLs.

Why the difference : the official Ogre SDKs for Windows (13.6.5, 14.6, ...) are dynamic builds. Their lib/*.lib
are import libraries (dumpbin shows __imp_ symbols and bin/OgreMain.dll is present), not static libs.
To get a single-file .dle for Max 2022 you would have to build Ogre from source with OGRE_STATIC=ON.

Max SDK: (for each max sdk ^^)
 - build the maxsdk\samples\modifiers\morpher lib in 32 & 64b
 - copy max sdk in ext/maxversion ex: ext/2012/include, ext/2012/lib, ext/2012/libx64
 - also copy the morpher sample lib and include in the corresponding directories

Then you can open the EOE project and build the configuration matching your Max version.

To debug in max you need to build in hybrid mode and launch max from the debugger

Note : edit the *.vcxproj files with care - some text tools turn the literal "\n" of paths such as ext\nvdtx
into a real line break and corrupt the project file.

Known limitations
-----------------
 - Export only : this code base contains the SceneExport plugin, no Ogre -> Max importer
 - Max 2022 build (Ogre 13.6.5, December 1 2026) : not yet verified at runtime in Max 2022, see version 3.2.5 above
 - The legacy .dle files shipped in output\ (Max 9 .. 2020) were built by the original author and were not rebuilt here
 - The Max 2025 .dle in output\x64\vs12\Release Max 2025 was built outside this repository : no project configuration,
   no Ogre version information and no runtime verification are available for it here
