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
