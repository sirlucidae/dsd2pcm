#!/bin/bash
#  Script exits here if command-line parameter absent,
#+ with following error message.
#    usage-message.sh: 1: Usage: usage-message.sh ARGUMENT
: ${1?"Usage: dsd2pcm --[argument], or type --help"}
############################################################
# Arguments                                                #
############################################################
if ! ARGS=$(getopt --options="" --longoptions="help,version,license,dff,dsf,gain" -- "$@"); then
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
    echo "Convert DSD to PCM with FFMPEG"
    echo "Syntax: dsd2pcm --[argument]"
    echo
    echo "options:"
    echo "--help      see help"
    echo "--version   check version"
    echo "--license   view license"
    echo "--dff       convert from DFF to FLAC"
    echo "--dsf       convert from DSF to FLAC"
    echo "--gain      scan volume and apply gain"
}
############################################################
# Version                                                  #
############################################################
show.version()
{
   # Display version
   echo "v0.2"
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
# Convert                                                  #
############################################################
run.dff()
{
# create output folder
mkdir -p "./converted"
# convert dff to flac
for i in *.dff; do ffmpeg -i "$i" -af "aresample=resampler=soxr, lowpass=frequency=22050, volume=0dB" -sample_fmt s16 -ar 44100 "./converted/${i%.*}.flac"; done
echo "Script finished!"
}
############################################################
run.dsf()
{
# create output folder
mkdir -p "./converted"
# convert dsf to flac
for i in *.dsf; do ffmpeg -i "$i" -af "aresample=resampler=soxr, lowpass=frequency=22050, volume=0dB" -sample_fmt s16 -ar 44100 "./converted/${i%.*}.flac"; done
echo "Script finished!"
}
############################################################
run.gain()
{
rsgain easy ./converted
# Directory containing your album files (defaults to current directory)
TARGET_DIR="${1:-./converted}"
OUT_DIR="${TARGET_DIR}/normalized"
mkdir -p "$OUT_DIR"
for file in "$TARGET_DIR"/*.flac; do
    # Extract the REPLAYGAIN_ALBUM_GAIN tag (handles uppercase/lowercase tags)
    gain=$(ffprobe -v quiet -show_entries "format_tags=replaygain_album_gain:stream_tags=replaygain_album_gain" \
           -of "default=noprint_wrappers=1:nokey=1" "$file" | head -n 1 | tr -d ' dB\r')
    if [[ -z "$gain" ]]; then
        echo "Skipping $(basename "$file"): No REPLAYGAIN_ALBUM_GAIN tag found."
        continue
    fi
    echo "Applying ${gain}dB album gain to $(basename "$file")..."
    # Apply the volume filter and strip old ReplayGain tags so players don't double-apply them
    ffmpeg -v error -y -i "$file" -af "volume=${gain}dB" -sample_fmt s16 -ar 44100 -metadata replaygain_album_gain="" -metadata replaygain_album_peak="" -metadata replaygain_track_gain="" -metadata replaygain_track_peak="" "${OUT_DIR}/$(basename "$file")"
done
echo "Script finished!"
}
############################################################
# Options                                                  #
############################################################
# Get options
while true; do
  case "$1" in
    --help) get.help; shift ;;
    --version) show.version; shift ;;
    --license) show.license; shift ;;
    --dff) run.dff; shift ;;
    --dsf) run.dsf; shift ;;
    --gain) run.gain; shift ;;
    --) shift; break ;;
    *) break ;;
  esac
done
