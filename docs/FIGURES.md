# Figure Guide

What every figure in `figures/` shows, how to read it, what it says, and how to use it. All figures are made by the R scripts in `analysis/` from the four files in `data/clean/`. Run commands are at the end.

Numbers quoted below come from the analysis output (`data/clean/anova_results/`) for Risset n = 17 and Shepard n = 16.

## Terms used in every figure

- **Modality:** Audio only (headphones), Haptic only (wrist vibration motor), Audio + Haptic (both at once).
- **Ranking task / Flashcard task:** the two rating tasks. Ranking = all seven stimuli on one screen. Flashcards = one stimulus at a time, three runs averaged.
- **Illusion stimuli:** Risset accelerating and decelerating, Shepard rising and falling. They loop with no net change, so any perceived direction is illusory. **Real-change controls:** the actual tempo ramps (60, 70, 110, 120 BPM) and pitch ramps (-1, -0.5, +0.5, +1 octave). The two constant anchors (90 BPM, 220 Hz) are left out of the direction figures because they have no direction.
- **Normalized score (`Score_N`):** each rating divided by the participant's largest absolute rating in that dataset, so every participant's strongest response is +1 or -1 and 0 stays 0.
- **Direction-corrected score (`Score_D`):** `Score_N` multiplied by the stimulus's expected direction (+1 for speeding up or rising, -1 for slowing down or falling). Above 0 = rated in the intended direction; below 0 = the opposite direction. Used in the `direction_*`, `transfer_*` and `heatmap_*` figures. The `A_`, `B_` and `C_` figures use the signed `Score_N`.
- **Colors:** orange = audio only, yellow = haptic only, teal = audio + haptic (same in every figure with a modality legend). In the transfer and heatmap figures, blue marks the intended direction or the illusion stimuli, and orange marks the opposite direction.

## Which figures to use

| Purpose | Figure |
| --- | --- |
| Main results figure for the paper | `direction_means.png` |
| How much of the audio effect transfers to haptic | `transfer_ratio.png` |
| Who transfers and who does not | `transfer_slopes.png` |
| Why the Risset decelerating mean is about 0 | `transfer_distributions.png` |
| Whether a few participants drive a result, and the exclusion decision | `heatmap_risset.png`, `heatmap_shepard.png` |
| Does haptic respond to real changes in a graded way (dose-response) | `dose_response.png` |
| Do ranking and flashcards agree (reliability) | `task_agreement.png` |
| Share of people getting the direction right | `direction_percent_correct.png` |
| Raw signed pattern with individual points | `C_<dataset>.png` |
| Supplement only | `A_<dataset>.png`, `B_<dataset>.png` |

---

## direction_means.png

**Question:** is each stimulus rated in the intended direction, and how strongly?

**Layout:** four panels (Risset ranking, Risset flashcards, Shepard ranking, Shepard flashcards). X-axis: the six directional stimuli, with the two illusion stimuli at the right of each panel. Y-axis: mean direction-corrected score. Each dot is a mean with its 95% confidence interval (t-based, across participants), three dots per stimulus, colored by modality. Dashed line at 0.

**How to read:** a dot above 0 with an interval that does not touch 0 means participants on average rated that stimulus in the intended direction. An interval that crosses 0 means no reliable direction. Compare the colors within a stimulus to see how haptic differs from audio.

**What it shows:**
- **Risset controls:** all positive in all modalities. Haptic is a little compressed (for example 90 -> 120 BPM, flashcards: +0.28 haptic vs +0.46 audio).
- **Risset accelerating:** strong in every modality; haptic +0.62 [0.42, 0.82] in flashcards, +0.57 [0.27, 0.86] in ranking.
- **Risset decelerating:** weak in every modality and its intervals cross 0; haptic +0.01 [-0.34, +0.37] in flashcards, +0.27 [-0.11, +0.66] in ranking. Audio is only +0.36 and +0.33 (intervals also cross 0).
- **Shepard:** audio and audio + haptic are positive for all six stimuli, with the illusions weaker than the real pitch changes. Haptic only sits near or below 0 for every stimulus: the real pitch decreases are -0.13 and -0.19 in flashcards, falling +0.03, rising -0.14.

**Caveats:** n = 16 to 17, so intervals are wide. The scores are bounded at +-1. The CI is for the mean, not for individual ratings (see `transfer_distributions.png` for spread).

