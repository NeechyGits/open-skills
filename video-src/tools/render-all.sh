#!/bin/sh
# Render the 4K master in batches (nice 10, two at a time). Output: out/master-4k.mov. Run from video-src/src.
cd "$(dirname "$0")/../src" || exit 1
BR=${BITRATE:-16000000}; export BITRATE=$BR
mkdir -p ../out/seg
END=$(./render timeline | awk '/^total/{print $2}')
./render audio ../out/master.wav
seg() { nice -n 10 ./render segment ../out/seg/s$1.mov $2 $3 > ../out/seg/s$1.log 2>&1; }
seg 0 0 65 & seg 1 65 130 & wait
seg 2 130 195 & seg 3 195 260 & wait
seg 4 260 end
nice -n 10 ./render assemble ../out/master-4k.mov ../out/master.wav ../out/seg/s0.mov ../out/seg/s1.mov ../out/seg/s2.mov ../out/seg/s3.mov ../out/seg/s4.mov
echo DONE
