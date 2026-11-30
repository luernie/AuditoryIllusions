# ============================================================
# stimuli.R — shared stimulus definitions (sourced by Analysis.R, Direction.R)
# ============================================================

# Expected perceived direction of every stimulus:
#   +1 = should be rated as speeding up / rising (positive scores)
#   -1 = should be rated as slowing down / falling (negative scores)
#    0 = constant "anchor" stimulus, no change to perceive
# Multiplying a score by this value gives a direction-corrected score:
# positive always means "rated in the right direction".
STIMULUS_DIRECTION <- c(
  # Risset (tempo)
  "ramp_90to60BPM_12s_210Hz.wav"         = -1,
  "ramp_90to70BPM_12s_210Hz.wav"         = -1,
  "ramp_90to90BPM_12s_210Hz.wav"         =  0,
  "ramp_90to110BPM_12s_210Hz.wav"        =  1,
  "ramp_90to120BPM_12s_210Hz.wav"        =  1,
  "risset_decelerating_haptic.wav"       = -1,
  "risset_accelerating_haptic.wav"       =  1,
  # Shepard (pitch)
  "pitch_decrease_strong_220to110Hz.wav" = -1,
  "pitch_decrease_mild_220to156Hz.wav"   = -1,
  "pitch_constant_220to220Hz.wav"        =  0,
  "pitch_increase_mild_220to311Hz.wav"   =  1,
  "pitch_increase_strong_220to440Hz.wav" =  1,
  "shepard_falling_haptic.wav"           = -1,
  "shepard_rising_haptic.wav"            =  1
)

# Which stimuli are the illusion stimuli (the rest are real-change controls / anchors)
ILLUSION_STIMULI <- list(
  risset  = c("risset_accelerating_haptic.wav", "risset_decelerating_haptic.wav"),
  shepard = c("shepard_falling_haptic.wav", "shepard_rising_haptic.wav")
)

ANCHOR_STIMULI <- names(STIMULUS_DIRECTION)[STIMULUS_DIRECTION == 0]

# Add Direction and Score_D (direction-corrected score) columns.
# Anchors (direction 0) get Score_D = NA: they have no "right" direction.
add_direction <- function(df, score_col = "Score_N") {
  dir <- unname(STIMULUS_DIRECTION[as.character(df$Filename)])
  if (anyNA(dir)) stop("Unknown stimulus in data: ",
                       paste(unique(df$Filename[is.na(dir)]), collapse = ", "))
  df$Direction <- dir
  df$Score_D   <- ifelse(dir == 0, NA_real_, df[[score_col]] * dir)
  df
}

# Load the four clean files into one long data frame with Direction / Score_D.
# score_col: "Score_N" (symmetric scaling, default) or "Score" (raw).
# Anchors (direction 0) are dropped. Run from the project root.
load_direction_data <- function(root_path = "data/clean/", score_col = "Score_N") {
  files <- c(risset_ranking     = "risset_ranking.txt",
             risset_flashcards  = "risset_flashcards.txt",
             shepard_ranking    = "shepard_ranking.txt",
             shepard_flashcards = "shepard_flashcards.txt")
  dat <- purrr::imap_dfr(files, function(f, nm) {
    read.table(paste0(root_path, f), header = TRUE, sep = "\t") %>%
      dplyr::mutate(dataset = nm,
                    family  = sub("_.*", "", nm),
                    task    = sub(".*_", "", nm))
  }) %>%
    dplyr::mutate(Participant = factor(Participant),
                  Modality = factor(Modality, levels = c("audio", "haptic", "both"))) %>%
    add_direction(score_col) %>%
    dplyr::filter(Direction != 0)
  dat$stim_type <- ifelse(dat$Filename %in% unlist(ILLUSION_STIMULI),
                          "Illusion", "Real-change control")
  dat
}
