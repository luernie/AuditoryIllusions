# ============================================================
# DoseTask.R
# Two extra figures
#   1. dose_response.png     score vs size of the real change (controls) per
#                            modality, with the illusion stimuli alongside
#   2. task_agreement.png    ranking score vs flashcard score per participant
#                            (do the two tasks agree?)
# Also writes data/clean/anova_results/task_agreement.csv
#
# Run from the project root:  Rscript analysis/DoseTask.R
# ============================================================

library(tidyverse)

root_path <- "data/clean/"
fig_dir   <- "figures/"
out_dir   <- paste0(root_path, "anova_results/")
for (d in c(fig_dir, out_dir)) if (!dir.exists(d)) dir.create(d, recursive = TRUE)

source("analysis/stimuli.R")

mod_colors <- c(audio = "#FC4E07", haptic = "#E7B800", both = "#00AFBB")
mod_labels <- c(audio = "Audio only", haptic = "Haptic only", both = "Audio + Haptic")
theme_fig <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), strip.text = element_text(face = "bold"),
        legend.position = "bottom")

ci95 <- function(x) { n <- sum(!is.na(x)); qt(.975, n - 1) * sd(x, na.rm = TRUE) / sqrt(n) }

# ============================================================
# 1. DOSE-RESPONSE (signed Score_N, anchor kept)
# ============================================================
files <- c(risset_ranking = "risset_ranking.txt", risset_flashcards = "risset_flashcards.txt",
           shepard_ranking = "shepard_ranking.txt", shepard_flashcards = "shepard_flashcards.txt")
raw <- purrr::imap_dfr(files, function(f, nm)
  read.table(paste0(root_path, f), header = TRUE, sep = "\t") %>%
    mutate(dataset = nm, family = sub("_.*", "", nm), task = sub(".*_", "", nm))) %>%
  mutate(Modality = factor(Modality, levels = c("audio", "haptic", "both")))

dose_levels <- c(
  "ramp_90to60BPM_12s_210Hz.wav" = "60", "ramp_90to70BPM_12s_210Hz.wav" = "70",
  "ramp_90to90BPM_12s_210Hz.wav" = "90\n(const.)", "ramp_90to110BPM_12s_210Hz.wav" = "110",
  "ramp_90to120BPM_12s_210Hz.wav" = "120",
  "risset_decelerating_haptic.wav" = "Risset\nDecel.", "risset_accelerating_haptic.wav" = "Risset\nAccel.",
  "pitch_decrease_strong_220to110Hz.wav" = "110", "pitch_decrease_mild_220to156Hz.wav" = "156",
  "pitch_constant_220to220Hz.wav" = "220\n(const.)", "pitch_increase_mild_220to311Hz.wav" = "311",
  "pitch_increase_strong_220to440Hz.wav" = "440",
  "shepard_falling_haptic.wav" = "Shepard\nFalling", "shepard_rising_haptic.wav" = "Shepard\nRising")
is_illusion <- names(dose_levels) %in% unlist(ILLUSION_STIMULI)

# per-participant mean first (flashcards have 3 runs), then mean +/- CI over participants
dose <- raw %>%
  filter(Filename %in% names(dose_levels)) %>%
  group_by(dataset, family, task, Modality, Filename, Participant) %>%
  summarise(s = mean(Score_N), .groups = "drop") %>%
  group_by(dataset, family, task, Modality, Filename) %>%
  summarise(m = mean(s), ci = ci95(s), .groups = "drop") %>%
  mutate(illusion = Filename %in% unlist(ILLUSION_STIMULI),
         x = factor(dose_levels[Filename], levels = unique(dose_levels)),
         task = factor(task, levels = c("ranking", "flashcards")))

mk_dose <- function(fam, order_files, xlab) {
  lv <- unname(dose_levels[order_files])
  d <- dose %>% filter(family == fam, Filename %in% order_files) %>%
    mutate(x = factor(dose_levels[Filename], levels = lv))
  ctrl_n <- sum(!order_files %in% unlist(ILLUSION_STIMULI))
  ggplot(d, aes(x, m, color = Modality, group = Modality)) +
    geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
    geom_vline(xintercept = ctrl_n + 0.5, color = "gray70") +
    geom_line(data = d %>% filter(!illusion), linewidth = 0.8,
              position = position_dodge(width = 0.3)) +
    geom_pointrange(aes(ymin = m - ci, ymax = m + ci, shape = illusion),
                    position = position_dodge(width = 0.3), size = 0.45) +
    scale_shape_manual(values = c(`FALSE` = 16, `TRUE` = 18), guide = "none") +
    facet_wrap(~task, ncol = 2, labeller = labeller(task = c(ranking = "Ranking task", flashcards = "Flashcard task"))) +
    scale_color_manual(values = mod_colors, labels = mod_labels, name = NULL) +
    coord_cartesian(ylim = c(-1, 1)) +
    labs(x = xlab, y = "Signed normalised score\n(+ = rated rising / speeding up)") +
    theme_fig
}

