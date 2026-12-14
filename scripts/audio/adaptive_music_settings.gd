class_name AdaptiveMusicSettings
extends Resource

@export_group("Mix")
@export_range(0.05, 1.0, 0.01) var vocal_volume := 1.0
@export_range(0.05, 1.0, 0.01) var reduced_vocal_volume := 0.46
@export_range(0.05, 1.0, 0.01) var instrumental_volume := 1.0
@export_range(0.05, 1.0, 0.01) var reduced_instrumental_volume := 0.38
@export_range(0.0, 1.0, 0.01) var vocal_distortion := 0.96
@export_range(0.0, 1.0, 0.01) var instrumental_distortion := 0.98

@export_group("Deterioration")
@export_range(1, 32) var misses_before_deterioration := 4
@export_range(1, 32) var misses_per_stage := 4
@export_range(0.0, 120.0, 0.5, "suffix:s") var opening_forgiveness_seconds := 40.0
@export_range(0.1, 1.0, 0.05) var opening_miss_weight := 0.5
@export_range(0.05, 30.0, 0.05, "suffix:s") var opening_miss_ramp_seconds := 8.0
@export_range(0.05, 5.0, 0.01, "suffix:s") var decline_volume_seconds := 0.58
@export_range(0.05, 5.0, 0.01, "suffix:s") var decline_distortion_seconds := 0.48
@export_range(0.0, 5.0, 0.01, "suffix:s") var decline_cooldown_seconds := 0.18

@export_group("Recovery")
@export_range(1.0, 32.0, 0.1) var hits_per_stage := 3.0
@export_range(0.05, 0.95, 0.05) var good_hit_weight := 0.5
@export_range(0.05, 5.0, 0.01, "suffix:s") var recovery_volume_seconds := 0.95
@export_range(0.05, 5.0, 0.01, "suffix:s") var recovery_distortion_seconds := 0.42
@export_range(0.0, 5.0, 0.01, "suffix:s") var recovery_cooldown_seconds := 0.2