**Suggested caption:** "Direction-corrected ratings (mean and 95% CI) for each stimulus and modality. Values above zero indicate ratings in the intended direction. The two rightmost stimuli in each panel are the illusion stimuli; the others are real tempo or pitch changes."

**Use:** the main results figure. Related table: `direction_by_stimulus.csv`.

---

## direction_percent_correct.png

**Question:** what share of participants rated each stimulus in the intended direction?

**Layout:** same four panels and stimuli as `direction_means.png`. Y-axis: percent of participants (0 to 100) whose direction-corrected score was above 0. Bars grouped by stimulus, colored by modality. Dashed line at 50%.

**How to read:** bars near 100% mean almost everyone got the direction right; bars near or below the 50% line mean about half or fewer did.

**What it shows:**
- Risset controls: 82% to 100% in all modalities. Risset accelerating: 82% to 100% (haptic 88% in flashcards, 82% in ranking).
- **Risset decelerating:** 53% to 71% (haptic 53% in flashcards, 65% in ranking; audio 71%).
- Shepard audio and audio + haptic: 69% to 100%, lowest for Shepard rising.
- **Shepard haptic only:** 19% to 69%. The real pitch-decrease controls are only 19% (flashcards) and 31% to 38% (ranking). Shepard rising 31%, falling 50% to 56%.

**Caveats:** a rating of exactly 0 counts as not correct, so 50% is not a strict chance level (the share of exact zeros is in `direction_by_stimulus.csv`, column `pct_zero`). It shows direction only, not strength. No confidence intervals on the percentages.

**Suggested caption:** "Percentage of participants rating each stimulus in the intended direction. The dashed line marks 50%."

**Use:** companion to `direction_means.png` or supplement.

---

## transfer_ratio.png

**Question:** how much of the audio effect carries over to haptic, stimulus by stimulus?

**Layout:** four panels as above. For each directional stimulus, the dot is **haptic mean divided by audio mean** (direction-corrected). Bars are 95% bootstrap intervals (5,000 resamples of participants). Dotted line at 1 (haptic equals audio), dashed line at 0 (no transfer). Blue = illusion stimulus, grey = real-change control. Four intervals extend past the axis and are clipped.

**How to read:** a ratio near 1 means haptic works about as well as audio; near 0 means the effect disappears; below 0 means haptic ratings point the opposite way from audio.

**What it shows:**
- **Risset controls:** 0.62 to 1.15, mostly 0.6 to 0.9. Haptic carries most of the audio signal for real tempo changes.
- **Risset accelerating:** 0.69 [0.32, 1.15] (ranking) and 0.71 [0.49, 0.92] (flashcards), in line with the real tempo ramps.
- **Risset decelerating:** 0.84 [-0.88, 3.66] (ranking) and 0.04 [-3.66, 0.71] (flashcards). The audio effect is itself small, so the ratio is unstable and the interval is huge.
- **Shepard:** the real pitch decreases are negative (-0.09, -0.38 in ranking; -0.17, -0.37 in flashcards); pitch increases are 0.21 to 0.39 (ranking) and about 0.25 (flashcards). The illusions: falling 0.35 (ranking) and 0.09 (flashcards), rising -0.53 and -0.67.

**Caveats:** a ratio of means is unreliable when the audio mean is near 0, which is why the Risset decelerating interval spans from strongly negative to strongly positive. Do not read its point estimate as a result. Intervals are over participants, not corrected for the number of comparisons.

**Suggested caption:** "Transfer ratio (haptic divided by audio direction-corrected mean) with bootstrap 95% CIs. A ratio of 1 means haptic matches audio; 0 means no transfer. Illusion stimuli in blue."

**Use:** headline "how much transfers" figure. Table: `data/clean/anova_results/transfer_ratio.csv`.

---

## transfer_slopes.png

**Question:** for the illusion stimuli, does each participant rate the stimulus lower in haptic than in audio?

**Layout:** a 2 x 4 grid. Columns: Risset decelerating, Risset accelerating, Shepard falling, Shepard rising. Rows: ranking (top), flashcards (bottom). Each grey line connects one participant's audio score to their haptic score; the blue line is the group mean. Dashed line at 0. The text at the top of each panel counts the participants whose haptic score was lower than their audio score.

