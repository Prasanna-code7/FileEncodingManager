# File Encoding Manager

A lightweight HTA + PowerShell tool for scanning, detecting, and converting file encodings.

## Features

- Browse folders
- File type filtering
- Include subfolders
- Detect encodings:
  - UTF-8
  - UTF-8 BOM
  - UTF-16 LE
  - UTF-16 BE
  - ANSI
- Live search
- Select individual files
- Select all / unselect all
- Select ANSI files
- Select UTF8 BOM files
- Convert selected files only

## Screenshots

Add screenshots under:

docs/screenshots/

## Requirements

- Windows 10 / Windows 11
- PowerShell 5.1 or newer
- HTA support (mshta.exe)

## Project Structure

```text
EncodingManager.hta
ScanFiles.ps1
ConvertFiles.ps1
```

## Usage

### Start Application

Double-click:

```text
EncodingManager.hta
```

### Scan Files

1. Select Folder
2. Enter File Types

Example:

```text
*.sql
```

or

```text
*.sql;*.xml;*.json
```

3. Click Scan

###*Convert Files

1. Select files
2. *hoose target encoding

Examples:

* UTF8 No BOM
- UTF8 BOM
- UTF*6 LE
- UTF16 BE
- ASCII*
3. Click Convert Selected

## Exa*ple*Use Cases

###*SQL Repository Cleanup

Filter:

`*`text
*.*ql
```

Convert:

*``text
UTF8 No BOM
``*

### SSIS Packages

Filter:

*``text
*.dtsx
```

###*XML Configuration Files

Filter:

*``*ext
*.xml
```

## Notes*
This*tool is intended for text-based fi*es only.

Avoid*converting:

- DLL*- EXE
- ZIP
- BAC*AC

## Author

Prasann*kumar Dhanabal
