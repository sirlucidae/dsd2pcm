#!/bin/bash
# Script exits here if command-line parameter absent, with following error message;
# usage-message.sh: 1: Usage: usage-message.sh ARGUMENT
: ${1?"Usage: dsd2pcm --[argument], or type --help"}
############################################################
# Arguments                                                #
############################################################
if ! ARGS=$(getopt --options="" --longoptions="help,version,license,dff,dsf,gain,extract" -- "$@"); then
echo "error" >&2
exit 1
fi
eval set -- "$ARGS"
############################################################
# Help                                                     #
############################################################
get.help()
{
  # Display help
  echo "Script to simplify conversion of DSD to PCM"
  echo "Syntax: dsd2pcm --[argument]"
  echo
  echo "options:"
  echo "--help      see this help"
  echo "--version   check software version"
  echo "--license   view software license"
  echo "--dff       convert from .DFF to .FLAC using ffmpeg"
  echo "--dsf       convert from .DSF to .FLAC using ffmpeg"
  echo "--gain      calculate volume and apply gain using rsgain"
  echo "--extract   output tracks from .ISO using sacd_extract"
}
############################################################
# Version                                                  #
############################################################
show.version()
{
  # Display version
  echo "v0.3"
}
############################################################
# License                                                  #
############################################################
show.license()
{
  # Display license
  echo "THE SOFTWARE IS PROVIDED 'AS IS', WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE."
}
############################################################
# Format 1                                                 #
############################################################
run.dff()
{
  # Make output folder
mkdir -p "./converted"
  # Invoke ffmpeg and convert DFF to FLAC
  # Note to self: tell ffmpeg to use the SoX Resampler (libsoxr)
for i in *.dff; do ffmpeg -i "$i" -af "aresample=resampler=soxr, lowpass=frequency=22050, volume=0dB" -sample_fmt s16 -ar 44100 "./converted/${i%.*}.flac"; done
echo "Script finished! Output can be found in; $PWD/converted"
}
############################################################
# Format 2                                                 #
############################################################
run.dsf()
{
  # Make output folder
mkdir -p "./converted"
  # Invoke ffmpeg and convert DSF to FLAC
  # Note to self: tell ffmpeg to use the SoX Resampler (libsoxr)
for i in *.dsf; do ffmpeg -i "$i" -af "aresample=resampler=soxr, lowpass=frequency=22050, volume=0dB" -sample_fmt s16 -ar 44100 "./converted/${i%.*}.flac"; done
echo "Script finished! Output can be found in; $PWD/converted"
}
############################################################
# Volume                                                   #
############################################################
run.gain()
{
  # Prompt user to confirm correct working directory
echo "Current working directory: $PWD"
read -p "Is this the directory containing the source files? (y/n): " confirm
if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
    echo "Operation aborted!"
    exit 1
fi
echo "Proceeding..."
# Invoke rsgain to calculate album volume
rsgain easy ./converted
  # Directory containing input (defaults to current directory)
TARGET_DIR="${1:-}"
  # Directory containing output
OUT_DIR="${TARGET_DIR}/normalized"
mkdir -p "$OUT_DIR"
  for file in "$TARGET_DIR"/converted/*.flac; do
  # Fetch REPLAYGAIN_ALBUM_GAIN tags (case insensitive)
gain=$(ffprobe -v quiet -show_entries "format_tags=replaygain_album_gain:stream_tags=replaygain_album_gain" -of "default=noprint_wrappers=1:nokey=1" "$file" | head -n 1 | tr -d ' dB\r')
  if [[ -z "$gain" ]]; then
echo "Skipping $(basename "$file"): No REPLAYGAIN_ALBUM_GAIN tag found."
  continue
  fi
echo "Applying ${gain}dB album gain to $(basename "$file")..."
  # Apply volume filter, strip all REPLAYGAIN tags
ffmpeg -v error -y -i "$file" -af "volume=${gain}dB" -sample_fmt s16 -ar 44100 -metadata replaygain_album_gain="" -metadata replaygain_album_peak="" -metadata replaygain_track_gain="" -metadata replaygain_track_peak="" "${OUT_DIR}/$(basename "$file")"
  done
echo "Script finished! Output can be found in; $PWD/normalized"
}
############################################################
# Source                                                   #
############################################################
run.extract()
{
  # Invoke sacd_extract and output DSF tracks from ISO
  # Note to self: sacd_extract automatically makes destination folders
  for discname in *.iso; do
  sacd_extract -i "$discname" -2 -s -c
  done
echo "Script finished! Output can be found in a sub-folder."
}
############################################################
# Options                                                  #
############################################################
  # Assign functions to parameters
  # Note to self: update Help section when updating these
  while true; do
  case "$1" in
--help) get.help; shift ;;
--version) show.version; shift ;;
--license) show.license; shift ;;
--dff) run.dff; shift ;;
--dsf) run.dsf; shift ;;
--gain) run.gain; shift ;;
--extract) run.extract; shift ;;
--) shift; break ;;
*) break ;;
  esac
  done
