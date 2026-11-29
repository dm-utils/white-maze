extends RefCounted
## Extra levels for the solver equivalence test (design 23.10.4): the slope fixtures of the tests, a room with huts, a
## tall pillar between two steep roofs and gentle tiers, and a room with a raised floor, flush roofs and toes, so a
## random walk meets every slope branch of the simulation.

const FX := preload("res://tests/slope_fixtures.gd")

const ROOMS := {
	"fx-s": FX.S_ROWS,
	"fx-g": FX.G_ROWS,
	"fx-e": FX.E_ROWS,
	"fx-t": FX.T_ROWS,
	"fx-roofs": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"...................#............",
		"....../\\...........#....rRLl....",
		".S.../##\\...rRLl../#\\./.####.^F.",
		"################################",
	],
	"fx-rings": [
		"................................",
		"................................",
		"................................",
		"................................",
		".....#...#......................",
		".....#...#......................",
		".....#...#......................",
		".....#...#......................",
		"..#..#...#......................",
		"..^..#...#......................",
		".....#...#......................",
		".....#...#......................",
		"..S..#...#...#...#.#........F...",
		"################################",
	],
	"fx-tiers": [
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"................................",
		"..S.............................",
		"##########\\.Ll../#####\\..rRLl.F.",
		"################################",
		"################################",
	],
}

## preset rings of the fixtures: a pit with pins over a floor ring (a ring in cooldown when the player dies), wall rings
## met while rising out of a floor ring (the lift is a min), and two ring zones overlapping at a block's foot (the
## first ring of the list wins)
const RINGS := {
	"fx-rings": [
		{"x": 2, "y": 13, "face": "up"},
		{"x": 6, "y": 13, "face": "up"},
		{"x": 8, "y": 13, "face": "up"},
		{"x": 5, "y": 6, "face": "right"},
		{"x": 5, "y": 9, "face": "right"},
		{"x": 5, "y": 11, "face": "right"},
		{"x": 9, "y": 5, "face": "left"},
		{"x": 9, "y": 8, "face": "left"},
		{"x": 9, "y": 10, "face": "left"},
		{"x": 12, "y": 13, "face": "up"},
		{"x": 13, "y": 12, "face": "left"},
		{"x": 17, "y": 12, "face": "left"},
		{"x": 16, "y": 13, "face": "up"},
		{"x": 19, "y": 12, "face": "right"},
		{"x": 20, "y": 13, "face": "up"},
	],
}


static func levels() -> Array[MazeLevel]:
	var out: Array[MazeLevel] = []
	for id in ROOMS:
		var rows: Array = ROOMS[id]
		out.append(MazeLevel.from_dict({
			"format": 2, "id": id, "name": {"nl": id, "en": id}, "difficulty": "easy", "beads": 3, "par": 0,
			"sky": true, "rows": rows, "rings": RINGS.get(id, []),
		}))
	return out

