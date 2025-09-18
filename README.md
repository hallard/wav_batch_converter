# WAV to FLAC/MP3 Converter

A bash script that converts WAV audio files to both FLAC (lossless) and MP3 formats while preserving all metadata tags and artwork.

## Features

- Converts WAV files to high-quality FLAC (lossless compression)
- Converts WAV files to MP3 with configurable quality settings
- Preserves all metadata tags and artwork from WAV files using kid3-cli
- Supports both VBR and CBR MP3 encoding with dynamic mode selection
- Configurable compression levels and verbosity control
- Automatically sets album tag to "Hits YYYY" based on existing year metadata
- Uses `--keep-foreign-metadata` to preserve all WAV chunks during FLAC conversion
- Clean, optimized code with minimal duplication
- Detailed progress tracking with output filenames

## Prerequisites

The script requires three tools to be installed and available in your system PATH:

### macOS (using Homebrew)
```bash
brew install flac lame kid3
```

### Linux

#### Ubuntu/Debian:
```bash
sudo apt update
sudo apt install flac lame kid3-cli
```

#### CentOS/RHEL/Fedora:
```bash
# Fedora
sudo dnf install flac lame kid3

# CentOS/RHEL (enable EPEL repository first)
sudo yum install epel-release
sudo yum install flac lame kid3
```

#### Arch Linux:
```bash
sudo pacman -S flac lame kid3
```

### Windows

#### Using Chocolatey:
```powershell
# Install Chocolatey first if not installed
# Then run as Administrator:
choco install flac lame kid3
```

#### Manual Installation:
1. **FLAC**: Download from [https://xiph.org/flac/download.html](https://xiph.org/flac/download.html)
2. **LAME**: Download from [https://lame.sourceforge.io/download.php](https://lame.sourceforge.io/download.php)
3. **kid3**: Download from [https://kid3.sourceforge.io/](https://kid3.sourceforge.io/)

After installation, ensure all tools are in your system PATH.

#### Windows Subsystem for Linux (WSL):
If using WSL, follow the Linux instructions above for your distribution.

### Tool Requirements:
- **FLAC encoder** - For lossless audio compression
- **LAME** - For high-quality MP3 encoding
- **kid3-cli** - For metadata and artwork handling (command-line interface)

## Directory Structure

```
project/
├── WAV/              # Place your WAV files here
├── FLAC/             # FLAC output (created automatically)
├── MP3/              # MP3 output (created automatically)
├── wav_to_flac.sh    # The conversion script
└── README.md         # This documentation
```

## Usage

### Linux/macOS:
1. Place your WAV files in the `WAV` directory
2. Make the script executable (if not already):
   ```bash
   chmod +x wav_to_flac.sh
   ```
3. Run the script:
   ```bash
   ./wav_to_flac.sh
   ```

### Windows:
1. Place your WAV files in the `WAV` directory
2. Run the script using Git Bash, WSL, or Cygwin:
   ```bash
   bash wav_to_flac.sh
   ```

The script will process all `.wav` files and create corresponding FLAC and MP3 files with all metadata preserved.

## Configuration

Edit the variables at the top of the script to customize encoding settings:

### FLAC Compression
```bash
FLAC_COMPRESSION="-5"
```
Options:
- `--fast` - Fastest encoding (larger files)
- `--best` - Best compression (smaller files)
- `-0` to `-8` - Numeric levels (0=fastest, 8=best compression)

### MP3 Encoding Mode
```bash
MP3_MODE="CBR"        # VBR or CBR
MP3_QUALITY="230"     # Quality setting
```

#### VBR (Variable Bitrate) Settings
- `MP3_QUALITY="0"` - Highest quality (~245kbps average)
- `MP3_QUALITY="2"` - High quality (~190kbps average)
- `MP3_QUALITY="4"` - Standard quality (~165kbps average)
- `MP3_QUALITY="9"` - Lowest quality (~65kbps average)

#### CBR (Constant Bitrate) Settings
- `MP3_QUALITY="320"` - 320 kbps (highest quality)
- `MP3_QUALITY="256"` - 256 kbps
- `MP3_QUALITY="230"` - 230 kbps
- `MP3_QUALITY="192"` - 192 kbps
- `MP3_QUALITY="128"` - 128 kbps

### Other Options
```bash
VERBOSE="false"          # Set to "true" to show detailed encoding output
SET_ALBUM_HITS="true"    # Set to "true" to set album to "Hits year_of_tag"
```

### Example Configurations

**Maximum Quality:**
```bash
FLAC_COMPRESSION="--best"
MP3_MODE="VBR"
MP3_QUALITY="0"
```

**High Quality CBR:**
```bash
FLAC_COMPRESSION="-8"
MP3_MODE="CBR"
MP3_QUALITY="320"
```

**Balanced Quality/Speed:**
```bash
FLAC_COMPRESSION="-5"
MP3_MODE="CBR"
MP3_QUALITY="230"
```

## Output

The script provides detailed progress information:
- File being processed with full path
- Conversion status with output filenames (e.g., "Converting to FLAC", "Converting to MP3")
- Metadata copying status for both formats
- Album tag setting with year detection
- Clear error messages if conversions fail

**Example output:**
```
Processing: WAV/Kim Carnes - Bette Davis Eyes.wav
  Converting to FLAC
  Converting to MP3
  Copying metadata...
    FLAC: Copying tags and artwork...
    Setting album: Hits 1981
    MP3: Copying tags and artwork...
    Setting album: Hits 1981
  Metadata copying completed
```

## Album Tag Feature

The script can automatically set album tags to create compilation albums:

- **If year found in metadata**: Sets album to "Hits 1982" (example)
- **If no year found**: Leaves original album tag unchanged
- **Configuration**: Set `SET_ALBUM_HITS="true"` to enable

## Error Handling

- Checks for required tools before processing
- Validates input directory exists
- Reports conversion failures
- Continues processing other files if one fails
- Preserves foreign metadata during FLAC conversion

## Notes

- WAV files must be in the `WAV` directory
- Output directories (FLAC, MP3) are created automatically
- Both conversions run independently - if one fails, the other continues
- Preserves original WAV files (no deletion)
- Uses `--keep-foreign-metadata` flag to preserve all WAV chunks during FLAC conversion
- Script uses optimized single-command approach for all encoding operations
- Metadata copying handled by unified function for both formats
- Year detection automatically extracts 4-digit years from date tags

## Troubleshooting

**"Command not found" errors:**
- Install missing tools with `brew install flac lame kid3`

**"WAV directory not found":**
- Create a `WAV` directory and place your files there

**Permission errors:**
- Ensure the script is executable: `chmod +x wav_to_flac.sh`
- Check write permissions in the current directory

**Metadata not copying:**
- Ensure your WAV files have embedded metadata
- Verify kid3 can read your WAV files: `kid3-cli -c "select filename.wav" -c "get"`
- Check that kid3-cli has proper file permissions

**FLAC warnings about trailing data:**
- Script uses `--keep-foreign-metadata` to handle this automatically
- No action needed - warnings are expected and handled

**Album not being set:**
- Ensure your WAV files have date/year metadata
- Check date format contains a 4-digit year (1900-2030 range)
- Verify `SET_ALBUM_HITS="true"` in script configuration