# The Archive

[The source illustration](plate.png) depicts a moonlit archive with three tiers of lancet windows and a stained-glass drop. It was generated for Hemocortex with the [Vampiric castle](https://github.com/maplepreneur/vampiric.dev/blob/f8b0d7e741d312e3db3c7ab4105ade9e029f67e1/site/art/castle.png) as a style reference.

[The renderer](main.blood) draws two bats with articulated wings, the heartbeat in the glass, flickering lanterns, stars and reflections. Its coordinates match the original 1672 × 941 plate. All three silent 12-second loops run at 24 fps, with each corresponding still taken from the first frame.

## Rebuild

Use Blood 0.0.24, Bash and FFmpeg with libwebp and libx264. From the repository root, run the checks and export all six files. The script uses about 1.4 GB of temporary space.

```sh
(cd tools/archive && blood check --frozen && blood lint && blood test && blood test --engine native)
tools/archive/render.sh
```

[The output directory](../../public/brand/wallpaper/) contains the 3840 × 2160 desktop pair (`archive.png`, `archive.mp4`), 2160 × 3840 phone pair (`archive-portrait.png`, `archive-portrait.mp4`) and 1672 × 940 website pair (`scene.webp`, `scene.mp4`). The desktop and portrait exports use Lanczos scaling. The phone crop frames the two bats and the tower. The web export drops the last row for even video dimensions. The website uses the smaller pair so visitors download the wallpapers only on request.

The tests compare raw frames one period apart and check that the first two frames differ. To check all three MP4 exports, look for a single H.264 video stream with 288 frames and Rec. 709 colour, then verify that decoding succeeds across the loop boundary.

```sh
for file in public/brand/wallpaper/*.mp4; do
  ffprobe -v error -show_streams "$file"
  ffmpeg -v error -xerror -stream_loop 1 -i "$file" -frames:v 289 -f null -
done
```
