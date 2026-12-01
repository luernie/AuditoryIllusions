# Data Cleaning, Organization and Analysis Procedure

How raw session files become ANOVA results, and what is still wrong with the analysis.
Last updated 2026-11-29.

## Overview

Raw session files become ANOVA results in four steps. Only step 2 is done by hand.

```
1. Run the session        experiment/main.py                      (script)
        |
        v   data/raw        files exactly as the experiment wrote them
2. Check and sort by hand  drop all-zero blocks, keep the real restart, fix wrong labels   (BY HAND)
        |
        v   data/sorted     2 checked files per participant and experiment
3. Normalize              cleandata.py                            (script)
        |
        v   data/clean      4 combined .txt files, ready for R
4. Analyze in R           analysis/Analysis.R                     (script)
        |
        v   data/clean/anova_results   tables and long-format data for Plotting.R
```

The analysis code runs without errors, but five problems in `Analysis.R` limit how far the
current results can be trusted (see [Known validity issues](#5-known-validity-issues-and-fixes-not-yet-applied)).

## 1. Collecting the data

Each participant rates 7 stimuli in each of 3 modalities, in two experiments, on a -10 to +10 scale,
using two tasks. The runner is `experiment/main.py`; its settings are in `experiment/config.py`.

- **Experiments:** Risset rhythm (-10 "strongly slowing down" to +10 "strongly speeding up") and
  Shepard tone (-10 "strongly decreasing" to +10 "strongly increasing").
- **Modalities:** audio, haptic (vibration motor), and both together.
- **Ranking task:** 3 blocks, one per modality, each rating all 7 stimuli = 21 rows per participant and experiment.
- **Flashcard task:** 3 runs, each rating all 21 stimulus-by-modality combinations = 21 rows per run.
  The 3 runs are averaged later.
- **Block order:** a 6-row Latin square assigns the modality order from the participant number:
  row = (participant - 1) mod 6. For example p005 gets both, audio, haptic; p006 gets both, haptic, audio.

**Stimuli (7 per experiment).** Controls contain a real change in tempo or pitch. Illusion stimuli
contain none, and are the ones the study is about.

| Experiment | Control stimuli (real change) | Neutral anchor | Illusion stimuli |
| --- | --- | --- | --- |
| Risset | ramp_90to60, 90to70, 90to110, 90to120 BPM | ramp_90to90 BPM | risset_accelerating, risset_decelerating |
| Shepard | pitch_decrease_strong (220 to 110 Hz), pitch_decrease_mild (220 to 156 Hz), pitch_increase_mild (220 to 311 Hz), pitch_increase_strong (220 to 440 Hz) | pitch_constant (220 Hz) | shepard_rising, shepard_falling |

**Files the experiment writes** to `data/raw/` (`p###` = participant number):

| File | Name pattern | Rows |
| --- | --- | --- |
| One ranking block | `YYYYMMDD_HHMMSS_p###_block##_<exp>_<modality>.csv` | 7 |
| Ranking summary (all 3 blocks) | `YYYYMMDD_HHMMSS_p###_<exp>_ranking_summary.csv` | 21 |
| One flashcard run | `TEMP_YYYYMMDD_HHMMSS_p###_<exp>_flashcard_run#.csv` | 21 |

Sessions run in `trial` mode for participants; `dev` mode adds a `DEV_` file prefix and was used for test runs only.

## 2. Organizing: raw to sorted (manual)

This step is done by hand, because only a person can tell a failed or restarted session from a real one.
The result is two clean files per participant and experiment in `data/sorted/`.

**Check each participant, for each experiment, in this order:**

1. **Completeness.** Expect 3 ranking blocks (one per modality) and 3 flashcard runs. A missing piece
   means that participant has no data for that experiment yet (p007 has no Shepard).
2. **All-zero blocks.** A block whose 7 scores are all 0 has no real ratings. Delete the file from
   `data/raw/`; it stays in git history.
3. **Restarts.** The same block can appear several times with different timestamps. Keep the latest file
   that has real scores, not simply the latest file, because the latest restart is sometimes the all-zero one.
4. **Modality labels.** Compare each block's modality with the Latin-square order for that participant.
   If a file looks mislabeled, compare its scores with the flashcard averages for each modality before relabeling.
5. **Missing summary.** If a ranking summary was never written (p008 Risset), build it from the kept block files.

**What goes into `data/sorted/`** (same timestamp as the ranking summary, or the last flashcard run if there is none):

| File | Name | Columns | Rows |
| --- | --- | --- | --- |
| Ranking summary | `p###_<exp>_ranking_summary_<timestamp>.csv` | Participant, Block, Stimulus, Modality, Rank, Filename, Score | 21 |
| Flashcard averages | `p###_<exp>_flashcards_averages_<timestamp>.csv` | Participant, Stimulus, Filename, Modality, Score_Run1, Score_Run2, Score_Run3, Average | 21 |

The flashcard `Average` is the plain mean of the three runs.

**Do not use `experiment/aggregate.py` for this step.** It joins every block file it finds, so restarts
and all-zero blocks get counted, and its output names do not match what `cleandata.py` reads.

**Check before moving on:** every participant has 21 + 21 rows per experiment. Sorted data currently covers
17 participants for Risset (p001 to p017) and 16 for Shepard (no p007).

## 3. Cleaning: sorted to clean (cleandata.py)

`python cleandata.py` turns `data/sorted/` into four tab-delimited files in `data/clean/`, with every
participant's scores rescaled so they can be compared. It needs `pandas`.

**What it does**

1. Finds the ranking-summary and flashcard-averages files in `data/sorted/` by name and groups them into
   four sets: Risset ranking, Shepard ranking, Risset flashcards, Shepard flashcards.
2. Stacks the participants in each set. The score is the `Score` column for ranking and the `Average`
   column for flashcards.
3. Adds `Score_N`, the normalized score (below), and rounds to 3 decimals.
4. Writes the columns Participant, Modality, Score, Score_N, Filename, sorted by participant, then
   audio, both, haptic, then filename.
5. Checks that every `Score_N` lies within [-1, 1] and prints a warning if not.

**Normalization** is symmetric and runs per participant, separately inside each of the four sets
(Risset ranking, Risset flashcards, Shepard ranking, Shepard flashcards). The ranking and flashcard tasks
are not scaled together. All 21 rows of a participant (3 modalities by 7 stimuli) are pooled and divided
by one number:

```
Score_N = Score / max(|Score|)        one divisor per participant per set
```

Zero stays zero, signs and ordering are kept, and positive and negative ratings keep their relative size.
The participant's strongest response, whichever sign, becomes exactly +1 or -1. A participant with all
zeros is left unchanged. The raw `Score` is kept next to `Score_N` in every file.

**Why per-participant scaling at all:** people use different amounts of the -10 to +10 range. In the
ranking task most participants reach both ends (13 of 17 Risset, 12 of 16 Shepard), so scaling changes
little. In the flashcards each score is a 3-run average, so most participants never reach 10: 7 of 17
never exceed 8 in Risset flashcards (lowest max: p010 at 6.1). Scaling matters most there.

**History:** until 2026-11-30 the script used a two-sided scaling (positives by the largest positive,
negatives by the size of the most negative). It stretched lopsided participants unevenly (a barely
negative rating could end up as strong as a participant's top positive one, notably for p017), so it was
replaced. A sensitivity run showed the conclusions were the same under the old scaling, raw scores,
symmetric scaling and z-scores, with or without p017.

**Limits to keep in mind**

- One extreme rating sets the divisor for a participant's 21 values, and every participant's top response
  is pinned to exactly +-1, which slightly squeezes the variance at the extremes.
- `Score_N` is bounded at +-1, and normality fails in 6 to 13 of 21 cells (see section 4). Rerun the key
  tests on raw `Score` as a check (section 6).
- Flashcard `Score_N` is built from the 3-run average, not from individual runs.

**Outputs** in `data/clean/` (not tracked by git; rerun the script to regenerate them):

| File | Rows | Participants |
| --- | --- | --- |
| `risset_ranking.txt`, `risset_flashcards.txt` | 357 each | 17 |
| `shepard_ranking.txt`, `shepard_flashcards.txt` | 336 each | 16 |

## 4. Statistical analysis (analysis/Analysis.R)

The script runs a two-way repeated-measures ANOVA, Modality (audio, haptic, both) by Stimulus (7 levels),
on `Score_N`, separately for each of the four datasets. Participant is the subject ID; both factors are
within-subject. Treat the results below as provisional until the issues in section 5 are fixed.

**Steps, in the order the script runs them**

1. **Load** the four `data/clean/*.txt` files and set Participant, Modality and Filename as factors.
2. **Describe:** counts, then mean and SD by modality, by stimulus, and by modality by stimulus.
3. **Check assumptions:** outliers per modality-by-stimulus cell, and a Shapiro-Wilk normality test per cell
   (cells with identical values are skipped). Normality is violated in 12 (Risset ranking), 10 (Risset
   flashcards), 7 (Shepard ranking) and 8 (Shepard flashcards) of the 21 cells. With n = 16 to 17 these
   tests have low power, and the bounded scores make non-normality expected.
4. **ANOVA:** `rstatix::anova_test`, type 3, Greenhouse-Geisser correction where sphericity fails, partial
   eta squared as the effect size. The script also converts the Modality effect to Cohen's f for G*Power.
5. **Post-hoc tests:** Bonferroni-corrected paired t-tests. The other factor is first collapsed to one
   value per participant per level (otherwise repeated measures are counted as independent pairs).
   - Modality: always run (3 tests), on the direction-corrected score averaged over the 6 non-anchor
     stimuli, because plain signed averages cancel.
   - Stimulus: run only if the Stimulus main effect is significant, on the mean over the 3 modalities.
6. **Simple effects:** only if the interaction is significant. Modality at each stimulus, and Stimulus at
   each modality, with the neutral anchor stimuli (`pitch_constant`, `ramp_90to90`) excluded because their
   variance is near zero. Bonferroni-corrected.
7. **Planned contrast, haptic vs audio on illusion stimuli:** a paired t-test per dataset on the
   direction-corrected score (the decelerating/falling stimulus is sign-flipped, then the two illusion
   stimuli are averaged), Bonferroni-corrected across the 4 contrasts. Mean difference and 95% CI are
   reported. This is the study's core transfer question.
8. **Export** the ANOVA tables, post-hoc and simple-effect tables, the contrast table and long-format
   data to `data/clean/anova_results/`.

**Direction-corrected scores (analysis/Direction.R)** answer the descriptive question behind the study:
is each stimulus rated in the right direction, and how strongly compared with the real-change controls?
`Score_D = Score_N x expected direction` (+1 for speeding up or rising, -1 for slowing or falling), so a
positive value always means the right direction. The constant anchors are left out. For every stimulus
and modality it reports the mean with a 95% CI, the percent of participants rating the right direction,
and the rank of the two illusion stimuli among the six. Outputs: `direction_by_stimulus.csv`,
`direction_illusion_rank.csv`, and the figures `figures/direction_means.png` and
`figures/direction_percent_correct.png`. The expected direction of each stimulus is defined once, in
`analysis/stimuli.R`.

**Transfer figures (analysis/Transfer.R):** four views of how well haptic carries each stimulus, all on the
direction-corrected score, saved to `figures/`:

- `transfer_ratio.png`: haptic mean divided by audio mean per stimulus (1 = haptic matches audio, 0 = no
  transfer), with bootstrap 95% CIs over participants. Unstable when the audio mean is near 0 (Risset
  decelerating). Table in `data/clean/anova_results/transfer_ratio.csv`.
- `transfer_slopes.png`: each participant's audio-to-haptic change for the four illusion stimuli, with the
  count of participants who scored lower in haptic.
- `transfer_distributions.png`: violin plus individual points for the illusion stimuli by modality; shows
  the two-cluster split on Risset decelerating.
- `heatmap_risset.png`, `heatmap_shepard.png`: participant by stimulus by modality, participants sorted by
  overall mean score (lowest at the top). Useful for seeing whether a few participants or a whole stimulus
  drive a weak result, and for the exclusion decision.

**Figures:** `analysis/Plotting.R` writes the boxplots and individual-point plots (A_, B_, C_ per
dataset) to `figures/`, which is tracked in git.

**ANOVA results** (symmetric `Score_N`, Greenhouse-Geisser corrected; Risset n = 17, Shepard n = 16):

| Dataset | Modality p (partial eta squared) | Stimulus p (partial eta squared) | Modality by Stimulus p (partial eta squared) |
| --- | --- | --- | --- |
| Risset ranking | .578 (.033) | < .001 (.725) | .393 (.062) |
| Risset flashcards | .513 (.037) | < .001 (.711) | < .001 (.288) |
| Shepard ranking | .093 (.151) | < .001 (.782) | < .001 (.414) |
| Shepard flashcards | .205 (.104) | < .001 (.835) | < .001 (.632) |

The interaction is significant in three of four datasets: the effect of modality depends on the stimulus.
The two main effects say little by themselves. Stimulus is significant by design (the stimuli go in
opposite directions), and the Modality effect on signed scores averages those opposite signs together.
Read the interaction, the contrast and the direction-corrected means instead.

**Haptic vs audio on the illusion stimuli** (direction-corrected; paired t-test; Bonferroni over 4):

| Dataset | Mean audio | Mean haptic | Haptic - audio (95% CI) | p | p x 4 |
| --- | --- | --- | --- | --- | --- |
| Risset ranking | +0.57 | +0.42 | -0.15 (-0.41, +0.11) | .228 | .91 |
| Risset flashcards | +0.62 | +0.32 | -0.30 (-0.47, -0.13) | .0016 | .006 |
| Shepard ranking | +0.34 | +0.02 | -0.32 (-0.57, -0.07) | .017 | .069 |
| Shepard flashcards | +0.31 | -0.06 | -0.37 (-0.53, -0.21) | .0002 | .0008 |

Haptic is weaker than audio in all four datasets (clearly in three). Raw scores give the same pattern.

**Direction of the haptic illusion stimuli** (flashcards, haptic only; mean direction-corrected score and
percent rating the right direction): Risset accelerating +0.62 (88%), Risset decelerating +0.01 (53%,
CI crosses 0), Shepard falling +0.03 (56%), Shepard rising -0.14 (31%). In haptic, Risset accelerating
ranks 1st of the 6 stimuli in the flashcards (2nd in the ranking); Risset decelerating ranks last. The
haptic Shepard pitch controls are also rated in the wrong direction about half the time, so haptic Shepard
fails for the real-change controls as well as the illusions.

## 5. Validity issues found in review, and what was done

A review of the original `Analysis.R` found five problems. Status:

1. **The haptic-vs-audio contrast cancelled itself out (fixed).** It averaged the accelerating and
   decelerating (or rising and falling) stimuli without flipping the sign, so it compared noise (null
   p = .43 to .98). It now uses direction-corrected scores (section 4, step 7).
2. **Post-hoc tests counted repeated measures as independent pairs (fixed).** Post-hoc tests in
   `Analysis.R` and the significance stars in `Plotting.R` now collapse the other factor to one value per
   participant first, so n = 17 (or 16) and df = 16 (or 15).
3. **The two main effects say little (handled).** The direction-corrected analysis and the interaction
   carry the interpretation; the G*Power effect size from the Modality main effect is still printed but
   should not be used.
4. **Normalization limits the statistics (partly handled).** Scaling is now symmetric. `Score_N` is still
   bounded, so rerun on raw `Score` as a check (section 6). A mixed-effects model is still an option.
5. **Many tests, no overall correction (open).** Four datasets are tested separately and Bonferroni
   applies only within each family. Name the primary question (the direction-corrected haptic-vs-audio
   contrast) and correct across the four datasets for it.

**Open: participant exclusions.** None applied. A rule would need to be set before looking at its effect;
see the flagged participants at the end of section 7.

## 6. Running it

Every command runs from the project folder, because the scripts use paths relative to it
(`data/raw`, `data/sorted`, `data/clean`, `figures`). To rerun the R analysis on raw scores as a check,
set `SCORE_COL <- "Score"` near the top of `Analysis.R` or `Direction.R`; results then go to
`data/clean/anova_results_raw/`.

| Step | Command | Reads | Writes |
| --- | --- | --- | --- |
| Run a session | `python experiment/main.py` | `AudioRatingRR/`, `AudioRatingST/` | `data/raw/` |
| Sort by hand | (see section 2) | `data/raw/` | `data/sorted/` |
| Clean and scale | `python cleandata.py` | `data/sorted/` | `data/clean/*.txt` |
| Analyze | `Rscript analysis/Analysis.R` | `data/clean/*.txt` | `data/clean/anova_results/` |
| Direction-corrected means | `Rscript analysis/Direction.R` | `data/clean/*.txt` | `data/clean/anova_results/direction_*.csv`, `figures/direction_*.png` |
| Transfer figures | `Rscript analysis/Transfer.R` | `data/clean/*.txt` | `figures/transfer_*.png`, `figures/heatmap_*.png`, `data/clean/anova_results/transfer_ratio.csv` |
| Dose-response + task agreement | `Rscript analysis/DoseTask.R` | `data/clean/*.txt` | `figures/dose_response.png`, `figures/task_agreement.png`, `data/clean/anova_results/task_agreement.csv` |
| Plot | `Rscript analysis/Plotting.R` | `data/clean/*.txt` | `figures/` |

**Setup**

- **Python:** `pip install -r requirements.txt`. `cleandata.py` needs `pandas`; the experiment needs
  `pygame`, `sounddevice` and `soundfile`.
- **R:** R 4.6.2 with the packages `tidyverse`, `rstatix` and `ggpubr`. If R is not on the PATH, call it as
  `"C:\Program Files\R\R-4.6.2\bin\Rscript.exe"`.
- **Editors:** the R scripts run in RStudio, or in VS Code with the R extension (`REditorSupport.r`) and the
  `languageserver` R package. Set the working directory to the project folder either way.
- **Windows console:** if `cleandata.py` stops on an arrow character when printing, run it with
  `PYTHONIOENCODING=utf-8`; the files are written correctly before that line.

## 7. Data decisions log

Every manual decision that changes what reaches the analysis, so it can be checked or reversed.
Deleted files are recoverable from git history.

| Participant | Data | Decision | Why |
| --- | --- | --- | --- |
| p001 | Risset block 1 (audio), file 20261106_113529 | Deleted | All 7 scores were 0 |
| p005 | Risset block 1 (both), files 144907, 145305, 145439 | Deleted | All zeros; the only real block 1 file is 144709, which is kept |
| p005 | Risset block 2 (audio), file 145348, and block 3 (haptic), file 145716 | Deleted | All zeros |
| p005 | Risset, file 145714 (saved as block 2, audio) | Relabeled as block 3, haptic | Researcher's judgment that the haptic block was saved under the wrong label; 145140 stays as block 2 audio. The Latin-square order for p005 (both, audio, haptic) fits this. The score comparison with the flashcards was inconclusive: 145714 matched the audio flashcards more closely than the haptic ones. |
| p006 | Risset block 1 (both), file 101622 | Deleted | All zeros; real file 101009 is kept |
| p006 | Risset block 2 (haptic), two real files | Kept the later one (102113) | Restart; both had real scores |
| p007 | Shepard | No data yet | Left out of the Shepard analysis; included in Risset (n = 17) |
| p008 | Risset ranking summary | Built from the 3 block files and 3 flashcard runs | The session never wrote a summary file |
| p001 to p003 | Sorted files | Not rechecked | They predate this cleanup; not yet checked for all-zero blocks or restarts |

**Flagged for a second look, not excluded:**

- **p006, Risset:** rated the real tempo ramps in the correct direction only about half the time, which is
  the weakest of any participant.
- **p017:** rates the decelerating Risset as speeding up in haptic and both, and the real slowing ramps
  near zero; haptic Shepard flashcards are erratic across runs; Shepard ranking and flashcards agree
  poorly (r = 0.41). Removing p017 did not change any conclusion.
- **p004:** Shepard ranking and flashcards agree poorly (r = 0.34).
- **Haptic Shepard controls** are rated in the wrong direction about half the time across nearly everyone,
  so this looks like a stimulus effect, not a participant problem.
