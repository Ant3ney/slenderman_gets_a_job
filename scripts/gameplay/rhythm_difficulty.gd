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
