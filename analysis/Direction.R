# ============================================================
# Direction.R
# Direction-corrected scores per stimulus x modality
# ============================================================
# Question this answers:
#   - Is each stimulus rated in the RIGHT direction (positive = right)?
#   - How strongly, compared with the real-change control stimuli?
#   - Do the haptic Risset / Shepard illusion stimuli behave like the controls?
#
# Direction-corrected score (Score_D) = Score_N * expected direction
#   (+1 for "speeding up / rising", -1 for "slowing down / falling").
#   Positive Score_D = rated in the expected direction.
#   Anchor stimuli (constant tempo / pitch) have no direction and are left out.
#
# Outputs
#   data/clean/anova_results/direction_by_stimulus.csv   (mean, 95% CI, % correct)
#   data/clean/anova_results/direction_illusion_rank.csv
#   figures/direction_means.png, figures/direction_percent_correct.png
#
# Run from the project root:  Rscript analysis/Direction.R
# ============================================================

library(tidyverse)

root_path <- "data/clean/"
SCORE_COL <- "Score_N"          # "Score" for the raw-score sensitivity check
tag       <- if (SCORE_COL == "Score_N") "" else "_raw"
out_dir   <- paste0(root_path, "anova_results", tag, "/")
fig_dir   <- "figures/"
for (d in c(out_dir, fig_dir)) if (!dir.exists(d)) dir.create(d, recursive = TRUE)

source("analysis/stimuli.R")

# ---- load ----------------------------------------------------
files <- c(risset_ranking     = "risset_ranking.txt",
           risset_flashcards  = "risset_flashcards.txt",
           shepard_ranking    = "shepard_ranking.txt",
           shepard_flashcards = "shepard_flashcards.txt")

dat <- imap_dfr(files, function(f, nm) {
  read.table(paste0(root_path, f), header = TRUE, sep = "\t") %>%
    mutate(dataset = nm,
           family  = sub("_.*", "", nm),
           task    = sub(".*_", "", nm))
}) %>%
  mutate(Participant = factor(Participant),
         Modality = factor(Modality, levels = c("audio", "haptic", "both"))) %>%
  add_direction(SCORE_COL) %>%
  filter(Direction != 0)          # drop anchors

dat <- dat %>% mutate(
  stim_type = ifelse(Filename %in% unlist(ILLUSION_STIMULI),
                     "Illusion", "Real-change control"))

# ---- summary: one row per dataset x stimulus x modality ------------
ci95 <- function(x) {
  n <- sum(!is.na(x)); se <- sd(x, na.rm = TRUE) / sqrt(n)
  qt(.975, n - 1) * se
}

summ <- dat %>%
  group_by(dataset, family, task, stim_type, Filename, Modality) %>%
  summarise(n           = n(),
            mean_D      = mean(Score_D),
            ci_half     = ci95(Score_D),
            pct_correct = 100 * mean(Score_D > 0),
            pct_zero    = 100 * mean(Score_D == 0),
            pct_wrong   = 100 * mean(Score_D < 0),
            .groups = "drop") %>%
  mutate(ci_low = mean_D - ci_half, ci_high = mean_D + ci_half) %>%
  select(-ci_half)

write.csv(summ, paste0(out_dir, "direction_by_stimulus.csv"), row.names = FALSE)

# ---- print the key comparison -------------------------------------
options(width = 200)
cat("\n=== Direction-corrected mean (95% CI) and % rated in the correct direction ===\n")
cat("Positive = right direction.  CI crossing 0 = not clearly above chance.\n")
for (nm in unique(summ$dataset)) {
  cat(sprintf("\n--- %s ---\n", nm))
  print(summ %>% filter(dataset == nm) %>%
          arrange(Modality, desc(mean_D)) %>%
          transmute(Modality, Stimulus = sub("\\.wav$", "", Filename), stim_type,
                    mean = round(mean_D, 2),
                    CI = sprintf("[%.2f, %.2f]", ci_low, ci_high),
                    pct_correct = round(pct_correct)),
        n = 50)
}

# Rank of the illusion stimuli among the 6 stimuli within each modality
cat("\n=== Rank of each illusion stimulus's mean Score_D among the 6 stimuli (1 = strongest) ===\n")
rank_tbl <- summ %>%
  group_by(dataset, Modality) %>%
  mutate(rank = rank(-mean_D, ties.method = "min")) %>%
  ungroup() %>%
  filter(stim_type == "Illusion") %>%
  transmute(dataset, Modality, Stimulus = sub("\\.wav$", "", Filename),
            mean = round(mean_D, 2), rank)
