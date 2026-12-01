# Paper Source Notes: Haptic Transfer of the Risset Rhythm and Shepard Tone Illusions

Generated from the project repository on 2026-11-30. Numbers in the results tables come directly from the analysis output files in `data/clean/anova_results/`.

## 0. How to use this document (instructions for the writing assistant)

This file holds everything known about one study so that a paper can be drafted from it. Please follow these rules.

- **Use only facts in this file.** Do not invent participants, results, citations, equipment details, hypotheses or p-values. If something needed for a paper is missing, write a bracketed placeholder such as `[TODO: ethics approval number]` and list it at the end.
- **Do not invent references.** Where a citation is needed, write `[CITE: topic]`. Section 12 lists topics, not references.
- **Report the results as they are.** The results are mixed: one illusion stimulus transfers to haptics, another does not, and the Shepard tone does not transfer at all. Do not describe the findings more positively than the tables support. Section 10 says which claims are and are not supported.
- **Use the numbers in section 8 verbatim** (rounding as given). Direction-corrected scores are defined in section 6; use that term consistently.
- **Statistical language:** this is a small within-subject study (n = 16 to 17). Say "was rated in the intended direction" or "the 95% CI excludes zero" rather than "proves" or "demonstrates".
- **Output format wanted:** a LaTeX-ready paper (Overleaf). Suggested structure is in section 11. Write tables as LaTeX `tabular` or `booktabs`, and refer to figures by the filenames in section 9.

## 1. The study in one paragraph

Participants rated how much each of seven sounds or vibrations seemed to speed up or slow down (the Risset rhythm experiment) or rise or fall in pitch (the Shepard tone experiment), on a scale from -10 to +10. Each stimulus was presented through headphones (audio), through a wrist-worn vibration motor (haptic), or both at once. Five of the seven stimuli in each experiment were real-change controls (actual tempo or pitch ramps, plus a constant-value anchor), and two were the illusion stimuli, which loop continuously and contain no net change over time, so any perceived acceleration, deceleration, rise or fall is illusory. The question was whether the auditory illusions carry over to the sense of touch.

## 2. Research question and hypotheses

Stated by the researcher (confirm the wording before using it as formal hypotheses):

- **Main aim:** test whether auditory Risset-rhythm and Shepard-tone illusions transfer to the haptic modality.
- **Expected outcome as described by the researcher:** the Shepard tone may not work haptically, while the haptic Risset rhythm should at least go in the intended direction and should not be the weakest response compared with the real-change control stimuli.
- No pre-registration or a-priori power analysis is recorded in the repository. `[TODO: state whether the study was pre-registered and how the sample size was chosen]`.

## 3. Participants

- **Sample:** 17 participants (IDs p001 to p017) in the Risset experiment and 16 in the Shepard experiment. Participant p007 completed only the Risset experiment (Shepard data were not collected). The Shepard analyses therefore have n = 16.
- **Demographics** (pre-experiment survey, participants 1 to 17): age 18 to 24 years (M = 20.4, SD = 1.5); gender: 9 male, 8 female (free-text entries "Female", "female", "Woman" counted as female); handedness: 15 right, 2 left.
- **Sensory screening (self-report):** no tactile impairment reported by anyone; one participant reported "a little" hearing impairment (self-diagnosed).
- **Music training (free text):** about 10 of 17 reported some past instrumental training (e.g. piano, violin, trumpet), ranging from a few months to more than 10 years; the remaining participants reported none or left it blank. This field is free text, so treat counts as approximate.
- **Self-rated vibration sensitivity** (0 not at all sensitive to 10 extremely sensitive): M = 5.40, SD = 1.77, range 1.77 to 8.70. **Self-rated haptic experience** (0 none to 10 designed haptic systems): M = 4.45, SD = 2.22, range 0 to 9.01.
- **Data collection period:** survey dates run from July 2026 (p001 to p003) to November 2026 (p004 to p017). Risset and Shepard were run as separate sessions, each with its own post-survey.
- **Exclusions:** none. No participants were excluded from any analysis. A few were flagged for a second look (section 11), but the researcher decided not to exclude anyone at this stage.
- `[TODO: recruitment source, compensation, ethics/IRB approval and informed consent statement]`.

## 4. Apparatus and stimuli

**Hardware (from the code and generator comments; verify the model details):**
- Haptic output: an LRA vibration motor (labelled LRA-ZA-0832 in the generator scripts) driven through a Syntacts board from the computer's audio output, worn at the wrist. The motor was characterized with an MPU-6050 accelerometer: its resonance peak is at about 210 Hz and it tracks commanded frequency faithfully between about 120 and 440 Hz (amplitude about 1.4 to 1.9 g over 100 to 440 Hz, peak 1.94 g at 210 Hz).
- Audio output: headphones on a separate audio device.
- During the haptic-only condition, low-level white noise was played on the headphone device for the duration of each stimulus to mask the motor's sound. During audio-only, only the headphones played. During "both", the stimulus played on both devices at the same time.
- As implemented in the experiment code, the same `.wav` file is sent to whichever device or devices the condition uses. The audio and haptic conditions therefore use identical stimulus files, not separately synthesized versions. `[TODO: confirm; the generators also contain separate audio-carrier versions, but the experiment code plays one file per stimulus]`.

**Experiment 1: Risset rhythm (tempo).** Seven stimuli, each 12 s:

| Type | Stimulus | Description |
| --- | --- | --- |
| Real-change control | Ramp 90 -> 60 BPM | Strong deceleration |
| Real-change control | Ramp 90 -> 70 BPM | Mild deceleration |
| Anchor | Constant 90 BPM | No change |
| Real-change control | Ramp 90 -> 110 BPM | Mild acceleration |
| Real-change control | Ramp 90 -> 120 BPM | Strong acceleration |
| Illusion | Risset accelerating | Looping rhythm intended to sound like continuous speeding up |
| Illusion | Risset decelerating | Looping rhythm intended to sound like continuous slowing down |