**How to read:** lines that slope down from audio to haptic mean haptic was weaker for that person. A line that stays flat means the same score in both. Lines that cross to the other side of 0 mean the direction flipped.

**What it shows:**
- **Risset accelerating:** 8 of 17 lower in haptic in the ranking and 12 of 17 in the flashcards; the mean drops from +0.82 to +0.57 (ranking) and from +0.88 to +0.62 (flashcards), and most haptic scores stay above 0.
- **Risset decelerating:** 9 of 17 (ranking) and 13 of 17 (flashcards) lower; participants are spread across the whole range in both modalities, with no common pattern.
- **Shepard falling:** 9 of 16 (ranking), 13 of 16 (flashcards). **Shepard rising:** 12 of 16 and 13 of 16 lower; most flashcard haptic scores fall below 0.

**Caveats:** many participants hit +1 in audio (a ceiling), which limits how far a slope can drop. Differences are counted by simple comparison with no threshold, so tiny differences count.

**Suggested caption:** "Direction-corrected ratings of each illusion stimulus in audio and haptic. Grey lines are individual participants; blue lines are group means."

**Use:** shows individual differences in transfer. Pair with `transfer_ratio.png`.

---

## transfer_distributions.png

**Question:** what is the full distribution of ratings for the illusion stimuli, not just the mean?

**Layout:** the same 2 x 4 grid as `transfer_slopes.png`. Within each panel, three violins (audio, haptic, both). Dots are individual participants; the white diamond is the mean. Dashed line at 0.

**How to read:** a wide violin means participants disagreed; a violin with two bulges means two groups of participants. A violin that sits entirely above 0 means nearly everyone rated the intended direction.

**What it shows:**
- **Risset decelerating:** two groups in every modality, one near +1 (rated as slowing down as intended) and one near -1 (rated as speeding up). This is why its mean is near 0.
- **Risset accelerating:** tightly clustered near +1 in audio and audio + haptic; wider in haptic with a tail toward 0.
- **Shepard:** audio and audio + haptic are narrow and above 0 (means about +0.2 to +0.6). Haptic is broad and centered near 0, with dots on both sides.

**Caveats:** violins are smoothed from only 16 to 17 points, so the exact shape (especially thin tails) should not be over-read; the dots are the actual data.

**Suggested caption:** "Distribution of direction-corrected ratings for the four illusion stimuli by modality. Dots are individual participants; diamonds are means."

**Use:** explains the Risset decelerating result in the Results or Discussion section.

---

## heatmap_risset.png and heatmap_shepard.png

**Question:** are weak results driven by a few participants or by whole stimuli?

**Layout:** one figure per experiment. Rows: participants (p001 to p017, or 16 for Shepard), sorted by their overall mean direction-corrected score with the lowest at the top. Columns: the six directional stimuli, repeated for each modality (Audio only, Haptic only, Audio + Haptic). Top half = ranking task, bottom half = flashcard task. Color: blue = intended direction, grey-white = about 0, orange = opposite direction. Asterisks mark the illusion stimuli.

**How to read:** a column that is mostly blue is a stimulus almost everyone rated correctly. A row that is orange or pale across several columns is a participant who rated inconsistently. Orange at the top rows means those participants are the weakest overall.

**What it shows:**
- **Risset:** most cells are blue. The orange cells cluster in the Risset decelerating column and at the top of the figure for p006, p017 and p004 (for example in the "Risset Decel.*" column for audio, haptic and both). The 110 BPM mild ramp is pale for many participants.
- **Shepard:** the audio and audio + haptic blocks are almost all blue, with the strongest blue in the +1 octave stimulus. The haptic-only block is a mix of orange, pale and some blue cells, with no consistent column; it looks noisy for nearly everyone, not for a few participants. p017 and p004 are at the top (lowest overall).

**Caveats:** the sort order uses each participant's overall mean over all stimuli and modalities in that experiment, so it ranks overall consistency, not who is "wrong". Color encodes the scaled score, not the raw rating. This figure is descriptive and is the input for the open exclusion decision.

**Suggested caption:** "Direction-corrected ratings by participant, stimulus and modality. Blue indicates the intended direction and orange the opposite. Participants are sorted by overall mean score (lowest at top); asterisks mark illusion stimuli."

