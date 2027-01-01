# Homebrew tap

Install Niklas Heer's command-line tools and Mac apps with [Homebrew](https://brew.sh).

![Terminal session: brew tap niklas-heer/tap adds the tap, brew trust allows it, and brew desc lists its 14 formulae with a one-line description of each.](assets/terminal.png)

Browse [formulae for macOS and Linux](https://packages.nheer.io/#brew) or [Mac app casks](https://packages.nheer.io/#cask) and copy the install command.

## Usage

Install a formula (command-line tool) or cask (Mac app) by its full name. Homebrew adds the tap on first use and trusts only the package you install:

```bash
brew install niklas-heer/tap/tdx
brew install --cask niklas-heer/tap/focal
```

To use a short name such as `tdx`, add the tap and trust that formula. Homebrew 6 and newer refuse to load packages you have not trusted:

```bash
brew tap niklas-heer/tap
brew trust --formula niklas-heer/tap/tdx
brew install tdx
```

To trust every current and future package in the tap instead, run `brew trust niklas-heer/tap`.

Update with `brew update && brew upgrade`.

## Packages

### Formulae for macOS and Linux

| Formula | What it does |
| :--- | :--- |
| [`besuch`](#besuch) | Run small scripts from GitHub and choose what they may do |
| [`kindred`](#kindred) | Deprecated: the earlier command-line tool of Kindred, a family tree app |
| [`kipferl`](#kipferl) | Bake Python command-line apps into fast standalone binaries |
| [`latchrun`](#latchrun) | Local command sessions with scoped credentials |
| [`morrow`](#morrow) | Tiny, statically typed, sandboxed language you can embed |
| [`quirl`](#quirl) | Shell with Bash-familiar commands, typed data pipelines and Lua extensions |
| [`repot`](#repot) | Keep Git repositories organised, current and portable |
| [`sceno`](#sceno) | Declarative architecture diagrams and slide decks from KDL |
| [`sideporch`](#sideporch) | Small, self-hosted team chat that ships as one binary |
| [`tdx`](#tdx) | Your todos, in Markdown, at terminal speed |
| [`vrdx`](#vrdx) | Engineering decisions in portable Markdown |
| [`yearwood`](#yearwood) | Embedded database with writable branches and replayable history |
| [`zdeck`](#zdeck) | Interactive Bash and Zsh prompt with completions and task discovery |
| [`zeile`](#zeile) | The command-line tool of the Zeile code editor, without the Mac app |

### Casks for Mac apps

| Cask | What it does |
| :--- | :--- |
| [`focal`](#focal) | Focused Markdown editor with live rendering, opened from the terminal |
| [`keywink`](#keywink) | Command launcher with memorable key sequences and an on-screen key guide |
| [`spokn`](#spokn) | Text-to-speech reader with karaoke-style highlighting |
| [`takewise`](#takewise) | Record voiceover narration over a finished film, line by line |
| [`zeile`](#zeile) | GPU-rendered code editor with its `zeile` command |

## Morrow

A tiny, statically typed, deterministic, sandboxed language you can embed in 17 host languages or run as capability-gated standalone scripts.

```bash
brew install niklas-heer/tap/morrow
```

Installs the `morrow` CLI (including compiler, stdlib, and LSP), C99 and C++20 headers, `libmorrow_ffi`, and the `std/*.mr` modules for macOS and GNU/Linux on ARM64 and x86-64. The Linux binaries need glibc 2.39 or newer. `brew install --HEAD niklas-heer/tap/morrow` builds from source. See [morrow-lang.org](https://morrow-lang.org).

The **Update Morrow** workflow checks published stable releases hourly or on manual dispatch. It renders the formula from the release's `SHA256SUMS`, tests installation on macOS and Linux (ARM64 and x86-64), and opens an update PR. Merge that PR to publish the formula.

## Besuch

Run small scripts from GitHub and choose what they may do on your computer.

```bash
brew install niklas-heer/tap/besuch
```

Native binaries for macOS and Linux, on ARM64 and x86-64. On Linux,
`besuch` is static. The program for its windows needs glibc 2.35 or newer; on older
systems, Besuch asks in the terminal. See the
[Besuch guide](https://github.com/morrow-lang/besuch#readme).

The **Update Besuch** workflow checks published stable releases hourly or on manual
dispatch. It renders the formula from the release's `SHA256SUMS`, runs a script and
builds an app on macOS and Linux, and opens an update PR. Merge that PR to publish
the formula.

## vrdx

Engineering decisions in Markdown, with a local graph dashboard and AI-friendly CLI.

```bash
brew install niklas-heer/tap/vrdx
```

Native binaries for macOS 15+ and GNU/Linux with glibc 2.28+, on ARM64 and x86-64.
No Rust toolchain is needed. See the [vrdx guide](https://github.com/niklas-heer/vrdx#readme).

The **Update vrdx** workflow checks published stable releases hourly or on manual
dispatch. It validates all four checksums and tests installation on each platform
before opening an update PR. Merge that PR to publish the formula; failed checks
leave the previous version available.

## repot

Keep every Git repository on your machine organised, current and portable.

```bash
brew install niklas-heer/tap/repot
```

Native binaries for macOS and GNU/Linux, on ARM64 and x86-64, with shell
completions. `brew install --HEAD niklas-heer/tap/repot` builds from source. See
the [repot guide](https://github.com/niklas-heer/repot#readme).

The **Update repot** workflow checks published stable releases hourly or on manual
dispatch. It renders the formula from the release's `SHA256SUMS`, tests installation
on Apple silicon macOS and on Linux (ARM64 and x86-64), and opens an update PR. Merge that PR to publish the formula.

## Sideporch

A small, self-hosted team chat: channels, direct messages, threads, search, file
uploads, push notifications, Slack-compatible webhooks and Lua automations.

```bash
brew install niklas-heer/tap/sideporch
brew services start niklas-heer/tap/sideporch   # optional: run it in the background
```

Native binaries for macOS and Linux, on ARM64 and x86-64. The Linux binaries are
fully static (musl), so they need no particular glibc. The background service keeps
its data in `$(brew --prefix)/var/sideporch`. Open `http://127.0.0.1:8080` and create
the admin account; `sideporch setup-link --data "$(brew --prefix)/var/sideporch"`
prints the setup link, which is a one-time secret when the server runs with
`--require-setup-link`. See the
[Sideporch guide](https://github.com/niklas-heer/sideporch#readme).

The **Update Sideporch** workflow checks published stable releases hourly or on
manual dispatch. It renders the formula from the release's `SHA256SUMS`, tests
installation and a running server on each platform, and opens an update PR. Merge
that PR to publish the formula.

## Kindred

Kindred 2 is a web app that runs with Docker, so it is not in this tap. Follow
the [self-hosting guide](https://github.com/niklas-heer/kindred/blob/main/docs/self-host.md)
to install it.

The `kindred` formula still installs 0.1.0, the earlier command-line tool that
builds a family graph from Markdown notes. It is deprecated and gets no updates.
Its Linux x86-64 binary requires host glibc 2.35 or newer.

## Kipferl

Write a command-line tool in Python and ship it as one file. The people who use it
need no Python installation.

```bash
brew install niklas-heer/tap/kipferl
```

Native binaries for macOS and Linux, on ARM64 and x86-64. See
[kipferl.dev](https://kipferl.dev) for the documentation and a demo in the browser.

Each Kipferl release opens an update PR here. Merge that PR to publish the formula.

## Quirl

A shell with Bash-familiar commands, typed data pipelines and Lua extensions.

```bash
brew install niklas-heer/tap/quirl
```

Native binaries for macOS and GNU/Linux with glibc 2.28+, on ARM64 and x86-64. See
[quirl.dev](https://www.quirl.dev/) for the documentation and a demo in the browser.

Each Quirl release opens an update PR here. Merge that PR to publish the formula.

## Latchrun

Local command sessions with scoped credentials, redacted output, and usage analytics.

```bash
brew install niklas-heer/tap/latchrun
```

Requires macOS 15 or newer, or GNU/Linux with host glibc 2.28 or newer.

See the [Latchrun documentation](https://github.com/niklas-heer/latchrun#readme) for profiles, providers, and optional OS sandbox requirements.

## Sceno

Declarative architecture diagrams and slide decks from KDL.

```bash
brew install niklas-heer/tap/sceno
```

Native binaries for macOS 13+ and Linux, on ARM64 and x86-64. See the
[Sceno guide](https://github.com/niklas-heer/sceno#readme).

The **Update sceno** workflow checks published stable releases hourly or on manual
dispatch. It renders the formula from the release's `SHA256SUMS`, tests installation
on macOS and Linux (ARM64 and x86-64), and opens an update PR. Merge that PR to
publish the formula.

## tdx

Markdown todos at terminal speed.

```bash
brew install niklas-heer/tap/tdx
```

## Yearwood

Replay decisions on a writable database branch while keeping the original history.

```bash
brew install niklas-heer/tap/yearwood
yearwood pricing shop.db refunds.html
```

Open `refunds.html` to compare discount policies. Use fresh paths and disposable data.
The [Yearwood CLI](https://github.com/niklas-heer/yearwood#readme) runs on macOS 15 or later
and Linux, on ARM64 and x86-64. Linux ARM64 needs glibc 2.39 or later.
The hourly update workflow checks release digests
and tests all four installations before it opens a pull request.

## zdeck

An interactive Bash and Zsh prompt with completions and task discovery. Keep your shell configuration, aliases and functions, and get searchable history, fuzzy file search and themes in the same place.

```bash
brew install niklas-heer/tap/zdeck
```

Native binaries for macOS (Apple silicon on macOS 11+ and Intel on macOS 10.12+) and GNU/Linux with glibc 2.28+, on ARM64 and x86-64. `brew install --HEAD niklas-heer/tap/zdeck` builds from source. See [zdeck.nheer.io](https://zdeck.nheer.io) for a demo, or the [zdeck guide](https://github.com/niklas-heer/zdeck#readme).

The **Update zdeck** workflow checks published stable releases hourly or on manual dispatch. It renders the formula from the release's `SHA256SUMS`, tests installation on macOS and Linux (ARM64 and x86-64), and opens an update PR. Merge that PR to publish the formula.

## Zeile

Install the signed app and its `zeile` command on Apple silicon with macOS 14 or newer.

```bash
brew install --cask niklas-heer/tap/zeile
```

For the CLI alone on Apple silicon or Linux x86-64 with glibc 2.39+, use `brew install --formula niklas-heer/tap/zeile`. Choose one package because both provide the same command. Both include offline examples. Run `zeile plugin catalog` to see them.

The Zeile workflow checks GitHub releases hourly. It verifies all three downloads against the release checksums, tests both packages and merges the verified update through a pull request. Run `brew upgrade --cask zeile` or `brew upgrade --formula zeile` for the package you installed.

## Keywink

Command launcher with memorable key sequences and an on-screen key guide.

```bash
brew install --cask niklas-heer/tap/keywink
```

Requires macOS 13 or newer; runs natively on Apple silicon and Intel.

## Spokn

Text-to-speech reader with karaoke-style highlighting.

```bash
brew install --cask niklas-heer/tap/spokn
```

Requires macOS 14 or newer on Apple silicon.

## Focal

Focused Markdown editor with live rendering, opened from the terminal.

```bash
brew install --cask niklas-heer/tap/focal
```

Requires macOS 14 or newer on Apple silicon. The cask links the `focal` command,
so `focal notes.md` and `focal .` work right away.

Keywink, Spokn and Focal are notarized and update themselves through Sparkle, so the casks set
`auto_updates` and `brew upgrade` leaves them alone unless you pass `--greedy`.
The **Casks** workflow reads each app's appcast hourly, then bumps, audits,
installs, and checks the new release with Gatekeeper before opening an update PR.

## Takewise

Record voiceover narration over a finished film, line by line: a karaoke-style
teleprompter timed to the film, several takes per line, word checks with
whisper.cpp, and a CLI that agents can drive.

```bash
brew install --cask niklas-heer/tap/takewise
takewise models install   # the speech model, 1.5 GB
```

Requires macOS 14 or newer on Apple silicon. The cask installs `whisper-cpp` and
`ffmpeg` and links the `takewise` command. Takewise is notarized but has no update
feed of its own: `brew upgrade --cask takewise` updates it. The **Casks** workflow
finds new GitHub releases hourly and checks them the same way as the apps above.

## License

The formulae, casks and scripts in this repository are available under the [MIT License](LICENSE). Each installed program keeps its own license.