The control ramps are linear tempo ramps of 100 ms beeps with a 210 Hz carrier (the motor's resonance peak). The Risset stimuli (from the generator script): 3 simultaneous tempo layers spaced an octave apart, 40 ms pulses with 5 ms raised-cosine ramps, 2 tempo doublings over the 12 s file (9 beats per doubling), a 210 Hz haptic carrier, 44.1 kHz, loops seamlessly; the layer amplitudes follow a raised-cosine weighting with a -3 dB per doubling tilt.

**Experiment 2: Shepard tone (pitch).** Seven stimuli, each 12 s:

| Type | Stimulus | Description |
| --- | --- | --- |
| Real-change control | Pitch 220 -> 110 Hz | -1 octave, logarithmic sweep |
| Real-change control | Pitch 220 -> 156 Hz | -0.5 octave |
| Anchor | Constant 220 Hz | No change |
| Real-change control | Pitch 220 -> 311 Hz | +0.5 octave |
| Real-change control | Pitch 220 -> 440 Hz | +1 octave |
| Illusion | Shepard falling | Looping stimulus intended to sound like continuously falling pitch |
| Illusion | Shepard rising | Looping stimulus intended to sound like continuously rising pitch |

The 220 Hz anchor places the +-1 octave endpoints at 110 and 440 Hz, inside the motor's usable band. The Shepard stimuli (from the generator script): 4 simultaneous layers across a 150 to 400 Hz band (the motor's usable range, equalized to the measured motor response), 2 full sweeps in 12 s, loops seamlessly.

Stimulus file names for the two illusion stimuli end in `_haptic.wav` because they were designed for the haptic motor.

## 5. Design and procedure

- **Design:** fully within-subject. Factors: Modality (audio, haptic, both; 3 levels) and Stimulus (7 levels), separately for each experiment (Risset, Shepard) and each rating task (ranking, flashcards): four datasets in all.
- **Modality order:** counterbalanced with a 6-row Latin square over the three modality blocks; participant number p uses row (p - 1) mod 6. Assignments:

| Participant | Block order (blocks 1 -> 2 -> 3) |
| --- | --- |
| 1 | audio -> haptic -> both |
| 2 | audio -> both -> haptic |
| 3 | haptic -> audio -> both |
| 4 | haptic -> both -> audio |
| 5 | both -> audio -> haptic |
| 6 | both -> haptic -> audio |
| 7 | audio -> haptic -> both |
| 8 | audio -> both -> haptic |
| 9 | haptic -> audio -> both |
| 10 | haptic -> both -> audio |
| 11 | both -> audio -> haptic |
| 12 | both -> haptic -> audio |
| 13 | audio -> haptic -> both |
| 14 | audio -> both -> haptic |
| 15 | haptic -> audio -> both |
| 16 | haptic -> both -> audio |
| 17 | both -> audio -> haptic |

- **Task 1, ranking:** three blocks, one per modality. In each block all seven stimuli were on one screen. Participants could play each stimulus as often as they liked and set a slider from -10 to +10 (resolution 0.1) for each; the slider became active after the stimulus had been played once, and the list re-sorted live by rating. Block 1 to 3 give 21 ratings per participant per experiment. Stimulus order within a screen was shuffled.
- **Task 2, flashcards:** after the ranking blocks, participants did three runs. Each run presented 21 cards (7 stimuli x 3 modalities) one at a time in randomized order, with a play button and a -10 to +10 slider, and breaks between runs (a ready checkbox before continuing). The flashcard score for each participant, modality and stimulus is the mean of the three runs.
- **Instructions:** for the Risset experiment, -10 = strongly slowing down, 0 = no change, +10 = strongly speeding up; for Shepard, -10 = strongly decreasing, 0 = no change, +10 = strongly increasing. Participants were given short definitions of tempo (and haptic tempo) or pitch (and haptic pitch) on screen. Participants could replay a stimulus as many times as they wanted in the ranking task.
- **Surveys:** a pre-experiment survey (demographics, hearing and tactile impairment, music training, self-rated vibration sensitivity, haptic experience) and, after each experiment, a post-survey with NASA Task Load Index style ratings, ease of rating by condition, haptic-audio similarity, and free-text questions.
- Each experiment was run in its own session.

## 6. Data preparation

Pipeline: `experiment` writes to `data/raw/` -> hand-checked copies in `data/sorted/` -> `cleandata.py` -> four analysis files in `data/clean/` -> R scripts.

