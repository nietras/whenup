# whenup - Windows Hotkey Event-to-Notification UI Profiler

`whenup` is a no-CRT Windows profiler for measuring how long Windows shell UI
takes to open. It doesn't launch, profile, or terminate the processes hosting
that UI.

![A cheerful cursor timing a pop-up: when up?](whenup.png)

For profiling Windows application startup, see [wassup](https://github.com/nietras/wassup).

## Usage

```powershell
.\whenup.exe run
.\whenup.exe start -n 10 -c
.\whenup.exe quick-settings -n 5 --close
.\whenup.exe search -n 5 -c
.\whenup.exe notification-center -t 1
```

| Preset | Shortcut | Readiness |
| --- | --- | --- |
| `run` | Win+R | Run is visible and foreground |
| `start` | Tap Win | The Start surface is visible and uncloaked |
| `quick-settings` | Win+A | Quick Settings is visible and uncloaked |
| `search` | Win+Q | Search is visible, uncloaked, and foreground |
| `notification-center` | Win+N | Notification Center is visible, uncloaked, and foreground |

`ReadyUs` is measured from just before injecting the shortcut to observing the
matching surface. `ComposedUs` additionally waits for the next DWM composition
frame. The same per-run timeout bounds that wait. `whenup` uses WinEvents and a
periodic window check as a fallback. The timings include input dispatch and
observation or composition delay, not animation completion or readiness to
type. `ComposedUs` does not prove that the matched surface supplied that
particular frame. Repeated trials usually measure opening a surface in a warm
host.

Run on an interactive Windows 11 desktop with the target closed, and avoid
interacting with the desktop during measurement. Presets match the shell host
and window class, which can change across Windows builds. By default the target
stays open. `-c`/`--close` is required for multiple runs: it dismisses the
surface with Esc (or a second Win tap for Start) only if focus is still with
the observed surface or Start's Search host, then waits until the surface is
closed (Run) or hidden (the other presets) and no longer holds the foreground.
For Run, `whenup` also waits for the dialog thread to exit. By default, trials
are spaced at least 100 ms apart after dismissal to avoid measuring immediate
reopens. `-i N`/`--interval N` sets this gap in milliseconds for any preset.
The gap is not part of `ReadyUs`.

A failed trial stops the run. The Markdown table reports `Success`, `Timeout`,
or `Failure`; a readiness time is retained when dismissal fails after it was
observed. Failure details go to stderr. Use `-h`/`--help` to list options.

## Build and test

Run from a Visual Studio Developer PowerShell with the C++ build tools and
Windows SDK installed:

```powershell
.\build.ps1
```

On an interactive Windows 11 desktop, run `.\test.ps1` to measure all five
presets. The script sends hotkeys and dismisses the resulting surfaces.

Example output from `.\test.ps1`:

```text
# Run

| Run  | Status  | ReadyUs    | ComposedUs |
| ---: | :------ | ---------: | ---------: |
|    1 | Success |      26025 |      28885 |
|    2 | Success |      21765 |      33266 |
|    3 | Success |      22523 |      27962 |
|    4 | Success |      22768 |      23581 |
|    5 | Success |      23469 |      24425 |
| Min  | -       |      21765 |      23581 |
| Mean | -       |      23310 |      27623 |
| Max  | -       |      26025 |      33266 |

# Start

| Run  | Status  | ReadyUs    | ComposedUs |
| ---: | :------ | ---------: | ---------: |
|    1 | Success |      16028 |      25418 |
|    2 | Success |      17568 |      27994 |
|    3 | Success |      15359 |      24757 |
|    4 | Success |      24731 |      36696 |
|    5 | Success |      21809 |      31519 |
| Min  | -       |      15359 |      24757 |
| Mean | -       |      19099 |      29276 |
| Max  | -       |      24731 |      36696 |

# Quick Settings

| Run  | Status  | ReadyUs    | ComposedUs |
| ---: | :------ | ---------: | ---------: |
|    1 | Success |       2902 |       6047 |
|    2 | Success |       2754 |       8878 |
|    3 | Success |       2699 |      17264 |
|    4 | Success |       2814 |      11957 |
|    5 | Success |       2500 |       3630 |
| Min  | -       |       2500 |       3630 |
| Mean | -       |       2733 |       9555 |
| Max  | -       |       2902 |      17264 |

# Search

| Run  | Status  | ReadyUs    | ComposedUs |
| ---: | :------ | ---------: | ---------: |
|    1 | Success |       9730 |      11795 |
|    2 | Success |       6849 |      13977 |
|    3 | Success |       6828 |      22492 |
|    4 | Success |       6594 |      14837 |
|    5 | Success |       6022 |      20836 |
| Min  | -       |       6022 |      11795 |
| Mean | -       |       7204 |      16787 |
| Max  | -       |       9730 |      22492 |

# Notification Center

| Run  | Status  | ReadyUs    | ComposedUs |
| ---: | :------ | ---------: | ---------: |
|    1 | Success |      40709 |      51310 |
|    2 | Success |      39065 |      51294 |
|    3 | Success |      31521 |      44033 |
|    4 | Success |      26861 |      36257 |
|    5 | Success |      32566 |      45407 |
| Min  | -       |      26861 |      36257 |
| Mean | -       |      34144 |      45660 |
| Max  | -       |      40709 |      51310 |
```

Package the executable for the active compiler architecture:

```powershell
.\pack.ps1
```

This creates `release\whenup-win-x64.zip` for an x64 build or
`release\whenup-win-arm64.zip` for an ARM64 build. Run `.\clean.ps1` to remove
the generated executable and intermediate build files.
