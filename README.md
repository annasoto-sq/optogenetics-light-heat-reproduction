# Reproducing the Stujenske et al. (2015) light-and-heat model under GNU Octave

Supplementary files for a student reproduction of the computational model described in:

> Stujenske JM, Spellman T & Gordon JA (2015). Modeling the Spatiotemporal Dynamics of Light
> and Heat Propagation for In Vivo Optogenetics. *Cell Reports* 12:525-534.
> doi:10.1016/j.celrep.2015.06.036

Run unmodified under GNU Octave, the authors' model gave a temperature rise of **2.214 °C**
(250 µm circle average, 0-300 µm below the fibre tip, after 60 s) for 532 nm light from a
62 µm core, 0.22 NA fibre at 10 mW, against the roughly 2.2 °C reported in the paper.

## What is here

| File | Purpose |
|---|---|
| `nansum.m` | Substitute for the Statistics Toolbox function the published code calls at `HeatDiffusionLight.m` line 164. Placed in the working folder, it is found ahead of any installed package, so the authors' files need no editing. |
| `run_full.m` | My driver script, replacing the authors' `LightHeat_example.m`. Calls the same functions with the same arguments. |
| `heat_rerun.m` | Re-runs the heat solver only, reusing the saved light simulation, and saves the spatial field at 1 s and 60 s (about 6 min). |
| `report_values.m` | Prints every number quoted in the article from the saved runs. |
| `plot_figures.m` | Regenerates the article's figures (raw and paper-style versions) from the saved runs. |
| `run_1e7_log.txt` | Raw console log of the full 10^7-photon-packet run. It contains terminal progress characters, so it looks messy in a browser. |

## What is NOT here

The authors' own six `.m` files are not redistributed. Get them from the original repository,
which carries its own licence: https://github.com/jmstujenske/Spatiotemporal-Dynamics-Fiber-Optic

## How to reproduce

1. Download the authors' repository and open its `Scripts` folder.
2. Copy every file from this repository into that same folder.
3. In Octave, change directory to that folder. Check with `pwd`, then check that `which nansum`
   points into the folder.
4. Run `run_full` (no `.m` extension; Octave reads a trailing `.m` as an argument and fails).
   About 35 min for the light simulation and 6 min for the heat solve. The light simulation is random,
   so a fresh run will differ slightly from the values below.
5. Run `heat_rerun` (about 6 min).
6. Run `report_values`, then `plot_figures`.

If `run_full` crashes while writing figures, the workspace still holds the results. Save it by hand
as `run_1e7_REAL.mat` with
`save('-v7','run_1e7_REAL.mat','frac_abs','frac_trans','params','r','depth','u_time','u_space','t','r2','depth2')`.
The other scripts look for that name first. On Windows, close any image viewer showing the PNGs
first: an open viewer locks the file and the write fails.

## Values from my run

| Quantity | Value |
|---|---|
| Optical properties at 532 nm | absorption 0.2985 /mm, scattering 10.32 /mm, g 0.89 (identical in every run) |
| Peak fractional transport, 10^7 packets | 341 mm^-2 per mW |
| Patch average at 1 / 5 / 14 / 60 s | 1.258 / 1.763 / 2.012 / 2.214 °C |
| Hottest point at 1 s / 60 s | 3.120 / 4.067 °C (paper Fig 5A, 532 nm panel: 4.1 °C) |
| Conversion rates, 60 s | 0.221 °C/mW (patch average), 0.407 °C/mW (hottest point) |

The spread between runs at 10^7 packets was not measured. At 10^5 packets, three runs differed
by about 1% in peak temperature and 2.5% in peak fluence.

## Notes on the published code

- `nansum` (Statistics Toolbox) and `makecform`/`applycform` (Image Processing Toolbox) are
  required but not declared in the paper or the original README. `makecform` has no equivalent
  in Octave's free `image` package, so the authors' wavelength-tinted figure colouring cannot be
  reproduced without a paid licence. No physics depends on it.
- `HeatDiffusionLight.m` documents its outputs as temperature *change* relative to baseline, but
  returns **absolute** temperature: line 83 sets `Tinit = 37` and line 166 stores the field without
  subtracting it. Subtract 37 °C to obtain the change. The Cartesian variant does subtract it.
- The authors' example saves the spatial temperature field at 6 s (`t_save = 6`), which is not the
  steady state. `heat_rerun.m` saves it at 1 s and 60 s instead.

## Licence

MIT (see `LICENSE`). This covers only the files in this repository. The authors' original code
remains under its own terms.
