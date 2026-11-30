# ============================================================
# Transfer.R
# Figures about how well the haptic modality carries each stimulus
# ============================================================
# Uses the direction-corrected score Score_D (positive = rated in the
# intended direction; see Direction.R / stimuli.R).
#
#   1. transfer_ratio.png          haptic mean / audio mean per stimulus
#   2. transfer_slopes.png         each participant's audio -> haptic change,
#                                  illusion stimuli only
#   3. transfer_distributions.png  distribution of ratings for the illusion
#                                  stimuli, by modality
#   4. heatmap_risset.png, heatmap_shepard.png
#                                  participant x stimulus x modality
# Also writes data/clean/anova_results/transfer_ratio.csv
#
# Run from the project root:  Rscript analysis/Transfer.R
# ============================================================

library(tidyverse)

root_path <- "data/clean/"
fig_dir   <- "figures/"
out_dir   <- paste0(root_path, "anova_results/")
for (d in c(fig_dir, out_dir)) if (!dir.exists(d)) dir.create(d, recursive = TRUE)

source("analysis/stimuli.R")
dat <- load_direction_data(root_path, "Score_N")

# ---- labels, order, colours ----------------------------------
stim_labels <- c(
  "ramp_90to60BPM_12s_210Hz.wav" = "60 BPM", "ramp_90to70BPM_12s_210Hz.wav" = "70 BPM",
  "ramp_90to110BPM_12s_210Hz.wav" = "110 BPM", "ramp_90to120BPM_12s_210Hz.wav" = "120 BPM",
  "risset_decelerating_haptic.wav" = "Risset\nDecel.", "risset_accelerating_haptic.wav" = "Risset\nAccel.",
  "pitch_decrease_strong_220to110Hz.wav" = "Dec\nStrong", "pitch_decrease_mild_220to156Hz.wav" = "Dec\nMild",
  "pitch_increase_mild_220to311Hz.wav" = "Inc\nMild", "pitch_increase_strong_220to440Hz.wav" = "Inc\nStrong",
  "shepard_falling_haptic.wav" = "Shepard\nFalling", "shepard_rising_haptic.wav" = "Shepard\nRising")
stim_order <- names(stim_labels)
illusion_order <- c("risset_decelerating_haptic.wav", "risset_accelerating_haptic.wav",
                    "shepard_falling_haptic.wav", "shepard_rising_haptic.wav")

ds_labels <- c(risset_ranking = "Risset - Ranking", risset_flashcards = "Risset - Flashcards",
               shepard_ranking = "Shepard - Ranking", shepard_flashcards = "Shepard - Flashcards")
task_labels <- c(ranking = "Ranking task", flashcards = "Flashcard task")

mod_colors <- c(audio = "#FC4E07", haptic = "#E7B800", both = "#00AFBB")   # as in the other figures
mod_labels <- c(audio = "Audio only", haptic = "Haptic only", both = "Audio + Haptic")

# neutral inks and a blue / grey-midpoint / orange diverging pair
INK_BLUE   <- "#257de0"
INK_ORANGE <- "#f47230"
INK_MID    <- "#efefef"
INK_GREY   <- "#8a8a8a"

theme_fig <- theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.x = element_blank(),
        strip.text = element_text(face = "bold"), legend.position = "bottom")

dat <- dat %>% mutate(
  Filename = factor(Filename, levels = stim_order),
  dataset  = factor(dataset, levels = names(ds_labels)),
  task     = factor(task, levels = names(task_labels)))

# ============================================================
# 1. TRANSFER RATIO: haptic mean / audio mean, bootstrap CI over participants
# ============================================================
set.seed(2026)
B <- 5000

ratio_one <- function(d) {
  # d: rows for one dataset x stimulus, columns Participant, Modality, Score_D
  w <- d %>% filter(Modality %in% c("audio", "haptic")) %>%
    select(Participant, Modality, Score_D) %>%
    pivot_wider(names_from = Modality, values_from = Score_D)
  est <- mean(w$haptic) / mean(w$audio)
  n <- nrow(w)
  boots <- replicate(B, {
    i <- sample.int(n, n, replace = TRUE)
    mean(w$haptic[i]) / mean(w$audio[i])
  })
  tibble(n = n, mean_audio = mean(w$audio), mean_haptic = mean(w$haptic), ratio = est,
         ci_low = unname(quantile(boots, .025, na.rm = TRUE)),
         ci_high = unname(quantile(boots, .975, na.rm = TRUE)))
}