**Use:** supplement; exclusion discussion.

---

## dose_response.png

**Question:** does each modality respond to real changes in a graded way (bigger change, bigger rating), and where do the illusion stimuli fall relative to that?

**Layout:** two stacked rows (Risset on top, Shepard below), each split into Ranking and Flashcard panels. X-axis, left of the grey vertical line: the real-change controls in order of size (Risset: end tempo 60, 70, 90 (constant), 110, 120 BPM from a 90 BPM start; Shepard: end pitch 110, 156, 220 (constant), 311, 440 Hz from a 220 Hz start). Right of the line: the two illusion stimuli (diamonds). Y-axis: signed normalized score (not direction-corrected: positive = rated rising / speeding up, negative = falling / slowing). Dots are means with 95% CIs, lines connect only the controls, colored by modality. The constant stimulus is included here as the zero point.

**How to read:** a modality that tracks the real change rises steadily from bottom left to top right. A flat line means that modality does not carry the change. The illusion diamonds can be compared against the line for the same modality.

**What it shows:**
- **Risset controls:** all three modalities rise together from about -0.7 (60 BPM) to about +0.5 (120 BPM). Haptic follows the same line as audio, so haptic carries real tempo changes well.
- **Risset illusions:** accelerating sits high in every modality (haptic about +0.6 in flashcards). Decelerating sits well above where a real tempo decrease would be (about -0.3 for audio and audio + haptic, about 0 for haptic), and its intervals cross 0.
- **Shepard controls:** audio and audio + haptic rise steeply from about -0.8 (110 Hz) to about +0.9 (440 Hz). Haptic only is flat at about +0.1 to +0.2 across all five stimuli, including the strong real pitch changes.
- **Shepard illusions:** audio and audio + haptic show the intended sign (falling negative, rising positive), weaker than the real pitch changes. Haptic only is near 0 and falls on the flat line.

**Why it matters:** the flat haptic Shepard line shows the failure is not specific to the illusion; the motor and participants cannot convey pitch at all in this setup (see the LRA figures below). The Risset result is the opposite: haptic carries real tempo changes as well as audio does.

**Caveats:** n = 16 to 17. The y-axis is signed, so this is not the same scale as `direction_means.png`. Illusion stimuli have no numeric "dose", so they are shown beside the controls, not on the same axis.

**Suggested caption:** "Mean signed rating (95% CI) as a function of the size of the real tempo (top) or pitch (bottom) change, by modality and task. Diamonds to the right of the vertical line show the illusion stimuli."

**Use:** main text; this is the figure for the claim that Shepard fails haptically even for real pitch changes.

---

## task_agreement.png

**Question:** do the ranking task and the flashcard task give the same answer?

**Layout:** four panels, one per illusion stimulus (Risset Accel., Risset Decel., Shepard Falling, Shepard Rising). Each point is one participant in one modality. X: ranking-task direction-corrected score. Y: flashcard-task direction-corrected score. Dashed diagonal = perfect agreement. Upper right = rated in the right direction in both tasks. Colored by modality. The panel label gives Pearson r and n.

**How to read:** points hugging the diagonal mean the two tasks agree. Points in the upper left or lower right mean the tasks disagree about that participant.

**What it shows:**
- Overall Pearson r = 0.74 (Spearman 0.74, n = 198 points). By stimulus: Risset Accel. 0.77, Risset Decel. 0.74, Shepard Falling 0.59, Shepard Rising 0.53.
- Risset Decel. is split into two clusters (upper right and lower left), which mirrors the two-cluster split in `transfer_distributions.png`, and the two tasks agree about which cluster a participant is in.
- Shepard points are weaker and bunched near 0 because the signal is small, so the correlation is lower. Haptic points scatter widely.

**Caveats:** the points are not independent (one participant contributes up to three points per panel), so r is descriptive, not a test. Many ranking scores are exactly +-1 (ties at the scale limit), which compresses the right and left edges. Saved table: `data/clean/anova_results/task_agreement.csv`.

**Suggested caption:** "Agreement between the ranking and flashcard tasks for the four illusion stimuli. Each point is one participant in one modality; the dashed line is equality."

**Use:** methods or supplement, as evidence that the two tasks measure the same thing.

---

## LRA hardware figures (not generated by the R scripts)