print(rank_tbl, n = 50)
write.csv(rank_tbl, paste0(out_dir, "direction_illusion_rank.csv"), row.names = FALSE)

# ---- figures -----------------------------------------------------
stim_labels <- c(
  "ramp_90to60BPM_12s_210Hz.wav" = "60 BPM", "ramp_90to70BPM_12s_210Hz.wav" = "70 BPM",
  "ramp_90to110BPM_12s_210Hz.wav" = "110 BPM", "ramp_90to120BPM_12s_210Hz.wav" = "120 BPM",
  "risset_decelerating_haptic.wav" = "Risset\nDecel.", "risset_accelerating_haptic.wav" = "Risset\nAccel.",
  "pitch_decrease_strong_220to110Hz.wav" = "Dec\nStrong", "pitch_decrease_mild_220to156Hz.wav" = "Dec\nMild",
  "pitch_increase_mild_220to311Hz.wav" = "Inc\nMild", "pitch_increase_strong_220to440Hz.wav" = "Inc\nStrong",
  "shepard_falling_haptic.wav" = "Shepard\nFalling", "shepard_rising_haptic.wav" = "Shepard\nRising")
stim_order <- c("ramp_90to60BPM_12s_210Hz.wav", "ramp_90to70BPM_12s_210Hz.wav",
                "ramp_90to110BPM_12s_210Hz.wav", "ramp_90to120BPM_12s_210Hz.wav",
                "risset_decelerating_haptic.wav", "risset_accelerating_haptic.wav",
                "pitch_decrease_strong_220to110Hz.wav", "pitch_decrease_mild_220to156Hz.wav",
                "pitch_increase_mild_220to311Hz.wav", "pitch_increase_strong_220to440Hz.wav",
                "shepard_falling_haptic.wav", "shepard_rising_haptic.wav")
mod_colors <- c(audio = "#FC4E07", haptic = "#E7B800", both = "#00AFBB")
mod_labels <- c(audio = "Audio only", haptic = "Haptic only", both = "Audio + Haptic")
ds_labels  <- c(risset_ranking = "Risset — Ranking", risset_flashcards = "Risset — Flashcards",
                shepard_ranking = "Shepard — Ranking", shepard_flashcards = "Shepard — Flashcards")

plot_df <- summ %>%
  mutate(Filename = factor(Filename, levels = stim_order),
         dataset  = factor(dataset, levels = names(ds_labels)))

theme_dir <- theme_minimal(base_size = 13) +
  theme(axis.text.x = element_text(size = 10), panel.grid.major.x = element_blank(),
        panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
        legend.position = "bottom")

p_means <- ggplot(plot_df, aes(Filename, mean_D, color = Modality)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  geom_pointrange(aes(ymin = ci_low, ymax = ci_high),
                  position = position_dodge(width = 0.6), size = 0.5) +
  facet_wrap(~dataset, scales = "free_x", ncol = 2,
             labeller = labeller(dataset = ds_labels)) +
  scale_x_discrete(labels = stim_labels, drop = TRUE) +
  scale_color_manual(values = mod_colors, labels = mod_labels, name = NULL) +
  labs(x = NULL,
       y = "Direction-corrected score (mean, 95% CI)\n> 0 = rated in the right direction",
       caption = "The two 'Risset' / 'Shepard' items at the right of each panel are the illusion stimuli; the rest are real-change controls.") +
  theme_dir
ggsave(paste0(fig_dir, "direction_means", tag, ".png"), p_means,
       width = 13, height = 8, dpi = 300)

p_pct <- ggplot(plot_df, aes(Filename, pct_correct, fill = Modality)) +
  geom_hline(yintercept = 50, linetype = "dashed", color = "gray40") +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  facet_wrap(~dataset, scales = "free_x", ncol = 2,
             labeller = labeller(dataset = ds_labels)) +
  scale_x_discrete(labels = stim_labels, drop = TRUE) +
  scale_fill_manual(values = mod_colors, labels = mod_labels, name = NULL) +
  coord_cartesian(ylim = c(0, 100)) +
  labs(x = NULL, y = "% of participants rating the right direction") +
  theme_dir
ggsave(paste0(fig_dir, "direction_percent_correct", tag, ".png"), p_pct,
       width = 13, height = 8, dpi = 300)

cat("\nSaved tables to", out_dir, "and figures to", fig_dir, "\n")
