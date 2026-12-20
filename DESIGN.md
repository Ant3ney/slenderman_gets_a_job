---
version: alpha
name: Slenderman Gets a Job
description: The loading screen for the browser edition of the rhythm game.
colors:
  primary: "#F3E7CE"
  surface: "#0B141B"
  accent: "#D6AE72"
  quiet: "#C5B9A1"
  track: "#5D676C"
typography:
  title:
    fontFamily: Cinzel Decorative
    fontSize: 60px
    fontWeight: 700
    lineHeight: 1.05
  status:
    fontFamily: system-ui
    fontSize: 14px
    fontWeight: 500
spacing:
  close: 12px
  related: 24px
  section: 48px
rounded:
  square: 0px
components:
  loading-screen:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.primary}"
    typography: "{typography.title}"
    padding: "{spacing.related}"
  download-status:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.quiet}"
    typography: "{typography.status}"
  download-meter:
    backgroundColor: "{colors.track}"
    rounded: "{rounded.square}"
    height: 4px
  retry-button:
    backgroundColor: "{colors.accent}"
    textColor: "{colors.surface}"
    typography: "{typography.status}"
    rounded: "{rounded.square}"
    padding: "{spacing.close}"
---

# Web loading screen

## Overview

The game opens on Slenderman in his bakery uniform. Use his faceted white head, dark suit and tan apron from the bakery cast. Carry the game menu’s ivory, ink and brass into the browser. [Art Style Guide v2](docs/art-style/Slenderman_Gets_a_Job_Art_Style_Guide_v2.md) · [Game typography](scripts/ui/bakery_ui.gd)

## Colors

Ivory sets the title. Brass marks the downloaded portion of the meter and the retry action. Warm light separates the dark suit from the ink background.

## Typography

Set the title in the game’s Cinzel Decorative. Set download status, errors and recovery in the browser’s system sans serif. Align the percentage with tabular figures.

## Layout

Place the title and progress to the left of the figure at wide sizes. Stack the title, figure and progress in a narrow desktop window. Keep all three visible in a landscape game embed. Frame the baker with a single arch reminiscent of the oven in the gameplay reference. On a phone in portrait, center the rotate instruction on the ink background. In landscape, fit the 16:9 game to the visible area and align it with the top safe edge.

## Motion & Micro-interaction

Turn Slenderman about his vertical axis at a steady pace. With reduced motion, hold the front three-quarter pose. Show download progress as measured by the engine and clear the screen as the game starts.

## Voice & Content Strategy

Use the game title and short status text. Show a retry action if startup fails. Ask the player to turn the phone sideways and show the landscape button when fullscreen orientation locking is available.

## Components

The loading screen holds the character render and a labeled progress meter. The meter starts without a percentage until the download size is known. The retry button appears in the status area on failure.
