# flatmp4

An MP4 (H.264) encoder for flat pictures, such as slides, code or diagrams, that hold still or are seen by a camera that
moves. It is pure Blood (`caps: []`) and needs no ffmpeg.

Who draws a picture knows how it moves, so it says so and nothing is searched. A frame equal to the last one takes some
ten bytes and no work.

```sh
blood pkg add github:tachote/bloodshot@v0.1.0 --name flatmp4 --path pkg/flatmp4
```

## A video

Fill a `Frame` with rows from the top, as many at a time as you like. Pixels are sRGB, one `u32` each: `0xBBGGRR`.
Then show it, and say for how many frames it stays.

```blood
let red = flatmp4.Frame.new(640, 360)
let blue = flatmp4.Frame.new(640, 360)
for _ in 0..360u64 {
    red.rows(Vec.filled(640, 0x2626dcu32))
    blue.rows(Vec.filled(640, 0xeb6325u32))
}
let e = flatmp4.Encoder.new(640, 360, 30, 0)
e.show(red, 0, [], .Rest, true)
e.hold(29)
e.show(blue, 1, [], .Rest, true)
e.hold(29)
let file = e.finish()
```

A `true` at the end makes a key frame, where a player can start.

## Things that move

`show` takes any `Painter`, which paints a picture strip by strip right into the planes of the video. A `Motion` says
where what is in an area was in the last picture, with a scale for zooms. Pictures on their way to another one can be
`.Slow` or `.Fast`, which take fewer bytes than those that `.Rest`.

```blood
// The picture comes from 8 pixels to the right.
let moves = [flatmp4.Motion { x0: 0.0, y0: 0.0, x1: 640.0, y1: 360.0, scale: 1.0, dx: 8.0, dy: 0.0 }]
let slide = flatmp4.Frame.new(640, 360)
slide.rows(Vec.filled(640 * 360, 0x2626dcu32))
let e = flatmp4.Encoder.new(640, 360, 60, 0)
e.show(slide, 0, [], .Rest, true)
e.show(slide, 1, moves, .Fast, false)
let file = e.finish()
```

## On several threads

A video can be made in parts at the same time. Number them from 0 in `Encoder.new`, start each one with a key frame, end
it with `cut`, and join them with `append`.

The video is Constrained Baseline in 4:2:0 and BT.709, at a constant pace and with its index first. The pictures that
stay come out within a few levels of the given ones in brightness.

## When not to use it

- It does not look for motion, so what moves without a `Motion` comes out huge.
- Files are several times those of x264, which looks harder and has better codes.
- Colors have half the resolution, as in nearly every video: thin colored lines look softer.
- There is no sound.
- `fits` tells whether a size is within what players take: 4096 pixels a side.
