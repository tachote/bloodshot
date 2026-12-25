# bloodshot

Pictures of code from the command line. One 4 MB program with its fonts inside, no browser and no
libraries to install: a 60-line file takes 14 ms and 5 MB of memory.

![A TypeScript function on a sunset gradient](docs/images/gradient.png)

It boxes the lines you talk about, blacks out secrets, colors diffs in the language of each file, explains
HTTP exchanges, terminal sessions and web pages step by step, and writes PNG, WebP, SVG, video or straight to the clipboard. It is written in
[Blood](https://blood-lang.org), from [packages](#packages) you can use in your own programs.

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/tachote/bloodshot/main/install.sh | sh
```

It downloads the program for Linux (x86-64 or arm64) or macOS (Apple silicon), checks its SHA-256 and
puts it in `~/.local/bin`. The Linux programs are static, so any distribution runs them. You can also
take them from the [releases](https://github.com/tachote/bloodshot/releases), or
[build it yourself](#develop).

## Use

```sh
bloodshot auth.py -o code.png                                   # a whole file
bloodshot auth.py -m cursor.execute -c 4 -o code.png            # box a text, with 4 lines around it
bloodshot auth.py -H 42:18-41 -L "Hardcoded secret" -o code.png # box columns 18 to 41, and add a caption
bloodshot auth.py -H 40-44 --focus -b none -o code.svg          # fade the rest, on a clear page, as SVG
bloodshot auth.py -o code.webp                                  # a third of the size of the PNG
bloodshot conf.yaml --redact "$SECRET" --redact-keep 4          # hide a value
git diff | bloodshot - --window -b ocean --copy                 # a diff, on the clipboard
git show HEAD:main.go | bloodshot - -t main.go -n 1-40          # standard input
```

`--help` lists every option, `--list-themes` the 24 themes and `--list-languages` the 126 languages.
With no arguments, `bloodshot` lists the code in the current folder and what to do with it.

<p>
  <img src="docs/images/python.png" width="49%" alt="A Python file with two boxed calls">
  <img src="docs/images/diff.png" width="49%" alt="A diff of a Python file and a JavaScript file, each in its own colors">
  <img src="docs/images/go.png" width="49%" alt="A Go file with a title bar, three marks and a caption">
  <img src="docs/images/yaml-redacted.png" width="49%" alt="A YAML file with a hidden key">
</p>

### Marks and secrets

A mark or a redaction that matches nothing stops the run, so you never publish a picture without it.
What `--redact` hides is not drawn and then covered: it is in no pixel and no SVG path, and neither
the wrapping nor the ligatures around it depend on it. The length of the box does tell its length.

### Look

- **Background**: `-b` takes a color (`1e1e2e`), two for a gradient (`ff7e5f-feb47b`), a name (`ocean`,
  `sunset`, `candy`, `forest`, `midnight`, `lavender`, `mint`, `ember`, `slate`, `paper`), a PNG, JPEG or WebP file, or `none`.
- **Themes**: `-T` takes a name, or the `.json` file of any VS Code theme. Bold and italics come with the
  theme, and `--no-styles` leaves them out.
- **Fonts**: JetBrains Mono is built in, and `--font` takes an installed one or a file. Characters it
  lacks, such as CJK and emoji, come from the fonts of your system. `--ligatures` joins `->` and `!=`.
- **Size**: `--scale` goes from 1 to 4. The usual 2 is for high-density screens.

### Your own defaults

Keep options in `~/.config/bloodshot/config`, one per line. The command line wins over them, and the
answer says when they were used:

```
# what my slides use
--theme tokyo-night
--background ocean
--window
```

### From an editor

In Vim or Neovim, select some lines and run:

```vim
:'<,'>w !bloodshot - -t % --copy
```

`--copy` uses `wl-copy` on Wayland, `xclip` on X11, and what macOS and WSL come with.
`bloodshot --completions zsh` prints completions for zsh; bash and fish work too.

## HTTP requests and responses

```sh
bloodshot http capture.http -o http.png \
  -L "Any customer can become an administrator" \
  --note 'session=ana => Ana signs in as a customer' \
  --note 'request:"role" => She adds a field that the form does not have' \
  --note 'response:"role": "admin" => The server stores it'

bloodshot http -r request.http -s response.http -m access_token -o http.png   # a file for each
curl -si https://example.com | bloodshot http - -o http.png                   # either one alone
```

![A request and its response with three numbered marks, explained in order under the picture](docs/images/http.png)

The messages are plain text, as proxies and `curl -i` write them. The picture is made to be understood without
the text around it:

- Each `--note 'PLACE => TEXT'` marks a place with a number and explains it below. The place is a text, or
  `request:` or `response:` and then a text, lines (`response:8-9`) or columns (`response:8:3-20`).
- The bar on top says the method, the address, the status and the type of the answer.
- Header names are always written `Like-This`, with a space after the colon, whatever case they came in: for HTTP
  they are the same. A line that is not a valid header stays as it came, with a warning.
- JSON in one long line is indented. `--raw` leaves it as it came.
- Runs of routine headers, such as `Accept` or `Date`, fold into a row with their names. In a body of more than
  30 lines, only the marks, the lines around them and the ones that hold them stay. Very long lines, as in
  minified HTML, are cut around the marks. `--full` shows everything.
- The response goes under the request when side by side would be too wide to read in a page. `--layout` decides
  otherwise.

`-m`, `--hr` and `--hs` mark without a number, and `--nr` and `--ns` choose the lines of each side. Lines count
as they are drawn, after indenting.

For agents, the answer has the exchange in one line and where each note landed. `--text http.md` also writes the
same evidence as Markdown, with the same lines, marks and notes:

```
image: http.png
size: 1612x1190
text: http.md
summary: PATCH shop.example.com/api/v2/users/1042 → 200 OK
request: 11 of 18 lines
response: 15 of 19 lines
marks: 3
notes[3]{note,message,line,text}:
  "1",request,"10",session=ana
  "2",request,"17","\"role\""
  "3",response,"17","\"role\": \"admin\""
```

## Terminal sessions

```sh
bloodshot term session.txt --note 'uid=0 => The command ran as root' -o term.png
id 2>&1 | bloodshot term - --command id -o id.png
```

![A terminal with two commands, and a box around part of a log line](docs/images/term.png)

It draws a session you saved, in the colors it had, and runs nothing itself. Progress bars and other lines that were
printed over look as they ended. Lines that start with a prompt are commands, colored as shell code: `$ `,
`user@host:~$ `, `PS C:\> ` and others, or yours with `--prompt`. Marks, `--redact`, `-n` and `-c` work as with code.

## Pages

```sh
bloodshot page orders.png --url https://shop.example.com/orders \
  --note '48,246,1554,403 => The site shows her the orders of others' -o page.png
```

![A screenshot of a list of orders in a browser window, with its address and a numbered box](docs/images/page.png)

It sets a screenshot in a browser window with its address. bloodshot opens no page: the screenshot comes from your
browser or its driver, and the address is your word. Places are `X,Y,WIDTH,HEIGHT` in pixels of the screenshot, for
`--note`, `-m`, `--redact` and `--crop`. Without `--url` the window has a title, for an app or any other picture.

## Video

Name the output `.mp4`, and any of the commands above writes a video:

```sh
bloodshot auth.py -m cursor.execute -c 6 -o code.mp4 \
  --note 'request.args => The name comes from the address' \
  --note 'cursor.execute => It goes into the query as it came'
```

It tells the notes in their order, as someone who points at a screen would. The camera goes to the place a note talks
about, a box takes that place while the rest dims, and the words come under the window, for as long as they take to
read. Commands are typed, and their output and the responses come when a note first needs them: the window grows with
them. A long file is no problem, since the camera goes down it. At the end it steps back, with every mark in sight.

`bloodshot film` joins several in one video. Its list is the commands that draw them, one after another:

```sh
bloodshot orders.py -n 8-18 -o 1-code.png \
  --note "'{email}' => It goes into the query as it came"
bloodshot http exchange.http -o 2-http.png \
  --note 'response:"count": 4812 => She gets the orders of every customer'
bloodshot term session.txt -o 3-term.png --note 'line:4 => 4812 is the whole table'
bloodshot page orders.png --url https://shop.example.com/orders -o 4-page.png \
  --note '48,246,1554,403 => The site shows her the orders of others'
```

```sh
sh case.sh                            # a picture per command
bloodshot film case.sh -o case.mp4    # all of them in a video
```

[Watch the video](docs/images/case.mp4) of [this case](docs/case/case.sh). One window pushes the last one away, and
the notes are numbered from the first picture to the last. The file is read, not run: a pipe or a
variable in it is an error. The answer says when each scene starts.

A video is 1920x1080 at 60 frames per second, and `--scale` goes from 1 (960x540) to 4 (3840x2160). It takes the light
behind the window from the theme, or what `-b` says. `--speed 1.5` goes faster. There is no sound and no intro. The
video is H.264, which browsers, phones and chats play,
and it needs no ffmpeg: [`flatmp4`](pkg/flatmp4) writes it.

| The case above, with its four scenes | Time | Memory | Video |
|---|---|---|---|
| bloodshot | **2.0 s** | **276 MB** | 58 s of 1920x1080 at 60 fps, 13.4 MB |
| taker 0.4.0 | 23.0 s | 1077 MB | 30 s of 2422x1040, 1.8 MB |

Median of 7 and 3 runs, on 12 threads. taker does more in its videos, such as voices and subtitles, and its files are
smaller: it encodes with ffmpeg.

## Compared with others

Median of 15 runs and peak memory for the usual picture of each tool with line numbers (Ryzen 5 7600,
Linux x64 under WSL2):

| | 63 lines of Python | 630 lines of Python | PNG of the 63 lines |
|---|---|---|---|
| bloodshot 0.1.0 | **14 ms, 4.6 MB** | **91 ms, 8 MB** | 5.1 Mpx, 361 KB |
| silicon 0.5.2 | 95 ms, 44 MB | 447 ms, 276 MB | 4.0 Mpx, 604 KB |
| taker | 121 ms, 41 MB | 933 ms, 226 MB | 5.1 Mpx, 348 KB |
| germanium 1.2.3 | 214 ms, 46 MB | 1910 ms, 334 MB | 3.2 Mpx, 384 KB |
| codesnap 0.14.0 | 258 ms, 57 MB | 1284 ms, 63 MB | 11.2 Mpx, 2.1 MB |
| freeze 0.2.2 | 1263 ms, 372 MB | 6637 ms, 2.7 GB | 15.3 Mpx, 1.9 MB |

The tools draw at different sizes. With `--scale 4`, bloodshot draws 20 Mpx, more than any of them, in
30 ms. The WebP of the 63 lines takes 20 ms and 103 KB, and the SVG 5 ms. With
a photograph as the background, bloodshot takes 63 ms and 13 MB, and silicon 261 ms and 100 MB.

| | bloodshot | silicon | taker | germanium | codesnap | freeze |
|---|---|---|---|---|---|---|
| Box columns or a text | yes | whole lines | yes | no | whole lines | no |
| Black out secrets | yes | no | yes | no | no | no |
| PNG, WebP, SVG | all | PNG | PNG | PNG | PNG, SVG | all |
| Video | MP4 | no | MP4, WebM, GIF | no | no | no |
| HTTP request and response | yes | no | yes | no | no | no |
| Numbered explanations | yes | no | no | no | no | no |
| Picture as background | yes | yes | no | no | no | no |
| Clipboard | yes | yes | no | yes | yes | no |
| Terminal sessions | saved ones | no | yes | no | yes | yes |
| Screenshots in a browser window | yes | no | yes | no | no | no |

carbon-now-cli is not in the race: it drives a browser that opens carbon.now.sh. The browser alone, with
a blank page, takes 199 ms and 88 MB.

Use something else to run a program and capture it in one go (**taker**, **freeze**, **codesnap**), for a language
that `--list-languages` lacks, or for a page with sliders (Carbon, ray.so).

## Use it from an agent or a script

bloodshot follows [AXI](https://axi.md). It never asks questions, and it answers on standard output in
[TOON](https://toonformat.dev), or in JSON with `--json`:

```
$ bloodshot auth.py -m cursor.execute -c 4 -o code.png
image: code.png
size: 1597x942
lines: 15 of 63
language: python
marks: 2

$ bloodshot auth.py -c 4
error: "--context needs a mark to stand around"
help: "Add `-m \"<text>\"` or `-H <line>`, or choose lines with `-n <from>-<to>`"
```

| Exit status | Meaning |
|---|---|
| 0 | Done |
| 1 | The input lacks what was asked, or a file could not be read or written |
| 2 | Wrong options |

With `-o -`, standard output is the PNG itself. A script that must not depend on your defaults can
pass `--no-config`.

Teach it to your agent with the [skill](skills/bloodshot/SKILL.md):

```sh
npx skills add tachote/bloodshot --skill bloodshot
```

There is no session hook: bloodshot has no state worth adding to every conversation.

## Packages

| Package | What it does | Depends on |
|---|---|---|
| [`flatmp4`](pkg/flatmp4) | Encodes MP4 videos of flat art that holds still or is seen by a camera that moves | |
| [`flatpng`](pkg/flatpng) | Encodes PNGs of flat art, whole or in bands, with or without alpha | `huffman` |
| [`flatwebp`](pkg/flatwebp) | The same for lossless WebP | `huffman` |
| [`huffman`](pkg/huffman) | Makes Huffman codes and writes bits, for encoders | |
| [`truetype`](pkg/truetype) | Reads TrueType and OpenType fonts and draws their glyphs, ligatures included | |
| [`paint`](pkg/paint) | Draws rounded shapes, shadows, gradients, masks and pictures on a CPU canvas | |
| [`codelex`](pkg/codelex) | Highlights 126 languages, line by line | Blood's `syntax` |
| [`jetbrains_mono`](pkg/jetbrains_mono) | JetBrains Mono Regular, Bold and Italic, built into the program | |

None of them needs a capability or C code. Add one with its folder:

```sh
blood pkg add github:tachote/bloodshot@v0.1.0 --name flatpng --path pkg/flatpng
```

[`examples/hello`](examples/hello/hello.blood) puts four of them together:

![The words "Hello from Blood" on a dark card](docs/images/hello.png)

## Limits

- The highlighter goes by spelling, not by parsing, so unusual constructs can get the wrong color.
- Text that is both bold and italic is drawn bold only.
- A video holds 4096 pixels a side and has no transparent page. Its colors have half the resolution of the
  picture, as in nearly every video.
- `bloodshot term` draws the colors of the letters, not backgrounds, bold or underlines. A program that takes the whole
  screen, such as an editor, does not come out as it looked.
- A WebP holds 16383 pixels a side, some 330 lines at the usual size. PNG and SVG go further.
- There is no shaping beyond ligatures: Arabic and Indic scripts, and emoji made of several others, come
  out in pieces.
- Marks and redactions match within one line. Columns count characters after tabs become spaces.
- `bloodshot http` does not decode bodies: decompress them first, as `curl --compressed` does. A secret written
  in another way, such as percent-encoded or in Base64, needs a redaction of its own.
- A `--redact` value stays in your shell history. `--redact-re` can match it without spelling it out.

## Develop

You need [Blood](https://github.com/anomalyco/blood) 0.0.20 and Clang 16 or later.

```sh
blood pkg fetch   # once
blood check
blood test
blood build bloodshot.main -o bin/bloodshot
bin/bloodshot --print-skill > skills/bloodshot/SKILL.md   # after changing app/home.blood
python3 tools/embed_fonts.py   # after replacing a font
```

Pushing a tag such as `v0.1.0` builds and publishes the programs.

## License

[MIT](LICENSE). The fonts have their own: JetBrains Mono is under the
[SIL Open Font License](pkg/jetbrains_mono/OFL.txt), as is IBM Plex Sans, which writes the words of the videos
([license](app/assets/LICENSE-ibm-plex.txt)), and the icons are a subset of Symbols Nerd Font
([Nerd Fonts licenses](app/assets/LICENSE-nerd-fonts.txt)). Part of the themes and the icon table come
from [taker](https://github.com/tachote/taker).
