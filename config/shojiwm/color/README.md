# ShojiWM display LUT

This uses a pinned, locally patched [wl-gammactl-rust](https://github.com/zonicisalive/wl-gammactl-rust) client. The compositor sends the ramps to the GPU's per-output gamma LUT, with no extra per-frame shader. It does not modify the Hyprland setup, monitor modes, VRR or HDR. A single client owns the gamma controls, which conflict with other tools such as wlsunset and gammastep. The launcher refuses to start if it detects a known conflicting process; it cannot detect every possible client.

`wl-gammactl/config.toml` sets each DP output independently. Initial values are gamma 0.90, contrast 1.05, brightness and RGB 1.00, saturation 1.00, and neutral temperature 6500. Edit each output's `gamma` and `contrast` and restart the client to apply. Values are restricted to 0.8–1.2; the remaining controls stay neutral. All three configured outputs must be connected. The upstream client acquires gamma controls for every advertised output, not only those listed here; do not use it with other gamma clients or unexpected outputs.

The patched curve is `v = x^(1/gamma)`, then `y = v + 2*(contrast-1)*v*(1-v)*(2*v-1)`. Thus gamma below 1 darkens midtones, contrast is the curve's midpoint slope, and black and white stay fixed. The original Hyprland shader used gamma 0.85 and contrast 1.15, with hard clipping. This gentler curve is not numerically equivalent. LUT quantization and the display's own processing can still obscure adjacent shades.

## Build and manual test

The generated binary is ignored under `../.cache/shoji-color/`. Build on a new machine with `./build.sh` (Git, Rust/Cargo, network access and Wayland build libraries are required). The build pins the upstream revision and dependency lockfile and runs its tests. It refuses to replace an existing source directory; remove that generated directory explicitly before rebuilding.

From a terminal in the ShojiWM session:

```sh
~/.config/shojiwm/color/shoji-color start
```

The process stays in the foreground. From another terminal, or over SSH with the session's `XDG_RUNTIME_DIR` and `WAYLAND_DISPLAY` set, restore the normal LUTs with:

```sh
~/.config/shojiwm/color/shoji-color reset
```

Stopping the foreground process with Ctrl+C also releases the controls. On disconnect the compositor restores its normal LUT, which need not be the same as a monitor's factory calibration. A session-specific lock prevents a second instance. Do not start another LUT client concurrently. The existing binary's process and session identity are checked before reset sends a signal; stale PID files do not cause an unrelated process to be killed.

The HDR output accepts a LUT, but this does not establish correct PQ/HDR appearance. Compare a black-to-white gradient, near-black game scenes and bright highlights on the physical displays, including HDR content and full-screen games. A screenshot cannot establish the LUT's visual result. Stop the client if any shades disappear or HDR looks wrong. Applying the same SDR-style curve to HDR changes the HDR signal as well; its correctness is not guaranteed.

## Autostart

`src/index.tsx` registers the client for ShojiWM session startup. The launcher lock and `once-per-session` avoid duplicates on config reload. The client is not automatically restarted after a manual reset; start it manually to reapply it during the same session. `autostart.ts.example` is only a reference and is not imported. The new startup registration takes effect when the configuration is next loaded; reloading or restarting ShojiWM remains a deliberate user action.