ratio_tbl <- dat %>%
  group_by(dataset, family, task, stim_type, Filename) %>%
  group_modify(~ ratio_one(.x)) %>%
  ungroup()
write.csv(ratio_tbl, paste0(out_dir, "transfer_ratio.csv"), row.names = FALSE)

cat("\n=== Transfer ratio (haptic mean / audio mean; 1 = haptic matches audio, 0 = nothing transfers) ===\n")
print(ratio_tbl %>% transmute(dataset, Stimulus = sub("\\.wav$", "", Filename), stim_type,
                              audio = round(mean_audio, 2), haptic = round(mean_haptic, 2),
                              ratio = round(ratio, 2),
                              CI = sprintf("[%.2f, %.2f]", ci_low, ci_high)), n = 60)

Y_LO <- -1.5; Y_HI <- 2.5
trunc_n <- sum(ratio_tbl$ci_low < Y_LO | ratio_tbl$ci_high > Y_HI)

p1 <- ggplot(ratio_tbl, aes(Filename, ratio, color = stim_type)) +
  geom_hline(yintercept = 1, linetype = "dotted", color = "gray40") +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  geom_linerange(aes(ymin = pmax(ci_low, Y_LO), ymax = pmin(ci_high, Y_HI)), linewidth = 0.8) +
  geom_point(size = 3) +
  facet_wrap(~dataset, scales = "free_x", ncol = 2, labeller = labeller(dataset = ds_labels)) +
  scale_x_discrete(labels = stim_labels, drop = TRUE) +
  scale_color_manual(values = c("Illusion" = INK_BLUE, "Real-change control" = INK_GREY), name = NULL) +
  coord_cartesian(ylim = c(Y_LO, Y_HI)) +
  labs(x = NULL,
       y = "Transfer ratio: haptic mean / audio mean\n(1 = haptic matches audio, 0 = no transfer)",
       caption = paste0("Dotted line = 1 (haptic equals audio), dashed line = 0 (no transfer). Bars are bootstrap 95% CIs over participants",
                        if (trunc_n > 0) sprintf("; %d interval(s) extend past the axis and are clipped.", trunc_n) else ".",
                        "\nRatios are unstable when the audio mean is close to 0 (e.g. Risset decelerating).")) +
  theme_fig
ggsave(paste0(fig_dir, "transfer_ratio.png"), p1, width = 13, height = 8, dpi = 300)

# ============================================================
# 2. SLOPES: audio -> haptic per participant, illusion stimuli only
# ============================================================
ill <- dat %>%
  filter(Filename %in% illusion_order, Modality %in% c("audio", "haptic")) %>%
  mutate(Filename = factor(Filename, levels = illusion_order),
         Modality = factor(Modality, levels = c("audio", "haptic")))

slope_counts <- ill %>%
  select(dataset, task, Filename, Participant, Modality, Score_D) %>%
  pivot_wider(names_from = Modality, values_from = Score_D) %>%
  group_by(task, Filename) %>%
  summarise(n = n(), lower = sum(haptic < audio), higher = sum(haptic > audio), .groups = "drop") %>%
  mutate(label = sprintf("%d of %d lower in haptic", lower, n))

slope_means <- ill %>% group_by(task, Filename, Modality) %>%
  summarise(m = mean(Score_D), .groups = "drop")

