#!/bin/bash
#  Script exits here if command-line parameter absent,
#+ with following error message.
#    usage-message.sh: 1: Usage: usage-message.sh ARGUMENT
: ${1?"Usage: dsd2pcm --[argument], or type --help"}
############################################################
# Arguments                                                #
############################################################
if ! ARGS=$(getopt --options="" --longoptions="help,version,license,dff,dsf" -- "$@"); then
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
    echo "Convert DSD to FLAC with FFMPEG"
    echo "Syntax: dsd2pcm --[argument]"
    echo
    echo "options:"
    echo "--help      see help"
    echo "--version   check version"
    echo "--license   view license"
    echo "--dff       convert from DFF to FLAC"
    echo "--dsf       convert from DSF to FLAC"
}
############################################################
# Version                                                  #
############################################################
show.version()
{
   # Display version
   echo "v0.1"
}
############################################################
# License                                                  #
############################################################
show.license()
{
   # Display license
   echo "Copyright (c) 2026 Lucas Z.

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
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
   # Convert dff to flac
for i in *.dff; do ffmpeg -i "$i" -af "lowpass=22050, volume=0dB" -sample_fmt s16 -ar 44100 "${i%.*}.flac"; done
}
############################################################
run.dsf()
{
   # Convert dsf to flac
for i in *.dsf; do ffmpeg -i "$i" -af "lowpass=22050, volume=0dB" -sample_fmt s16 -ar 44100 "${i%.*}.flac"; done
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
    --) shift; break ;;
    *) break ;;
  esac
done
