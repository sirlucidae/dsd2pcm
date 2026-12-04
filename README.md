Bash script to batch convert DSD to PCM using FFMPEG. Compatible with both .DSF and .DFF files.

Instructions:
1) Place script in your $PATH and make it executable
1) Go to directory containing the DSD files
2) Open a terminal at that location
3) Run script by passing an argument depending on the input format
4) Optional; scan replaygain tags and apply gain according to peaks

Dependencies:
ffmpeg (with libsoxr plugin), rsgain (optional)
