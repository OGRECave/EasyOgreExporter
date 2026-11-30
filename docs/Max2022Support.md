# EasyOgreExporter 支持 3ds Max 2022 方案

日期：2026-11-30（更新：原生 `Release Max 2022` 构建成功，产物已产出）
适用仓库：EasyOgreExporter（3ds Max 的 Ogre 导入/导出插件，LGPL V2+）

---

## 1. 结果概览

| 项目 | 结果 |
| --- | --- |
| 原生产物 | `output\x64\vs12\Release Max 2022\EasyOgreExporter.dle`（578,560 字节，SHA256 `576E6CDB0E14E8C9B332B35D31E091AAFBBDB756EC580110A66F72CF711276AC`） |
| 构建验证 | MSBuild `/t:Rebuild`（v143 + Windows SDK 22621）完整重编 0 错误（432 警告，均为旧代码 /W3 警告） |
| 导出表 | `LibDescription / LibNumberClasses / LibClassDesc / LibVersion / CanAutoDefer` 全部存在（dumpbin 实测） |
| 运行时依赖 | **OgreMain.dll、OgreMeshLodGenerator.dll 必须随 .dle 一起部署**（本次链接 Ogre 14.6 导入库，非静态库）；已随 PostBuild 拷贝到输出目录 |
| GUI 冒烟 | 未做（需人工在 Max 2022 中加载/导出验证，见第 6 节） |

## 2. 依赖布置（全部已就绪）

| 依赖 | 位置 | 来源 |
| --- | --- | --- |
| Max 2022 SDK | `ext\2022\include` / `ext\2022\libx64`（junction） | `C:\3DBuilder\3DMax2022 SDK\maxsdk`（用户提供），lib 指向 `lib\x64\Release` |
| Morpher WM3 | `ext\2022\include\wm3.h`、`ext\2022\include\include\`（MorpherClassID 等）、`ext\2022\libx64\Morpher.lib` | SDK `samples\modifiers\morpher` 自带预编译库与头文件 |
| Ogre 14.6.0 | `ext\ogre3d_secure_scl\vs15\x64\include\OGRE` / `lib\Release` / `bin`（junction） | `E:\MyProjects\CppSharp\CppBindingStudio\ogre-sdk-v14.6.0-msvc142-x64`（用户提供，动态库版） |
| nvtt 2.0.8 | `ext\nvdtx`（源码 + CMake 构建），静态库在 `ext\nvdtx\sdkx64vs15\lib\static` | codeload 2.0.8 tag zip，本机 VS2022 编译（/MD，PNG/JPEG/TIFF 关闭） |
| TinyXML | `E:\dependencies\tinyxml`（源码直接编入工程） | lucasg/tinyxml 镜像；xmltest.cpp 为空占位 |
| afxres.h 替代 | `ext\2022\rc_shim\afxres.h` | 本机无 MFC；提供 windows.h + IDC_STATIC 的最小替代（.rc 未改动） |

**决策记录**：
- 工具集 v143（本机 VS2019 无编译器，v143 唯一可用；v141~v143 二进制兼容）。
- Ogre 用 14.6 动态库而非原 OpenSpace3D 静态库：本机只有该 SDK；代价是运行时需部署 2 个 Ogre DLL（已接入 PostBuild 与安装脚本）。
- nvtt 关闭 PNG/JPEG/TIFF：导出器只用 `nvimage/DirectDrawSurface.h`（DDS），不需要这些解码器；避免引入 libpng/libjpeg/libtiff 依赖。
- 输出目录独立为 `Release Max 2022`，不覆盖 2020（二进制兼容只向前）。

## 3. 源码级 API 适配（Ogre 1.x → 14.6 / Max 2022 SDK）

| 文件 | 修改 | 原因 |
| --- | --- | --- |
| `source\ExMesh.cpp`（2 处） | 删除 `BufferUsageList` 填充，改调单参 `reorganiseBuffers(newDcl)` | 14.6 中 `BufferUsageList` 变私有；公开单参重载语义等价（导出场景 usages 无意义） |
| `source\ExSkeleton.cpp`（6 处） | `OldSkeletonManager→SkeletonManager`、`OldBone→Bone`、`OldNodeAnimationTrack→NodeAnimationTrack`、`createOldNodeTrack→createNodeTrack` | 14.6 移除全部 Old* 兼容 API（与 ExSkeleton_ok.cpp 的现代用法一致） |
| `source\ogreExporter.cpp`(1035) | `OldSkeletonManager→SkeletonManager` | 同上 |
| `source\ogreExporter.cpp`(607) | `GetMasterUnitInfo→GetSystemUnitInfo`（签名相同） | Max 2022 SDK 废弃 Master 命名并从 core.lib 移除导出 |
| `source\ogreExporter.cpp`(1445) | `EasyOgreExporterClassDesc` 补 `NonLocalizedClassName()`（返回与 ClassName 相同的 "OgreExporter"） | Max 2022 SDK `ClassDesc` 新增纯虚函数；保持 MAXScript 暴露名不变 |

依赖侧修补（均在 ext，不影响原 SDK）：
- `ext\nvdtx\src\nvcore\DefsVcWin32.h`：snprintf/va_copy 宏加 `_MSC_VER < 1900` 守卫（UCRT 冲突）。
- `ext\nvdtx\cmake\OptimalOptions.cmake`：Release flags 补 `/MD /DNDEBUG`（原脚本覆盖掉了 CRT 开关导致默认 /MT，与插件 /MD 冲突 LNK2038）。
- nvtt 重编需 `-DHAVE_PNG=FALSE -DHAVE_JPEG=FALSE -DHAVE_TIFF=FALSE`，且生成的 `build\src\nvconfig.h` 要覆盖 `src\nvconfig.h` 并**刷新时间戳**（Copy-Item 保留旧时间戳会让增量构建跳过重编）。

## 4. 构建方法（可复现）

```powershell
& "C:\Program Files\Microsoft Visual Studio\2022\Preview\MSBuild\Current\Bin\MSBuild.exe" `
  EasyOgreExporter_vs15.vcxproj /t:Build /p:Configuration="Release Max 2022" /p:Platform=x64 /m
```

