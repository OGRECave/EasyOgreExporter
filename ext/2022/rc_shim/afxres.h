// Minimal afxres.h replacement for building the .rc without MFC installed.
// The real afxres.h (MFC) essentially provides windows.h + IDC_STATIC.
#pragma once
#include <windows.h>
#ifndef IDC_STATIC
#define IDC_STATIC (-1)
#endif
