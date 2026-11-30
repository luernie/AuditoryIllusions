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