产物 + Ogre DLL 自动出现在 `output\x64\vs12\Release Max 2022\`。
辅助脚本（一次性，已执行，留档）：`setup\add_max2022_config.ps1`、`adapt_max2022_ogre14.ps1`、`add_tinyxml_include.ps1`、`add_rc_shim_2022.ps1`、`add_ogre_dlls_2022.ps1`。

## 5. 安装与部署

- `setup\setup.iss`：`Max2022x64` / `MaxDes2022x64` 组件的 Source 已切换到 2022 原生产物，并新增 OgreMain.dll、OgreMeshLodGenerator.dll 两条 Files 条目（装入 plugins 目录）。
- 轨道 A（复用 2020 .dle）曾部署到 `C:\3DBuilder\3DMax2022x64\3ds Max 2022\plugins\`，**本次未覆盖**；如需换用原生 2022 产物，须同时拷入 2 个 Ogre DLL，否则插件加载失败。

## 6. 验证清单（需人工 GUI 部分）

| # | 验证项 | 方式 | 状态 |
| --- | --- | --- | --- |
| 1 | Max 2022 加载原生产物无报错 | 替换 plugins 中 .dle + 2 个 Ogre DLL → Plug-in Manager 状态 Loaded | 需人工验证 |
| 2 | 导出冒烟 | 新建 Box → Export → Ogre 导出器 → 检查 .mesh/.material 生成 | 需人工验证 |
| 3 | 骨骼/动画导出 | Old* API 替换后行为等价性（代码层面与 ExSkeleton_ok.cpp 一致，未运行时验证） | 需人工验证 |
| 4 | 导入冒烟 | 将导出的 .mesh 重新导入 Max 2022 | 需人工验证 |
| 5 | 安装包组件探测 | Inno Setup 编译 setup.iss 后运行安装器 | 未执行（需 Inno Setup 环境） |

> 诚实声明：编译/链接/导出表均已实测通过；**运行时行为（GUI 加载、导出结果正确性、Ogre 14.6 序列化格式与旧版 Ogre 运行时的兼容性）未验证**。Ogre 14.6 写出的 .mesh/.skeleton 版本号高于旧 1.x，老版本 Ogre 运行时可能无法加载导出产物，需按目标引擎版本确认。