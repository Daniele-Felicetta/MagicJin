class_name Cfg
extends RefCounted
# Costanti di gioco. Unità: pixel del mondo (1 tile = 64 px, il mago è alto 1,7 tile).

const TILE := 64
const LEVEL_W := 216
const LEVEL_H := 40
const WORLD_W := LEVEL_W * TILE
const WORLD_H := LEVEL_H * TILE

# Strega
const PLAYER_W := 36.0
const PLAYER_H := 108.0
const RUN_SPEED := 400.0
const GROUND_ACCEL := 2900.0
const AIR_ACCEL := 2000.0
const GROUND_FRIC := 3700.0
const TURN_ACCEL := 6400.0       # inversione di marcia a terra: scatto e frenata decisi
const AIR_TURN := 3800.0
const JUMP_V := 1030.0
const DJUMP_V := 880.0
const GRAV_UP := 2300.0
const GRAV_DOWN := 2950.0
const MAX_FALL := 1550.0
const FAST_FALL := 1950.0        # tenendo premuto giu' in aria
const JUMP_CUT_MUL := 2.6        # gravita' in salita se si lascia SPAZIO: salto corto
const APEX_VY := 230.0           # sotto questa velocita' verticale, col salto premuto, il culmine e' piu' lento
const APEX_MUL := 0.62
const WALL_SLIDE := 170.0
const WALL_COYOTE := 0.11
const WALL_JUMP_VX := 540.0
const WALL_JUMP_VY := 960.0
const COYOTE := 0.11
const JUMP_BUFFER := 0.14
const MAX_HP := 6
const MAX_MANA := 100.0
const MANA_REGEN := 14.0
const HURT_INVULN := 1.15

# Incantesimi
const FIRE_CD := 0.34
const FIRE_MANA := 10.0
const ARCANE_CD := 0.3
const ARCANE_MANA := 8.0
const ARCANE_CHARGE_TIME := 0.95
const ARCANE_DRAIN := 24.0
const SOUL_CD := 0.9
const SOUL_MANA := 30.0
const RAISE_CD := 1.0              # Risveglio: scheletri servi dai resti dei nemici caduti
const RAISE_MANA := 28.0

# Passo d'ombra (scatto)
const DASH_SPEED := 980.0
const DASH_TIME := 0.17
const DASH_CD := 0.7

# Mondo
const VOID_Y := WORLD_H + 260.0

# Livelli di z (ordine di disegno nel canvas principale)
const Z_BACKWALL := -20
const Z_BACKPROP := -10
const Z_TERRAIN := -6
const Z_PROP := -4
const Z_ENEMY := 0
const Z_PLAYER := 2
const Z_PROJ := 4
const Z_FRONTPROP := 8
const Z_FOG := 20