p2 <- ggplot(ill, aes(Modality, Score_D)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  geom_line(aes(group = Participant), color = INK_GREY, alpha = 0.45, linewidth = 0.4) +
  geom_point(color = INK_GREY, alpha = 0.55, size = 1.6) +
  geom_line(data = slope_means, aes(y = m, group = 1), color = INK_BLUE, linewidth = 1.4) +
  geom_point(data = slope_means, aes(y = m), color = INK_BLUE, size = 4.5, shape = 18) +
  geom_text(data = slope_counts, aes(x = 1.5, y = 1.18, label = label), size = 3.6, color = "gray25",
            inherit.aes = FALSE) +
  facet_grid(task ~ Filename, labeller = labeller(task = task_labels, Filename = stim_labels)) +
  scale_x_discrete(labels = c(audio = "Audio", haptic = "Haptic")) +
  coord_cartesian(ylim = c(-1.05, 1.25)) +
  labs(x = NULL, y = "Direction-corrected score\n(> 0 = intended direction)",
       caption = "Grey lines: one participant each. Blue: group mean. Illusion stimuli only.") +
  theme_fig
ggsave(paste0(fig_dir, "transfer_slopes.png"), p2, width = 13, height = 7, dpi = 300)

# ============================================================
# 3. DISTRIBUTIONS: illusion stimuli by modality
# ============================================================
ill3 <- dat %>%
  filter(Filename %in% illusion_order) %>%
  mutate(Filename = factor(Filename, levels = illusion_order))
means3 <- ill3 %>% group_by(task, Filename, Modality) %>%
  summarise(m = mean(Score_D), .groups = "drop")

p3 <- ggplot(ill3, aes(Modality, Score_D, fill = Modality)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray40") +
  geom_violin(scale = "width", trim = TRUE, alpha = 0.35, color = NA, width = 0.9) +
  geom_jitter(aes(color = Modality), width = 0.1, height = 0, size = 1.7, alpha = 0.7) +
  geom_point(data = means3, aes(y = m), shape = 23, size = 3.6, fill = "white", color = "black", stroke = 1) +
  facet_grid(task ~ Filename, labeller = labeller(task = task_labels, Filename = stim_labels)) +
  scale_x_discrete(labels = c(audio = "Audio", haptic = "Haptic", both = "Both")) +
  scale_fill_manual(values = mod_colors, labels = mod_labels, name = NULL) +
  scale_color_manual(values = mod_colors, labels = mod_labels, name = NULL) +
  coord_cartesian(ylim = c(-1.05, 1.05)) +
  labs(x = NULL, y = "Direction-corrected score\n(> 0 = intended direction)",
       caption = "Each dot is one participant; white diamond = group mean. Shape of the shaded area = distribution of ratings.") +
  theme_fig + theme(legend.position = "none")
ggsave(paste0(fig_dir, "transfer_distributions.png"), p3, width = 13, height = 7, dpi = 300)

# ============================================================
# 4. HEATMAPS: participant x stimulus, one column block per modality
# ============================================================
make_heatmap <- function(fam, file) {
  d <- dat %>% filter(family == fam)
  # participants ordered by their overall mean direction-corrected score (lowest at the top)
  ord <- d %>% group_by(Participant) %>% summarise(m = mean(Score_D), .groups = "drop") %>%
    arrange(desc(m)) %>% pull(Participant) %>% as.character()
  d <- d %>% mutate(
    pid = factor(sprintf("p%03d", as.integer(as.character(Participant))),
                 levels = sprintf("p%03d", as.integer(ord))),
    xlab = factor(ifelse(Filename %in% illusion_order,
                         paste0(stim_labels[as.character(Filename)], "*"),
                         stim_labels[as.character(Filename)]),
                  levels = ifelse(stim_order %in% illusion_order,
                                  paste0(stim_labels, "*"), stim_labels)))
  d <- d %>% filter(xlab %in% levels(xlab)) %>% droplevels()
  keep <- levels(d$xlab)[levels(d$xlab) %in% unique(as.character(d$xlab))]
  d$xlab <- factor(as.character(d$xlab), levels = keep)

  ggplot(d, aes(xlab, pid, fill = Score_D)) +
    geom_tile(color = "white", linewidth = 0.4) +
    facet_grid(task ~ Modality, labeller = labeller(task = task_labels, Modality = mod_labels)) +
    scale_fill_gradient2(low = INK_ORANGE, mid = INK_MID, high = INK_BLUE, midpoint = 0,
                         limits = c(-1, 1), name = "Direction-corrected score\n(blue = intended direction,\norange = opposite)") +
    labs(x = NULL, y = NULL,
         caption = "* illusion stimulus. Participants sorted by their overall mean score, lowest at the top.") +
    theme_minimal(base_size = 12) +
    theme(panel.grid = element_blank(), strip.text = element_text(face = "bold"),
          axis.text.x = element_text(angle = 45, hjust = 1, size = 9),
          axis.text.y = element_text(size = 9), legend.position = "right")
}
ggsave(paste0(fig_dir, "heatmap_risset.png"),  make_heatmap("risset",  "risset"),  width = 13, height = 9, dpi = 300)
ggsave(paste0(fig_dir, "heatmap_shepard.png"), make_heatmap("shepard", "shepard"), width = 13, height = 9, dpi = 300)

cat("\nSaved figures to", fig_dir, "\n")