p_r <- mk_dose("risset",
  c("ramp_90to60BPM_12s_210Hz.wav", "ramp_90to70BPM_12s_210Hz.wav", "ramp_90to90BPM_12s_210Hz.wav",
    "ramp_90to110BPM_12s_210Hz.wav", "ramp_90to120BPM_12s_210Hz.wav",
    "risset_decelerating_haptic.wav", "risset_accelerating_haptic.wav"),
  "Real tempo ramps (end BPM, start 90)  |  illusion stimuli (diamonds, right of the line)") +
  ggtitle("Risset (tempo)")
p_s <- mk_dose("shepard",
  c("pitch_decrease_strong_220to110Hz.wav", "pitch_decrease_mild_220to156Hz.wav", "pitch_constant_220to220Hz.wav",
    "pitch_increase_mild_220to311Hz.wav", "pitch_increase_strong_220to440Hz.wav",
    "shepard_falling_haptic.wav", "shepard_rising_haptic.wav"),
  "Real pitch glides (end Hz, start 220)  |  illusion stimuli (diamonds, right of the line)") +
  ggtitle("Shepard (pitch)")

# stack the two panels without extra packages
library(grid)
png(paste0(fig_dir, "dose_response.png"), width = 13, height = 10, units = "in", res = 300)
grid.newpage()
pushViewport(viewport(layout = grid.layout(2, 1)))
print(p_r, vp = viewport(layout.pos.row = 1, layout.pos.col = 1))
print(p_s, vp = viewport(layout.pos.row = 2, layout.pos.col = 1))
dev.off()

# ============================================================
# 2. TASK AGREEMENT: ranking vs flashcards, per participant x modality
# ============================================================
dat <- load_direction_data(root_path, "Score_N") %>%
  filter(Filename %in% unlist(ILLUSION_STIMULI)) %>%
  group_by(family, task, Participant, Modality, Filename) %>%
  summarise(s = mean(Score_D), .groups = "drop") %>%
  pivot_wider(names_from = task, values_from = s) %>%
  filter(!is.na(ranking), !is.na(flashcards))

lab <- c("risset_accelerating_haptic.wav" = "Risset Accel.", "risset_decelerating_haptic.wav" = "Risset Decel.",
         "shepard_rising_haptic.wav" = "Shepard Rising", "shepard_falling_haptic.wav" = "Shepard Falling")
dat <- dat %>% mutate(Stimulus = factor(lab[Filename], levels = unname(lab)))

agree <- dat %>% group_by(Stimulus) %>%
  summarise(n = n(), r = cor(ranking, flashcards),
            rho = cor(ranking, flashcards, method = "spearman"), .groups = "drop")
overall <- tibble(Stimulus = "All four", n = nrow(dat), r = cor(dat$ranking, dat$flashcards),
                  rho = cor(dat$ranking, dat$flashcards, method = "spearman"))
agree <- bind_rows(agree, overall)
cat("\n=== Ranking vs flashcard agreement (illusion stimuli, Score_D) ===\n")
print(agree)
write.csv(agree, paste0(out_dir, "task_agreement.csv"), row.names = FALSE)

ann <- agree %>% filter(Stimulus != "All four") %>%
  mutate(label = sprintf("r = %.2f (n = %d)", r, n))

p_t <- ggplot(dat, aes(ranking, flashcards, color = Modality)) +
  geom_hline(yintercept = 0, color = "gray70") + geom_vline(xintercept = 0, color = "gray70") +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray40") +
  geom_point(size = 2.2, alpha = 0.8) +
  geom_text(data = ann, aes(x = -1, y = 1, label = label), inherit.aes = FALSE,
            hjust = 0, vjust = 1, size = 3.6) +
  facet_wrap(~Stimulus, ncol = 2) +
  scale_color_manual(values = mod_colors, labels = mod_labels, name = NULL) +
  coord_fixed(xlim = c(-1, 1), ylim = c(-1, 1)) +
  labs(x = "Ranking-task score (direction-corrected)",
       y = "Flashcard-task score (direction-corrected)",
       caption = "Each point = one participant in one modality. Dashed line = perfect agreement; upper-right = right direction in both tasks.") +
  theme_fig
ggsave(paste0(fig_dir, "task_agreement.png"), p_t, width = 10, height = 10, dpi = 300)

cat("\nSaved figures/dose_response.png and figures/task_agreement.png\n")