These come from the Python scripts that drive the motor and an MPU-6050 accelerometer; they are in `AudioGenerators/`.

- `AudioGenerators/motor_characterization/lra_frequency_response.png` (from `LRA_characterization.py`): top panel, RMS acceleration against commanded frequency (0 to 600 Hz), with a peak at 210 Hz and a broad plateau from about 140 to 450 Hz, falling off below about 100 Hz and above 450 Hz. Bottom panel: measured peak frequency against commanded frequency; the motor tracks the command closely from about 120 to 440 Hz and not below that.
- `AudioGenerators/AudioRatingFFT/<stimulus>_response.png` (14 files, from `LRA_Stimulus_Response.py`): per stimulus, four panels: vibration intensity over time, spectrogram, dominant output frequency over time, and input versus output power spectrum. The raw numbers are in the matching `_fft_full.txt`, `_response.txt` and `_peaks.txt` files.
- Example (`shepard_rising_haptic_response.png`): the output intensity stays roughly constant (about 1.5 g) with small periodic bumps, the dominant frequency stays near 190 to 250 Hz and repeats as a sawtooth, and the output spectrum is concentrated near the 210 Hz resonance. This is what the participants feel: the motor does not produce a clean rising pitch, which fits the flat haptic Shepard line in `dose_response.png`.

**Use:** methods or supplement, to show what the motor actually delivered.

---

## C_risset_ranking.png, C_risset_flashcards.png, C_shepard_ranking.png, C_shepard_flashcards.png

**Question:** what does the signed pattern across stimuli and modalities look like, with every participant visible?

**Layout:** one figure per dataset. X-axis: the seven stimuli ordered from strongest decrease through the constant anchor to strongest increase, then the two illusion stimuli. Three columns per stimulus, one per modality (orange audio, yellow haptic, teal both). Small dots = individual participants (jittered). Diamond with bar = mean +- 1 standard error. Dashed line at 0. Y-axis: normalized signed score (`Score_N`); here a decreasing stimulus should be negative and an increasing one positive.

**How to read:** the order of the means across the stimuli shows whether the modality discriminates between them; the spread of dots shows between-participant disagreement; separation between the three colors at a stimulus shows an effect of modality there.

**What it shows (Risset flashcards example):** the control ramps rise from about -0.55 (60 BPM) to about +0.45 (120 BPM) in audio and audio + haptic, haptic flatter; the 90 BPM anchor is near 0; Risset accelerating is near +0.9 (haptic +0.62); Risset decelerating has a wide spread and a mean near 0 in haptic.

**Caveats:** the bar is a standard error (about a 68% interval), not a 95% CI and not a quartile. Signed scores mix up- and down-going stimuli, so use `direction_means.png` for any "right direction" claim. The participant shape legend was removed and all dots are now round.

**Suggested caption:** "Normalized ratings by stimulus and modality. Small dots: individual participants; diamonds: means +- 1 SE."

**Use:** supplement or an in-text figure when the signed pattern matters.

---

## A_<dataset>.png and B_<dataset>.png (four files each)

- **A:** boxplot of the normalized signed score by modality, pooled over all stimuli, with jittered participant points and significance brackets from paired Bonferroni tests (one value per participant per modality).
- **B:** boxplot of the normalized signed score by stimulus, pooled over modalities, with the same dots and brackets (one value per participant per stimulus).
- **Boxes:** the 25th to 75th percentile, the line is the median, whiskers run to the most extreme point within 1.5 times the box height.

**Caveats:** because up- and down-going stimuli are averaged together, **A** is hard to interpret (positive and negative cancel), and **B** hides modality differences. Both are best kept out of the main text.

**Use:** supplement only.

---

## How to regenerate

From the project root (after `python cleandata.py`):

```
Rscript analysis/Analysis.R     # ANOVA tables, post-hoc tests, contrast
Rscript analysis/Direction.R    # direction_means.png, direction_percent_correct.png
Rscript analysis/Transfer.R     # transfer_*.png, heatmap_*.png
Rscript analysis/DoseTask.R     # dose_response.png, task_agreement.png
Rscript analysis/Plotting.R     # A_, B_, C_ figures
```

If R is not on the PATH, call it as `"C:\Program Files\R\R-4.6.2\bin\Rscript.exe"`.