- **Manual cleaning:** the researcher checked each session for malfunctions. All-zero blocks (a block where every slider was left at 0, indicating a malfunction) were deleted: one for p001, five for p005, one for p006 (all Risset). For p005, one block file (saved as block 2, audio) was relabeled as the block 3 haptic block, because the researcher judged the haptic block had been saved under the wrong label (consistent with the participant's Latin square order; a score comparison with the flashcards was inconclusive). For p006, two real files existed for the block 2 (haptic) restart; the later one was kept. For p008, the Risset ranking summary was rebuilt from the three block files because the session never wrote one. Sorted files for p001 to p003 were not rechecked for all-zero blocks or restarts. `[TODO: recheck]`.
- **Ranking datasets:** 21 raw ratings per participant (3 modalities x 7 stimuli). **Flashcard datasets:** 21 values per participant, each the mean of 3 runs.
- **Raw score** (`Score`): the rating on the -10 to +10 scale.
- **Normalized score** (`Score_N`, used for the main analyses): symmetric per-participant scaling, `Score_N = Score / max(|Score|)`, where the maximum is taken over that participant's 21 values within a dataset (ranking and flashcards are scaled separately; Risset and Shepard are scaled separately). Zero stays zero, the sign is kept, and each participant's strongest response becomes exactly +1 or -1. Rationale: participants use different amounts of the -10 to +10 range. In the ranking task most participants reach both ends (13 of 17 for Risset, 12 of 16 for Shepard); in the flashcards (3-run averages) most do not (for example 7 of 17 never exceed 8 in magnitude in Risset flashcards). Until 2026-11-30 a two-sided scaling was used (positives divided by the largest positive, negatives by the size of the most negative); it was replaced because it stretched lopsided participants unevenly.
- **Direction-corrected score** (`Score_D`): `Score_D = Score_N x expected direction`, where the expected direction is +1 for stimuli that should be rated as speeding up / rising (Risset accelerating, tempo ramps to 110 and 120 BPM, Shepard rising, pitch ramps up) and -1 for slowing down / falling. A positive value always means the stimulus was rated in the intended or correct direction. For real-change controls this is accuracy of direction; for the illusion stimuli, which contain no real change, it is whether the intended illusory percept occurred. The two constant anchor stimuli (90 BPM, 220 Hz) have no direction and are excluded from direction analyses.

## 7. Statistical analysis

All analyses ran in R 4.6.2 (tidyverse, rstatix). Significance level .05, two-sided. Scripts: `analysis/Analysis.R`, `analysis/Direction.R`, `analysis/Plotting.R`.

1. **Two-way repeated-measures ANOVA** (Modality x Stimulus, both within-subject) on `Score_N`, separately for each of the four datasets (`rstatix::anova_test`, type III sums of squares, partial eta squared; Greenhouse-Geisser correction applied where Mauchly's test indicated a sphericity violation, with corrected degrees of freedom reported).
2. **Simple effects** (run when the interaction was significant): one-way repeated-measures ANOVA of Modality at each stimulus (anchor stimuli excluded because they have near zero variance), Bonferroni-corrected over the six remaining stimuli.
3. **Post-hoc comparisons:** Bonferroni-corrected paired t-tests between modalities, on the direction-corrected score averaged over the six non-anchor stimuli (one value per participant per modality).
4. **Planned contrast, haptic vs audio on the illusion stimuli:** per dataset, a paired t-test on the per-participant mean `Score_D` over the two illusion stimuli, Bonferroni-corrected over the 4 datasets (adjusted p = 4 x p). This is the study's main transfer test.
5. **Descriptive direction analysis:** for each stimulus and modality, the mean `Score_D` with a 95% CI (t-based, across participants), the percentage of participants whose `Score_D` was greater than 0, and the rank of each illusion stimulus's mean among the six directional stimuli within a modality.
6. **Sensitivity checks:** the same analyses on raw scores; on alternative scalings (raw, symmetric max, z-score, the earlier two-sided scaling); and with and without participant p017 (see section 11). The conclusions did not change.

Because the ANOVA is on signed scores, the Stimulus main effect is significant by design (the stimuli go in opposite directions) and the Modality main effect averages those opposite signs together, so neither says much alone; interpret the Modality x Stimulus interaction, the planned contrast and the direction-corrected means.

## 8. Results

n = 17 (Risset) or 16 (Shepard). The four datasets: Risset ranking, Risset flashcards, Shepard ranking, Shepard flashcards.

### 8.1 ANOVA (Modality x Stimulus on `Score_N`; Greenhouse-Geisser corrected where needed)

**Risset, ranking task** (n = 17)

| Effect | df num (GG) | df den (GG) | F | p | partial eta^2 |
| --- | --- | --- | --- | --- | --- |
| Modality | 1.88 | 30.08 | 0.54 | .578 | 0.033 |
| Stimulus | 1.65 | 26.46 | 42.13 | < .001 | 0.725 |
| Modality x Stimulus | 5.56 | 88.98 | 1.06 | .393 | 0.062 |

**Risset, flashcard task** (n = 17)

| Effect | df num (GG) | df den (GG) | F | p | partial eta^2 |
| --- | --- | --- | --- | --- | --- |
| Modality | 1.61 | 25.81 | 0.62 | .513 | 0.037 |
| Stimulus | 1.59 | 25.49 | 39.27 | < .001 | 0.711 |
| Modality x Stimulus | 4.94 | 78.99 | 6.49 | < .001 | 0.288 |

**Shepard, ranking task** (n = 16)

| Effect | df num (GG) | df den (GG) | F | p | partial eta^2 |
| --- | --- | --- | --- | --- | --- |
| Modality | 1.82 | 27.24 | 2.66 | .093 | 0.151 |
| Stimulus | 4.28 | 64.20 | 53.93 | < .001 | 0.782 |
| Modality x Stimulus | 3.98 | 59.66 | 10.61 | < .001 | 0.414 |

**Shepard, flashcard task** (n = 16)

| Effect | df num (GG) | df den (GG) | F | p | partial eta^2 |
| --- | --- | --- | --- | --- | --- |
| Modality | 1.23 | 18.46 | 1.75 | .205 | 0.104 |
| Stimulus | 3.19 | 47.83 | 75.90 | < .001 | 0.835 |
| Modality x Stimulus | 3.09 | 46.39 | 25.71 | < .001 | 0.632 |

Summary: the Stimulus effect is significant in all four datasets (large, by design). The Modality main effect is not significant in any dataset. The Modality x Stimulus interaction is significant in Risset flashcards, Shepard ranking and Shepard flashcards, and not significant in Risset ranking, which means that modality changes how the stimuli are rated in three of the four datasets.

### 8.2 Direction-corrected scores: mean [95% CI], % of participants rating the intended direction

Each cell reads: mean `Score_D` [95% CI], percent of participants with `Score_D` > 0. Positive values mean rated in the intended direction; a CI that includes 0 means the stimulus was not reliably rated in the intended direction on average. The constant anchors are omitted.

**Risset, ranking task**

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Ramp 90->60 BPM (control) | +0.74 [+0.59, +0.89], 100% | +0.66 [+0.48, +0.84], 88% | +0.62 [+0.48, +0.75], 100% |
| Ramp 90->70 BPM (control) | +0.44 [+0.32, +0.56], 94% | +0.29 [+0.14, +0.44], 88% | +0.39 [+0.23, +0.55], 100% |
| Ramp 90->110 BPM (control) | +0.27 [+0.10, +0.44], 88% | +0.28 [+0.13, +0.43], 88% | +0.27 [+0.12, +0.41], 88% |
| Ramp 90->120 BPM (control) | +0.47 [+0.35, +0.59], 94% | +0.54 [+0.37, +0.71], 100% | +0.44 [+0.31, +0.57], 94% |
| Risset decelerating (ILLUSION) | +0.33 [-0.04, +0.69], 71% | +0.27 [-0.11, +0.66], 65% | +0.27 [-0.15, +0.69], 65% |
| Risset accelerating (ILLUSION) | +0.82 [+0.61, +1.03], 94% | +0.57 [+0.27, +0.86], 82% | +0.87 [+0.75, +1.00], 100% |

**Risset, flashcard task**

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Ramp 90->60 BPM (control) | +0.55 [+0.42, +0.69], 94% | +0.50 [+0.39, +0.61], 100% | +0.55 [+0.43, +0.68], 94% |
| Ramp 90->70 BPM (control) | +0.47 [+0.36, +0.59], 100% | +0.36 [+0.23, +0.48], 94% | +0.45 [+0.33, +0.57], 94% |
| Ramp 90->110 BPM (control) | +0.22 [+0.09, +0.35], 82% | +0.19 [+0.09, +0.29], 82% | +0.26 [+0.19, +0.34], 100% |
| Ramp 90->120 BPM (control) | +0.46 [+0.33, +0.58], 100% | +0.28 [+0.16, +0.41], 88% | +0.45 [+0.32, +0.58], 94% |
| Risset decelerating (ILLUSION) | +0.36 [-0.01, +0.73], 71% | +0.01 [-0.34, +0.37], 53% | +0.25 [-0.15, +0.65], 59% |
| Risset accelerating (ILLUSION) | +0.88 [+0.76, +0.99], 100% | +0.62 [+0.42, +0.82], 88% | +0.91 [+0.80, +1.02], 100% |

**Shepard, ranking task**

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Pitch -1 octave, 220->110 Hz (control) | +0.84 [+0.74, +0.94], 100% | -0.07 [-0.34, +0.19], 38% | +0.79 [+0.63, +0.95], 100% |
| Pitch -0.5 octave, 220->156 Hz (control) | +0.50 [+0.35, +0.65], 94% | -0.19 [-0.50, +0.12], 31% | +0.45 [+0.22, +0.67], 94% |
| Pitch +0.5 octave, 220->311 Hz (control) | +0.48 [+0.37, +0.58], 100% | +0.18 [-0.17, +0.54], 62% | +0.57 [+0.46, +0.68], 100% |
| Pitch +1 octave, 220->440 Hz (control) | +0.97 [+0.92, +1.01], 100% | +0.20 [-0.18, +0.58], 62% | +0.93 [+0.87, +1.00], 100% |
| Shepard falling (ILLUSION) | +0.45 [+0.31, +0.58], 100% | +0.16 [-0.20, +0.51], 50% | +0.59 [+0.46, +0.72], 100% |
| Shepard rising (ILLUSION) | +0.23 [+0.06, +0.39], 69% | -0.12 [-0.45, +0.21], 31% | +0.23 [+0.09, +0.38], 81% |

**Shepard, flashcard task**

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Pitch -1 octave, 220->110 Hz (control) | +0.77 [+0.68, +0.86], 100% | -0.13 [-0.27, -0.00], 19% | +0.71 [+0.57, +0.84], 94% |
| Pitch -0.5 octave, 220->156 Hz (control) | +0.52 [+0.42, +0.61], 100% | -0.19 [-0.34, -0.05], 19% | +0.44 [+0.32, +0.56], 88% |
| Pitch +0.5 octave, 220->311 Hz (control) | +0.55 [+0.41, +0.68], 100% | +0.14 [-0.08, +0.35], 69% | +0.62 [+0.53, +0.72], 100% |
| Pitch +1 octave, 220->440 Hz (control) | +0.80 [+0.60, +0.99], 94% | +0.20 [-0.11, +0.51], 69% | +0.91 [+0.84, +0.98], 100% |
| Shepard falling (ILLUSION) | +0.41 [+0.23, +0.58], 88% | +0.03 [-0.16, +0.23], 56% | +0.42 [+0.26, +0.59], 88% |
| Shepard rising (ILLUSION) | +0.22 [+0.04, +0.39], 81% | -0.14 [-0.33, +0.04], 31% | +0.26 [+0.07, +0.45], 88% |

### 8.3 Rank of the illusion stimuli among the six directional stimuli (1 = strongest mean)

| Dataset | Illusion stimulus | Modality | Mean direction-corrected score | Rank among the 6 directional stimuli |
| --- | --- | --- | --- | --- |
| Risset, ranking task | Risset accelerating (ILLUSION) | audio | +0.82 | 1 of 6 |
| Risset, ranking task | Risset accelerating (ILLUSION) | haptic | +0.57 | 2 of 6 |
| Risset, ranking task | Risset accelerating (ILLUSION) | both | +0.87 | 1 of 6 |
| Risset, ranking task | Risset decelerating (ILLUSION) | audio | +0.33 | 5 of 6 |
| Risset, ranking task | Risset decelerating (ILLUSION) | haptic | +0.27 | 6 of 6 |
| Risset, ranking task | Risset decelerating (ILLUSION) | both | +0.27 | 5 of 6 |
| Risset, flashcard task | Risset accelerating (ILLUSION) | audio | +0.88 | 1 of 6 |
| Risset, flashcard task | Risset accelerating (ILLUSION) | haptic | +0.62 | 1 of 6 |
| Risset, flashcard task | Risset accelerating (ILLUSION) | both | +0.91 | 1 of 6 |
| Risset, flashcard task | Risset decelerating (ILLUSION) | audio | +0.36 | 5 of 6 |
| Risset, flashcard task | Risset decelerating (ILLUSION) | haptic | +0.01 | 6 of 6 |
| Risset, flashcard task | Risset decelerating (ILLUSION) | both | +0.25 | 6 of 6 |
| Shepard, ranking task | Shepard falling (ILLUSION) | audio | +0.45 | 5 of 6 |
| Shepard, ranking task | Shepard falling (ILLUSION) | haptic | +0.16 | 3 of 6 |
| Shepard, ranking task | Shepard falling (ILLUSION) | both | +0.59 | 3 of 6 |
| Shepard, ranking task | Shepard rising (ILLUSION) | audio | +0.23 | 6 of 6 |
| Shepard, ranking task | Shepard rising (ILLUSION) | haptic | -0.12 | 5 of 6 |
| Shepard, ranking task | Shepard rising (ILLUSION) | both | +0.23 | 6 of 6 |
| Shepard, flashcard task | Shepard falling (ILLUSION) | audio | +0.41 | 5 of 6 |
| Shepard, flashcard task | Shepard falling (ILLUSION) | haptic | +0.03 | 3 of 6 |
| Shepard, flashcard task | Shepard falling (ILLUSION) | both | +0.42 | 5 of 6 |
| Shepard, flashcard task | Shepard rising (ILLUSION) | audio | +0.22 | 6 of 6 |
| Shepard, flashcard task | Shepard rising (ILLUSION) | haptic | -0.14 | 5 of 6 |
| Shepard, flashcard task | Shepard rising (ILLUSION) | both | +0.26 | 6 of 6 |

### 8.4 Key descriptive findings for the haptic-only condition

(Values from the tables above; flashcard task unless stated.)

- **Risset accelerating (haptic only):** mean +0.62 [+0.42, +0.82], 88% of participants in the intended direction; ranks 1st of 6 stimuli in the flashcards and 2nd in the ranking (mean +0.57, 82%).
- **Risset decelerating (haptic only):** mean +0.01 [-0.34, +0.37], 53% in the intended direction in the flashcards (ranking: +0.27 [-0.11, +0.66], 65%); ranks last of 6 in both tasks. The CI includes 0, so there is no reliable deceleration percept. Participants split, with some rating it strongly as slowing down and some as speeding up.
- **The Risset decelerating stimulus is also weak in audio:** audio only +0.36 [-0.01, +0.73] (71%) in the flashcards and +0.33 [-0.04, +0.69] (71%) in the ranking, so the weakness of the decelerating illusion is not specific to haptics.
- **Shepard (haptic only):** falling +0.03 [-0.16, +0.23] (56%) and rising -0.14 [-0.33, +0.04] (31%) in the flashcards; falling +0.16 and rising -0.12 in the ranking (all CIs include 0). The haptic Shepard illusions are not rated in the intended direction.
- **Haptic Shepard real-change controls also fail:** the two real decreasing-pitch controls have negative direction-corrected means in the flashcards (-0.13 and -0.19; only 19% of participants correct) and the increasing-pitch controls are only weakly positive (+0.14 and +0.20, CIs include 0). Pitch direction is therefore not conveyed by this haptic stimulus even when the pitch really changes, which points to the stimulus, not the illusion, as the limitation.
- **Audio and audio + haptic:** all Shepard stimuli, including both illusions, are rated in the intended direction (CIs above 0), with the illusions weaker than the real-change controls (ranks 5th or 6th of 6 in audio, and 3rd to 6th in the combined condition). Audio and the combined condition look similar; adding haptics did not visibly help or hurt.
- **Risset controls (all modalities):** the real tempo ramps are rated in the intended direction in all three modalities (CIs above 0, mostly 82% to 100% of participants), but haptic-only ratings are somewhat compressed (for example the 90 -> 120 BPM ramp: +0.28 in haptic vs +0.46 in audio).

### 8.5 Planned contrast: haptic vs audio on the two illusion stimuli (direction-corrected, paired t-test)

| Dataset | Mean audio | Mean haptic | Haptic - audio [95% CI] | t | p | p (Bonferroni x4) |
| --- | --- | --- | --- | --- | --- | --- |
| Risset, ranking task | +0.57 | +0.42 | -0.15 [-0.41, +0.11] | t(16) = -1.25 | .228 | .912 |
| Risset, flashcard task | +0.62 | +0.32 | -0.30 [-0.47, -0.13] | t(16) = -3.79 | .002 | .006 |
| Shepard, ranking task | +0.34 | +0.02 | -0.32 [-0.57, -0.07] | t(15) = -2.68 | .017 | .069 |
| Shepard, flashcard task | +0.31 | -0.05 | -0.37 [-0.53, -0.21] | t(15) = -4.87 | < .001 | < .001 |

Haptic is rated lower than audio in all four datasets. The difference is clear in Risset flashcards and Shepard flashcards, and does not survive the Bonferroni correction in Shepard ranking (adjusted p = .069) or in Risset ranking (adjusted p = .91). With raw scores (-10 to +10 scale) the pattern is the same:

| Dataset | Mean audio (raw, -10..+10) | Mean haptic (raw) | Haptic - audio | t | p | p (Bonferroni x4) |
| --- | --- | --- | --- | --- | --- | --- |
| Risset, ranking task | +5.58 | +4.04 | -1.54 | t(16) = -1.29 | .216 | .863 |
| Risset, flashcard task | +4.95 | +2.61 | -2.33 | t(16) = -3.61 | .002 | .009 |
| Shepard, ranking task | +3.23 | +0.14 | -3.08 | t(15) = -2.62 | .019 | .078 |
| Shepard, flashcard task | +2.87 | -0.50 | -3.37 | t(15) = -4.59 | < .001 | .001 |

Note that the contrast averages the two illusion stimuli of a pair, and in Risset the two behave differently (accelerating transfers, decelerating does not), so the pooled haptic mean (+0.32 in flashcards) hides that asymmetry.

### 8.6 Modality comparisons (direction-corrected score, mean over the six directional stimuli per participant; Bonferroni over 3 pairs)

| Dataset | Comparison | p (unadjusted) | p (Bonferroni) |
| --- | --- | --- | --- |
| Risset, ranking task | audio vs haptic | .056 | .168 |
| Risset, ranking task | audio vs both | .365 | 1.000 |
| Risset, ranking task | haptic vs both | .452 | 1.000 |
| Risset, flashcard task | audio vs haptic | < .001 | .002 |
| Risset, flashcard task | audio vs both | .644 | 1.000 |
| Risset, flashcard task | haptic vs both | < .001 | .001 |
| Shepard, ranking task | audio vs haptic | < .001 | < .001 |
| Shepard, ranking task | audio vs both | .349 | 1.000 |
| Shepard, ranking task | haptic vs both | < .001 | < .001 |
| Shepard, flashcard task | audio vs haptic | < .001 | < .001 |
| Shepard, flashcard task | audio vs both | .521 | 1.000 |
| Shepard, flashcard task | haptic vs both | < .001 | < .001 |

Audio and audio + haptic never differ. Haptic differs from both in Risset flashcards and in both Shepard tasks, and not in Risset ranking.

### 8.7 Simple effects of Modality at each stimulus (only for datasets with a significant interaction; Bonferroni over 6 stimuli)

| Dataset | Stimulus | Modality effect | p | p (Bonferroni over 6 stimuli) | partial eta^2 |
| --- | --- | --- | --- | --- | --- |
| Risset, flashcard task | Ramp 90->110 BPM (control) | F(2.00, 32.00) = 1.36 | .272 | 1.000 | 0.078 |
| Risset, flashcard task | Ramp 90->120 BPM (control) | F(2.00, 32.00) = 6.75 | .004 | .024 | 0.297 |
| Risset, flashcard task | Ramp 90->60 BPM (control) | F(2.00, 32.00) = 1.07 | .355 | 1.000 | 0.063 |
| Risset, flashcard task | Ramp 90->70 BPM (control) | F(1.36, 21.75) = 2.15 | .152 | .912 | 0.118 |
| Risset, flashcard task | Risset accelerating (ILLUSION) | F(1.24, 19.89) = 6.72 | .013 | .078 | 0.296 |
| Risset, flashcard task | Risset decelerating (ILLUSION) | F(2.00, 32.00) = 7.65 | .002 | .012 | 0.323 |
| Shepard, ranking task | Pitch -0.5 octave, 220->156 Hz (control) | F(2.00, 30.00) = 11.99 | < .001 | < .001 | 0.444 |
| Shepard, ranking task | Pitch -1 octave, 220->110 Hz (control) | F(1.37, 20.62) = 33.22 | < .001 | < .001 | 0.689 |
| Shepard, ranking task | Pitch +0.5 octave, 220->311 Hz (control) | F(1.08, 16.13) = 3.69 | .070 | .420 | 0.197 |
| Shepard, ranking task | Pitch +1 octave, 220->440 Hz (control) | F(1.02, 15.27) = 16.40 | < .001 | .006 | 0.522 |
| Shepard, ranking task | Shepard falling (ILLUSION) | F(1.17, 17.58) = 4.43 | .045 | .270 | 0.228 |
| Shepard, ranking task | Shepard rising (ILLUSION) | F(1.06, 15.94) = 3.14 | .094 | .564 | 0.173 |
| Shepard, flashcard task | Pitch -0.5 octave, 220->156 Hz (control) | F(1.35, 20.21) = 63.93 | < .001 | < .001 | 0.810 |
| Shepard, flashcard task | Pitch -1 octave, 220->110 Hz (control) | F(2.00, 30.00) = 111.22 | < .001 | < .001 | 0.881 |
| Shepard, flashcard task | Pitch +0.5 octave, 220->311 Hz (control) | F(1.09, 16.42) = 9.65 | .006 | .036 | 0.391 |
| Shepard, flashcard task | Pitch +1 octave, 220->440 Hz (control) | F(1.33, 19.95) = 11.99 | .001 | .006 | 0.444 |
| Shepard, flashcard task | Shepard falling (ILLUSION) | F(1.23, 18.40) = 9.39 | .004 | .024 | 0.385 |
| Shepard, flashcard task | Shepard rising (ILLUSION) | F(2.00, 30.00) = 6.92 | .003 | .018 | 0.316 |

### 8.8 Sensitivity analyses

- **Scaling:** results were compared across the current symmetric scaling, raw scores, a symmetric max scaling, z-scores and the earlier two-sided scaling. In all four datasets the pattern was the same: Risset ranking interaction not significant and haptic-vs-audio contrast not significant; Risset flashcards interaction significant and haptic below audio; Shepard ranking and Shepard flashcards interactions significant and haptic below audio.
- **Excluding p017** (the participant with the most unusual pattern, see section 11): no conclusion changed.
- **Raw-score analysis** reproduces the contrast results above.

### 8.9 Post-experiment survey (mean (SD); latest session per participant)

| Item | Risset (n = 17), mean (SD) | Shepard (n = 16), mean (SD) |
| --- | --- | --- |
| Mental demand (0 very low, 10 very high) | 5.88 (2.34) | 4.82 (2.37) |
| Temporal demand (0 never rushed, 10 always rushed) | 1.44 (1.72) | 1.87 (2.37) |
| Performance (reversed: 0 perfect, 10 failure) | 4.36 (1.82) | 4.58 (2.02) |
| Effort (0 very low, 10 very high) | 5.69 (2.33) | 5.93 (2.15) |
| Frustration (0 not at all, 10 very much) | 3.35 (2.15) | 3.74 (2.56) |
| Confidence (0 not at all, 10 extremely) | 4.42 (2.17) | 3.96 (2.10) |
| Overall task difficulty (0 very easy, 10 very hard) | 5.07 (2.54) | 5.25 (2.70) |
| Difficulty of rating, audio only (0 very easy, 10 very hard) | 3.65 (2.02) | 1.18 (1.01) |
| Difficulty of rating, haptic only (0 very easy, 10 very hard) | 5.68 (1.98) | 7.41 (1.58) |
| Difficulty of rating, audio + haptic (0 very easy, 10 very hard) | 2.98 (2.58) | 1.93 (2.47) |
| Haptic felt like the audio (0 completely different, 10 essentially the same) | 7.57 (2.01) | 5.02 (2.59) |

Participants found haptic-only rating the hardest in the Shepard experiment (7.41 on a 0 to 10 difficulty scale, vs 1.18 for audio-only), in line with the behavioral results; in the Risset experiment haptic-only was moderately hard (5.68, vs 3.65 for audio-only and 2.98 for audio + haptic). Perceived similarity between the vibration and the audio was higher for Risset (7.57) than for Shepard (5.02). Overall workload ratings were moderate. Several participants commented in free text that the wide -10 to +10 scale was hard to use and that counting beats or relating tempo to their own heart rate was a strategy; one suggested a smaller discrete scale and noted a possible learning effect. `[TODO: add selected qualitative quotes from Survey/post_survey_responses.xlsx if needed]`.

## 9. Figures (all in `figures/`)

| File | What it shows | Suggested use |
| --- | --- | --- |
| `direction_means.png` | Direction-corrected mean score with 95% CI for each directional stimulus, colored by modality, one panel per dataset (Risset ranking, Risset flashcards, Shepard ranking, Shepard flashcards). Above 0 = intended direction. | Main results figure |
| `direction_percent_correct.png` | The percent of participants rating each stimulus in the intended direction, same layout; dashed line at 50% | Supplement or companion to the main figure |
| `transfer_ratio.png` | Haptic mean divided by audio mean for each directional stimulus (1 = haptic matches audio, 0 = no transfer), bootstrap 95% CI over participants; illusion stimuli in blue | Headline "how much transfers" figure; illusion vs controls. Ratios are unstable when the audio mean is near 0 (Risset decelerating), so note the wide CI |
| `transfer_slopes.png` | Each participant's audio-to-haptic change on the four illusion stimuli (grey lines), group mean in blue, with "k of n lower in haptic" per panel | Shows who transfers; supports the individual-differences point |
| `transfer_distributions.png` | Violins and individual points for the four illusion stimuli by modality, white diamond = mean | Shows the two-cluster split on Risset decelerating that a mean and CI hide |
| `heatmap_risset.png`, `heatmap_shepard.png` | Participant by stimulus by modality heatmap of the direction-corrected score (blue = intended direction, orange = opposite), participants sorted by overall mean | Supplement: shows whether weak results come from a few participants or a whole stimulus |
| `dose_response.png` | Signed normalized score against the size of the real tempo (Risset) or pitch (Shepard) change, by modality and task, with the illusion stimuli as diamonds to the right of a divider; means with 95% CIs | Main-text figure for the claim that haptic carries real tempo changes like audio does (lines overlap) but is flat for real pitch changes (haptic only is about +0.1 to +0.2 across all five pitch stimuli, while audio and audio + haptic rise from about -0.8 to +0.9). Note the motor does follow the real pitch glides, so this is a perception result |
| `task_agreement.png` | Ranking score against flashcard score per participant and modality for the four illusion stimuli, dashed equality line, Pearson r per panel | Reliability check: overall r = 0.74 (Risset accelerating 0.77, Risset decelerating 0.74, Shepard falling 0.59, Shepard rising 0.53). Points are not independent, so r is descriptive |
| `lra_frequency_response.png` (in `AudioGenerators/motor_characterization/`) | Motor sweep from 0 to 600 Hz: RMS acceleration (peak 1.94 g at 210 Hz) and measured against commanded frequency | Methods or supplement: motor characterization |
| `<stimulus>_response.png` (14 files, in `AudioGenerators/AudioRatingFFT/`) | For each stimulus: vibration intensity over time, spectrogram, dominant frequency over time, input vs output spectrum | Methods or supplement: shows the motor produces clean pulses for real tempo ramps (14 to 20 pulses; fewer for slower ramps), shallower and denser pulses for Risset (29 to 31), a faithful rising or falling frequency for real pitch glides (dominant frequency 241 to 403 Hz for the 220 to 440 Hz stimulus), and a steady vibration with no net frequency trend for Shepard. See `docs/FIGURES.md` for the full description of each figure |
| `C_<dataset>.png` (4 files) | Each participant's normalized score (dots), plus mean +- 1 SE, by stimulus and modality, signed (not direction-corrected) | Shows the raw pattern and between-participant spread, including the split on the decelerating Risset stimulus |
| `A_<dataset>.png` (4 files) | Boxplots of normalized score by modality (pooled over stimuli) | Probably supplement only (pooling over opposite-direction stimuli) |
| `B_<dataset>.png` (4 files) | Boxplots of normalized score by stimulus (pooled over modalities) | Probably supplement only |

## 10. What the data do and do not support

**Supported:**
- The Risset accelerating stimulus is rated in the intended direction through haptics alone, with a large majority of participants (88% in flashcards), and its rank among the stimuli is at or near the top (1st in flashcards, 2nd in ranking).
- Haptic-only responses are generally compressed and weaker than audio, for the illusion stimuli and for the real-change controls.
- The haptic Shepard stimuli (illusion and real-change) are not rated in the correct direction by haptic-only presentation.
- Audio and audio + haptic perform similarly.

**Not supported (avoid claiming):**
- That the Risset decelerating illusion transfers to haptics (mean about 0, CI includes 0), or that haptic Risset is a full transfer of the auditory illusion in both directions.
- That the Shepard illusion transfers to haptics (it does not, and neither do the real pitch controls).
- That adding haptics to audio improves perception (no difference between audio and audio + haptic).
- Any causal or mechanism claim about why the Shepard stimulus fails; the data point to the stimulus (haptic pitch direction is not conveyed even for real sweeps), not to the illusion.
- Strong population-level claims: n = 16 to 17, mostly university-age adults.

**A note on the Risset result:** because both the real-change controls and the illusion stimuli are scored by direction, "the illusion works" means participants perceived the intended direction on a stimulus that has no net tempo change. Comparing the illusion stimulus with the real-change controls gives context for magnitude: in the flashcards, haptic Risset accelerating (+0.62) is larger than every haptic real-change tempo ramp (+0.19 to +0.50) and comparable in the ranking (+0.57 vs +0.28 to +0.66), whereas decelerating (+0.01 flashcards, +0.27 ranking) is smaller than all of them.

## 11. Limitations to state

- Small sample (n = 17 and 16), young adults, no a-priori power analysis recorded.
- The same stimulus file is used for audio and haptic presentation, so an audio-only difference can reflect stimulus design (the files are tuned to the motor's 210 Hz resonance and band, not to the ear) rather than modality alone. The audio condition's ratings are therefore for tones in the motor's band played through headphones.
- Haptic-only trials played masking noise on the headphones, which may have been a distraction.
- Two different rating tasks (ranking and flashcards) agree in broad pattern but not in every detail (for example the Risset ranking interaction was not significant while the flashcard interaction was). Flashcard scores are 3-run averages.
- A -10 to +10 slider with 0.1 resolution is a wide scale; some participants said it was hard to use, and individuals use different parts of the scale (handled by per-participant scaling, which has its own limits: the scaled scores are bounded at +-1 and every participant's strongest response is fixed at +-1).
- Normality (Shapiro-Wilk) was violated in 6 to 13 of 21 modality-by-stimulus cells per dataset; with n of 16 to 17 these tests have low power, and the bounded scores make non-normality expected. Greenhouse-Geisser correction was applied; non-parametric or mixed-effects models were not run.
- Four datasets were analyzed separately and the Bonferroni correction applies within each family of tests, not across all datasets, apart from the planned contrast, which is corrected over 4. The direction-corrected means have CIs but no formal omnibus test.
- No participants were excluded. Some participants appear to have rated inconsistently: p017 rated the decelerating Risset as speeding up in haptic and combined presentation and the real slowing ramps near zero, with erratic haptic Shepard flashcards; p004 (Shepard) had very low agreement between the three flashcard runs (r = 0.21) and between ranking and flashcards (r = 0.34); p006 (Risset) rated the real tempo ramps in the correct direction only about half the time. The researcher also suspects that some participants rushed through without listening to full stimuli. Removing p017 did not change any conclusion. `[TODO: decide on and pre-specify an exclusion rule, then report results with and without excluded participants]`.
- Session data for p001 to p003 were collected earlier and were not rechecked for all-zero blocks or restarts; the p005 block relabeling was a judgment call (section 6).
- The order of the two experiments across sessions and the exact time between sessions were not controlled or recorded here. `[TODO: add if known]`.

## 12. Suggested paper structure

1. **Abstract** (about 150 words): the question, the design (3 modalities x 7 stimuli, two experiments, n = 16 to 17), and the main result: haptic Risset accelerating transferred, decelerating did not, Shepard did not.
2. **Introduction:** `[CITE: Shepard tone / Risset rhythm auditory illusions]`; `[CITE: haptic and tactile perception of pitch and rhythm / cross-modal transfer]`; `[CITE: wearable or LRA haptic displays; Syntacts]`; research gap and the question.
3. **Methods:** participants (section 3), apparatus and stimuli (section 4), design and procedure (section 5), data preparation (section 6), statistical analysis (section 7).
4. **Results:** 8.1 (ANOVA) briefly, then 8.2 and 8.3 with `direction_means.png` as the main figure, then 8.5 (planned contrast), 8.6 and 8.7 briefly, 8.8 (sensitivity) in one paragraph; survey results (8.9) in a short subsection.
5. **Discussion:** summarize in the order Risset accelerating, Risset decelerating, Shepard; compare illusion stimuli with the real-change controls; discuss why the Risset accelerating stimulus may transfer (rhythm is conveyed well by tactile pulses `[CITE]`) and why haptic pitch direction fails (motor band, tactile pitch resolution `[CITE]`); present these as possible explanations, not findings. Limitations from section 11. Future work: other actuators or sites on the body, longer exposures, a smaller rating scale, and a mixed-effects model.
6. **Conclusion:** two or three sentences stating the mixed result without overstating.

## 13. Things you need to supply or verify

- Title, authors, affiliations, venue and page or word limits.
- Ethics approval, consent, recruitment and compensation details.
- Pre-registration or power analysis statement, if any.
- Confirm that the same stimulus file is used for audio and haptic presentation, and the exact carrier frequencies and generation parameters of the `_haptic.wav` illusion files actually used (section 4 uses the generator script defaults).
- Hardware details: motor model, driver board, headphone model, where on the wrist the motor sat, and how the volume and vibration amplitude were set.
- Whether the hypotheses in section 2 match what the researcher wants to state.
- Recheck of the p001 to p003 sorted files.
- Decide whether to apply an exclusion rule (section 11) and rerun.
- Real references (none are provided here).

## 14. Appendix: signed raw ratings, mean (SD)

For reference, the unscaled mean rating (-10 to +10 scale, signed) for each stimulus and modality, across participants. These are not direction-corrected.

**Risset, ranking task** (signed raw rating, mean (SD) across participants)

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Ramp 90->60 BPM (control) | -7.32 (2.98) | -6.39 (3.49) | -6.04 (2.75) |
| Ramp 90->70 BPM (control) | -4.28 (2.24) | -2.74 (2.83) | -3.81 (3.09) |
| Constant 90 BPM (anchor) | -0.91 (2.81) | -0.72 (2.80) | -1.59 (2.86) |
| Ramp 90->110 BPM (control) | +2.58 (3.10) | +2.78 (2.87) | +2.62 (2.81) |
| Ramp 90->120 BPM (control) | +4.58 (2.29) | +5.26 (3.39) | +4.33 (2.46) |
| Risset decelerating (ILLUSION) | -3.14 (7.02) | -2.68 (7.25) | -2.61 (8.08) |
| Risset accelerating (ILLUSION) | +8.02 (4.00) | +5.41 (5.58) | +8.56 (2.60) |

**Risset, flashcard task** (signed raw rating, mean (SD) across participants)

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Ramp 90->60 BPM (control) | -4.46 (2.10) | -4.02 (1.85) | -4.50 (2.02) |
| Ramp 90->70 BPM (control) | -3.84 (1.82) | -2.82 (1.89) | -3.70 (1.89) |
| Constant 90 BPM (anchor) | -0.95 (1.54) | -0.38 (1.74) | -0.80 (1.62) |
| Ramp 90->110 BPM (control) | +1.73 (2.19) | +1.45 (1.61) | +2.11 (1.24) |
| Ramp 90->120 BPM (control) | +3.62 (1.80) | +2.18 (1.94) | +3.66 (2.14) |
| Risset decelerating (ILLUSION) | -2.78 (6.37) | -0.10 (5.89) | -1.90 (6.75) |
| Risset accelerating (ILLUSION) | +7.11 (2.10) | +5.13 (3.44) | +7.42 (2.14) |

**Shepard, ranking task** (signed raw rating, mean (SD) across participants)

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Pitch -1 octave, 220->110 Hz (control) | -8.18 (2.06) | +0.62 (4.86) | -7.57 (2.83) |
| Pitch -0.5 octave, 220->156 Hz (control) | -4.94 (2.86) | +1.93 (5.73) | -4.27 (4.16) |
| Constant 220 Hz (anchor) | -0.33 (2.36) | +0.91 (4.43) | +0.74 (2.29) |
| Pitch +0.5 octave, 220->311 Hz (control) | +4.56 (1.84) | +1.66 (6.37) | +5.49 (2.12) |
| Pitch +1 octave, 220->440 Hz (control) | +9.33 (1.01) | +2.00 (6.95) | +8.99 (1.33) |
| Shepard falling (ILLUSION) | -4.29 (2.34) | -1.46 (6.52) | -5.71 (2.48) |
| Shepard rising (ILLUSION) | +2.17 (3.01) | -1.18 (6.14) | +2.24 (2.71) |

**Shepard, flashcard task** (signed raw rating, mean (SD) across participants)

| Stimulus | Audio only | Haptic only | Audio + Haptic |
| --- | --- | --- | --- |
| Pitch -1 octave, 220->110 Hz (control) | -7.09 (1.82) | +1.22 (2.26) | -6.56 (2.54) |
| Pitch -0.5 octave, 220->156 Hz (control) | -4.73 (1.77) | +1.75 (2.33) | -4.06 (2.21) |
| Constant 220 Hz (anchor) | +0.43 (1.99) | +1.62 (2.29) | +0.25 (2.34) |
| Pitch +0.5 octave, 220->311 Hz (control) | +5.07 (2.44) | +1.25 (3.54) | +5.70 (1.74) |
| Pitch +1 octave, 220->440 Hz (control) | +7.37 (3.39) | +1.82 (5.26) | +8.35 (1.52) |
| Shepard falling (ILLUSION) | -3.72 (3.07) | -0.37 (3.26) | -3.90 (2.98) |
| Shepard rising (ILLUSION) | +2.03 (2.93) | -1.37 (3.25) | +2.46 (3.31) |
