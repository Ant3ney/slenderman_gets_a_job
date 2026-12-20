class_name RhythmDifficulty
extends RefCounted

enum Level { SUPER_EASY, EASY, NORMAL, HARD, SUPER_HARD }

const LEVELS: Array[Level] = [
	Level.SUPER_EASY, Level.EASY, Level.NORMAL, Level.HARD, Level.SUPER_HARD,
]

const TITLES: Dictionary[Level, String] = {
	Level.SUPER_EASY: "Super Easy",
	Level.EASY: "Easy",
	Level.NORMAL: "Normal",
	Level.HARD: "Hard",
	Level.SUPER_HARD: "Super Hard",
}

const CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/slenderman_super_easy.chart.json",
	Level.EASY: "res://resources/charts/slenderman_easy.chart.json",
	Level.NORMAL: "res://resources/charts/slenderman_standard_draft.chart.json",
	Level.HARD: "res://resources/charts/slenderman_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/slenderman_super_hard.chart.json",
}

const MORNING_RUSH_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/morning_rush_super_easy.chart.json",
	Level.EASY: "res://resources/charts/morning_rush_easy.chart.json",
	Level.NORMAL: "res://resources/charts/morning_rush_normal.chart.json",
	Level.HARD: "res://resources/charts/morning_rush_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/morning_rush_super_hard.chart.json",
}

const SLENDER_MUST_FALL_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/slender_must_fall_super_easy.chart.json",
	Level.EASY: "res://resources/charts/slender_must_fall_easy.chart.json",
	Level.NORMAL: "res://resources/charts/slender_must_fall_normal.chart.json",
	Level.HARD: "res://resources/charts/slender_must_fall_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/slender_must_fall_super_hard.chart.json",
}

const TAKE_IT_EASY_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/take_it_easy_super_easy.chart.json",
	Level.EASY: "res://resources/charts/take_it_easy_easy.chart.json",
	Level.NORMAL: "res://resources/charts/take_it_easy_normal.chart.json",
	Level.HARD: "res://resources/charts/take_it_easy_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/take_it_easy_super_hard.chart.json",
}

const WEIGHT_OF_A_NAME_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/weight_of_a_name_super_easy.chart.json",
	Level.EASY: "res://resources/charts/weight_of_a_name_easy.chart.json",
	Level.NORMAL: "res://resources/charts/weight_of_a_name_normal.chart.json",
	Level.HARD: "res://resources/charts/weight_of_a_name_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/weight_of_a_name_super_hard.chart.json",
}

const CONFRONTATION_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/confrontation_super_easy.chart.json",
	Level.EASY: "res://resources/charts/confrontation_easy.chart.json",
	Level.NORMAL: "res://resources/charts/confrontation_normal.chart.json",
	Level.HARD: "res://resources/charts/confrontation_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/confrontation_super_hard.chart.json",
}

const NIGHT_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/night_super_easy.chart.json",
	Level.EASY: "res://resources/charts/night_easy.chart.json",
	Level.NORMAL: "res://resources/charts/night_normal.chart.json",
	Level.HARD: "res://resources/charts/night_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/night_super_hard.chart.json",
}

const CREED_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/creed_super_easy.chart.json",
	Level.EASY: "res://resources/charts/creed_easy.chart.json",
	Level.NORMAL: "res://resources/charts/creed_normal.chart.json",
	Level.HARD: "res://resources/charts/creed_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/creed_super_hard.chart.json",
}

const MARCH_CHARTS: Dictionary[Level, String] = {
	Level.SUPER_EASY: "res://resources/charts/march_super_easy.chart.json",
	Level.EASY: "res://resources/charts/march_easy.chart.json",
	Level.NORMAL: "res://resources/charts/march_normal.chart.json",
	Level.HARD: "res://resources/charts/march_hard.chart.json",
	Level.SUPER_HARD: "res://resources/charts/march_super_hard.chart.json",
}

const COURTROOM_CHARTS: Dictionary[Level, String] = {
	Level.EASY: "res://resources/charts/courtroom_easy.chart.json",
	Level.NORMAL: "res://resources/charts/courtroom_normal.chart.json",
	Level.HARD: "res://resources/charts/courtroom_hard.chart.json",
}

const TRUTH_CHARTS: Dictionary[Level, String] = {
	Level.EASY: "res://resources/charts/truth_easy.chart.json",
	Level.NORMAL: "res://resources/charts/truth_normal.chart.json",
	Level.HARD: "res://resources/charts/truth_hard.chart.json",
}

const RUTH_CHARTS: Dictionary[Level, String] = {
	Level.EASY: "res://resources/charts/ruth_easy.chart.json",
	Level.NORMAL: "res://resources/charts/ruth_normal.chart.json",
	Level.HARD: "res://resources/charts/ruth_hard.chart.json",
}
