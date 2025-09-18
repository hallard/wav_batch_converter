#!/bin/bash

# Script to convert WAV files to FLAC and MP3, copying tags using kid3
# Usage: ./wav_to_flac.sh

WAV_DIR="WAV"
FLAC_DIR="FLAC"
MP3_DIR="MP3"

# Encoding parameters - change these to adjust quality/compression
FLAC_COMPRESSION="--best"   # Options: --fast, --best, -0 to -8 (0=fast, 8=best)
MP3_MODE="CBR"              # Options: VBR or CBR
MP3_QUALITY="320"           # For VBR: 0-9 (0=best quality), For CBR: bitrate (128,192,256,320)


# Verbosity options
VERBOSE="false"          # Set to "true" to increase log output from encoding tools

# Album options
SET_ALBUM_HITS="true"    # Set to "true" to set album to "Hits year_of_tag" 

# Check if WAV directory exists
if [ ! -d "$WAV_DIR" ]; then
    echo "Error: WAV directory not found"
    exit 1
fi

# Create output directories if they don't exist
mkdir -p "$FLAC_DIR"
mkdir -p "$MP3_DIR"

# Check if required tools are installed
if ! command -v flac &> /dev/null; then
    echo "Error: flac command not found. Please install FLAC encoder."
    exit 1
fi

if ! command -v lame &> /dev/null; then
    echo "Error: lame command not found. Please install LAME MP3 encoder."
    exit 1
fi

if ! command -v kid3-cli &> /dev/null; then
    echo "Error: kid3-cli command not found. Please install kid3."
    exit 1
fi

# Function to copy metadata and set album
copy_metadata() {
    local format="$1"
    local output_file="$2"

    echo "    $format: Copying tags and artwork..."
    kid3_output=""
    [ "$VERBOSE" = "false" ] && kid3_output=">/dev/null 2>&1"
    eval "kid3-cli -c \"select \\\"$wav_file\\\"\" -c \"copy\" -c \"select \\\"$output_file\\\"\" -c \"paste\" $kid3_output"

    if [ "$SET_ALBUM_HITS" = "true" ]; then
        song_year=$(kid3-cli -c "select \"$output_file\"" -c "get date" 2>/dev/null | tail -1 | grep -o '[0-9]\{4\}' | head -1)
        if [ -n "$song_year" ] && [ "$song_year" != "" ]; then
            album_title="Hits ${song_year}"
            echo "    Setting album: $album_title"
            kid3-cli -c "select \"$output_file\"" -c "set album \"$album_title\""
        else
            echo "    No year found, leaving album untouched"
        fi
    fi
}

# Process each WAV file
for wav_file in "$WAV_DIR"/*.wav; do
    # Check if there are actually WAV files
    if [ ! -f "$wav_file" ]; then
        echo "No WAV files found in $WAV_DIR directory"
        exit 0
    fi

    # Get filename without path and extension
    basename=$(basename "$wav_file" .wav)
    flac_file="$FLAC_DIR/${basename}.flac"
    mp3_file="$MP3_DIR/${basename}.mp3"

    echo "Processing: $wav_file"


    # Convert WAV to FLAC
    echo "  Converting to FLAC"
    flac_silent=""
    [ "$VERBOSE" = "false" ] && flac_silent="--silent"
    flac $FLAC_COMPRESSION --verify --keep-foreign-metadata $flac_silent "$wav_file" -o "$flac_file"
    flac_success=$?

    # Convert WAV to MP3
    echo "  Converting to MP3"
    lame_quiet=""
    lame_mode=""
    [ "$VERBOSE" = "false" ] && lame_quiet="--quiet"
    [ "$MP3_MODE" = "VBR" ] && lame_mode="-V" || lame_mode="-b"
    lame ${lame_mode}${MP3_QUALITY} $lame_quiet "$wav_file" "$mp3_file"
    mp3_success=$?

    # Copy tags if conversions were successful
    if [ $flac_success -eq 0 ] || [ $mp3_success -eq 0 ]; then
        echo "  Copying metadata..."

        # Copy tags to FLAC if conversion was successful
        [ $flac_success -eq 0 ] && copy_metadata "FLAC" "$flac_file" || echo "    Error: Failed to convert to FLAC"

        # Copy tags to MP3 if conversion was successful
        [ $mp3_success -eq 0 ] && copy_metadata "MP3" "$mp3_file" || echo "    Error: Failed to convert to MP3"

        echo "  Metadata copying completed"
    else
        echo "  Error: Both conversions failed for $wav_file"
    fi

    echo ""
done

echo "All files processed!"