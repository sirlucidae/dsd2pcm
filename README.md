Bash script to simplify batch conversion of DSD to PCM using FFMPEG, supporting both .DSF and .DFF formats. Can also provide functionality with the help of other command line utilities; sacd_extract to split an ISO into individual DSD tracks, rsgain to calculate and apply gain after conversion.

Instructions:
1) Place script in your $PATH and make it executable
2) Go to directory containing the source files
3) Open a terminal at that location
4) Run script by passing an argument depending on the input format

Type dsd2pcm.sh --help to see a complete list of options.

Dependencies:
* ffmpeg (with libsoxr plugin)
* rsgain (optional)
* sacd_extract (optional)
