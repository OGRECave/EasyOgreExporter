// EasyOgreExporterLog.cpp
// Author     : Jamie Redmond - OC3 Entertainment, Inc.
// Copyright  : (C) 2007 OC3 Entertainment, Inc.
// Start Date : December 10th, 2007

#include "EasyOgreExporterLog.h"

#include <stdarg.h> // Use stdarg.h for all platforms
#include <iostream>
#include <fstream>

namespace EasyOgreExporter
{

  // The full path to the log file.
  std::string EasyOgreExporterLogFile::_logPath;

  // Sets the full path to the log file.
  void EasyOgreExporterLogFile::SetPath(const std::string& logPath)
  {
    _logPath = logPath;

    // Erase the contents of the log file.
    if (!_logPath.empty())
    {
      std::ofstream output(_logPath.c_str(), std::ios_base::trunc); // Clear file
      if (output)
      {
        output.close(); // Close file after clearing
        Log("Logging to file %s\n", _logPath.c_str()); // Log the message
      }
      else
      {
        std::cerr << "Failed to open log file: " << _logPath << std::endl;
      }
    }
  }

  // Returns the full path to the log file.
  std::string EasyOgreExporterLogFile::GetPath(void)
  {
    return _logPath;
  }

  // Printf-style log output.
  void EasyOgreExporterLogFile::Log(const char* format, ...)
  {
    va_list argList;
    char buffer[4096];

    // Initialize variable argument list
    va_start(argList, format);
#ifdef _WIN32
    vsprintf_s(buffer, sizeof(buffer), format, argList); // Windows-specific
#else
    vsnprintf(buffer, sizeof(buffer), format, argList); // Standard C++ for non-Windows
#endif
    va_end(argList);

    if (!_logPath.empty())
    {
      std::ofstream output(_logPath.c_str(), std::ios_base::app); // Append mode
      if (output)
      {
        output << buffer; // Write formatted string
        output.flush();   // Ensure the buffer is written to the file
      }
      else
      {
        std::cerr << "Failed to append to log file: " << _logPath << std::endl;
      }
    }

    // Optionally, output to console for debugging
    std::cout << buffer;
  }

  // Operator overload for logging strings
  void EasyOgreExporterLogFile::operator<<(const char* str)
  {
    Log("%s", str); // Use Log function to handle string
  }

} // namespace