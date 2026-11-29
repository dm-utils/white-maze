class_name MazeSkins
extends RefCounted
## The shipped skin packs as data (design 21.4) and their resolved, cached skins. Index = MazeWorlds.World.

const TEMPLE := {
	"format": 1,
	"id": "temple",
	"names": {"nl": "Tempel", "en": "Temple"},
	"palette": {
		"void": "#140F18", "back_top": "#2A2030", "back_bottom": "#17121C", "back_line": "#33283B",
		"back_decor": "#3A2D45", "block": "#C29A62", "block_hi": "#D8AE70", "block_lo": "#93703F",
		"joint": "#9A7442", "mortar": "#4A3622", "speck": "#A7804C", "motif": "#9A7442",
		"noring": "#3F4260", "noring_hi": "#5B6190", "noring_lo": "#2A2C42", "noring_edge": "#2A2C42",
		"sheen": "#8A90B8", "detail": "#D9B77B", "light": "#FFB45A",
	},
	"lip": "sand",
	"spikes": "spear",
	"back": "masonry",
	"stones": {"pair": 70, "big": 0, "bond": "running", "chamfer": 5.0, "bevel": 3.0, "shade": 0.10, "mortar": 2.5},
	"rim": {"wall": 2, "ceiling": 2, "chip": 4},
	"motifs": [{"kind": "glyph", "chance": 18}],
	"tufts": false,
}

const JUNGLE := {
	"format": 1,
	"id": "jungle",
	"names": {"nl": "Jungle", "en": "Jungle"},
	"palette": {
		"void": "#0C1410", "back_top": "#1A2A22", "back_bottom": "#0F1A15", "back_line": "#20332A",
		"back_decor": "#22402A", "block": "#6E7D62", "block_hi": "#8A9B79", "block_lo": "#4B5843",
		"joint": "#556349", "mortar": "#2C3526", "speck": "#617055", "motif": "#55703F",
		"noring": "#34504C", "noring_hi": "#4F7770", "noring_lo": "#243833", "noring_edge": "#243833",
		"sheen": "#7FB8B0", "detail": "#86C25E", "light": "#FFB45A",
	},
	"lip": "moss",
	"spikes": "thorn",
	"back": "courses",
	"stones": {"pair": 40, "big": 0, "bond": "stack", "chamfer": 6.0, "bevel": 3.0, "shade": 0.12, "mortar": 2.5},
	"rim": {"wall": 3, "ceiling": 3, "chip": 5},
	"motifs": [{"kind": "moss", "chance": 40}],
	"tufts": true,
}

const CAVE := {
	"format": 1,
	"id": "cave",
	"names": {"nl": "Grot", "en": "Cave"},
	"palette": {
		"void": "#0A0F17", "back_top": "#172234", "back_bottom": "#0D1420", "back_line": "#1C2A3D",
		"back_decor": "#22344A", "block": "#5A6A82", "block_hi": "#7484A0", "block_lo": "#414E64",
		"joint": "#44526A", "mortar": "#27303F", "speck": "#4E5D74", "motif": "#44526A",
		"noring": "#2E5B7A", "noring_hi": "#4A82A6", "noring_lo": "#1F3F56", "noring_edge": "#1F3F56",
		"sheen": "#BFE3F7", "detail": "#3A6EA5", "light": "#7FC8E8",
	},
	"lip": "frost",
	"spikes": "crystal",
	"back": "strata",
	"stones": {"pair": 25, "big": 45, "bond": "stack", "chamfer": 4.0, "bevel": 2.5, "shade": 0.08, "mortar": 2.0},
	"rim": {"wall": 3, "ceiling": 3, "chip": 6},
	"motifs": [{"kind": "crack", "chance": 35}, {"kind": "crystal", "chance": 15}],
	"tufts": false,
}

# Rooftop packs (design 23.11.6): format 2, a fixed time of day with a dark sky per city
const AMSTERDAM := {
	"format": 2,
	"id": "amsterdam",
	"names": {"nl": "Amsterdam", "en": "Amsterdam"},
	"palette": {
		"void": "#10151B", "back_top": "#1F2833", "back_bottom": "#11161D", "back_line": "#252F3B",
		"back_decor": "#283240", "block": "#7D5C47", "block_hi": "#947158", "block_lo": "#5D4435",
		"joint": "#5D4435", "mortar": "#2A1C17", "speck": "#8A6A55", "motif": "#5D4435",
		"noring": "#3E5470", "noring_hi": "#5A7598", "noring_lo": "#2A3A50", "noring_edge": "#2A3A50",
		"sheen": "#9DB3CF", "detail": "#7F93A8", "light": "#FFC873",
		"roof": "#4A5060", "roof_hi": "#6A7182", "roof_lo": "#30343E",
		"cap": "#7D5C47", "cap_hi": "#947158", "cap_lo": "#5D4435",
		"pattern_a": "#5A7598", "pattern_b": "#2A3A50", "back_far": "#222B37",
	},
	"lip": "stone",
	"spikes": "needle",
	"back": "sky",
	"stones": {"pair": 55, "big": 0, "bond": "running", "chamfer": 3.0, "bevel": 2.5, "shade": 0.08, "mortar": 2.5},
	"rim": {"wall": 2, "ceiling": 2, "chip": 3},
	"motifs": [{"kind": "glyph", "chance": 4}],
	"tufts": false,
	"roof": "glazed",
	"door": "fanlight",
	"xpattern": "window",
	"cap": false,
	"skyline": "gables",
}

const ANDALUSIA := {
	"format": 2,
	"id": "andalusia",
	"names": {"nl": "Andalusie", "en": "Andalusia"},
	"palette": {
		"void": "#120D18", "back_top": "#342544", "back_bottom": "#1B1325", "back_line": "#382A47",
		"back_decor": "#3E2E4C", "block": "#A797AC", "block_hi": "#BAACBF", "block_lo": "#84778E",
		"joint": "#8E8098", "mortar": "#463C50", "speck": "#9A8BA0", "motif": "#8E8098",
		"noring": "#2F4F8E", "noring_hi": "#4A6DB0", "noring_lo": "#203868", "noring_edge": "#203868",
		"sheen": "#A9C1EA", "detail": "#E8B07A", "light": "#FFB45A",
		"roof": "#B9824E", "roof_hi": "#CE9A63", "roof_lo": "#8A5D36",
		"cap": "#B9824E", "cap_hi": "#CE9A63", "cap_lo": "#8A5D36",
		"pattern_a": "#6385C4", "pattern_b": "#B8923E", "back_far": "#382A47",
	},
	"lip": "lime",
	"spikes": "shard",
	"back": "sky",
	"stones": {"pair": 40, "big": 0, "bond": "stack", "chamfer": 6.0, "bevel": 2.0, "shade": 0.05, "mortar": 2.0},
	"rim": {"wall": 1, "ceiling": 1, "chip": 3},
	"motifs": [{"kind": "crack", "chance": 10}],
	"tufts": false,
	"roof": "pantile",
	"door": "arch",
	"xpattern": "azulejo",
	"cap": true,
	"skyline": "village",
}

const FES := {
	"format": 2,
	"id": "fes",
	"names": {"nl": "Fes", "en": "Fes"},
	"palette": {
		"void": "#0B0A14", "back_top": "#26213C", "back_bottom": "#120F1E", "back_line": "#2D2848",
		"back_decor": "#342E50", "block": "#AE8870", "block_hi": "#C29E85", "block_lo": "#876752",
		"joint": "#8F705C", "mortar": "#45342A", "speck": "#9E7B65", "motif": "#6E5444",
		"noring": "#1F6A5D", "noring_hi": "#2F8A79", "noring_lo": "#134840", "noring_edge": "#134840",
		"sheen": "#8FD3C4", "detail": "#6A5F8A", "light": "#FFB45A",
		"roof": "#8A6A56", "roof_hi": "#A07E68", "roof_lo": "#6C5242",
		"cap": "#AE8870", "cap_hi": "#C29E85", "cap_lo": "#876752",
		"pattern_a": "#45A893", "pattern_b": "#0E3A33", "back_far": "#2D2848",
	},
	"lip": "plaster",
	"spikes": "thorn",
	"back": "sky",
	"stones": {"pair": 30, "big": 40, "bond": "stack", "chamfer": 6.0, "bevel": 3.0, "shade": 0.10, "mortar": 2.0},
	"rim": {"wall": 3, "ceiling": 3, "chip": 5},
	"motifs": [{"kind": "putlog", "chance": 35}],
	"tufts": false,
	"roof": "plaster",
	"door": "horseshoe",
	"xpattern": "zellige",
	"cap": false,
	"skyline": "medina",
}

const LONDON := {
	"format": 2,
	"id": "london",
	"names": {"nl": "Londen", "en": "London"},
	"palette": {
		"void": "#0E1118", "back_top": "#1A1F2D", "back_bottom": "#262C3A", "back_line": "#252B3B",
		"back_decor": "#2B3243", "block": "#8A7D60", "block_hi": "#A19473", "block_lo": "#695F49",
		"joint": "#6C624B", "mortar": "#2C2820", "speck": "#7A6F56", "motif": "#4A4436",
		"noring": "#46506A", "noring_hi": "#636F8D", "noring_lo": "#2E3548", "noring_edge": "#2E3548",
		"sheen": "#A3B5D3", "detail": "#6A7488", "light": "#FFD08A",
		"roof": "#46506A", "roof_hi": "#636F8D", "roof_lo": "#2E3548",
		"cap": "#8A7D60", "cap_hi": "#A19473", "cap_lo": "#695F49",
		"pattern_a": "#636F8D", "pattern_b": "#2E3548", "back_far": "#252B3B",
	},
	"lip": "cornice",
	"spikes": "spear",
	"back": "sky",
	"stones": {"pair": 55, "big": 0, "bond": "running", "chamfer": 3.0, "bevel": 2.5, "shade": 0.10, "mortar": 2.5},
	"rim": {"wall": 2, "ceiling": 2, "chip": 4},
	"motifs": [{"kind": "soot", "chance": 30}],
	"tufts": false,
	"roof": "slate",
	"door": "hatch",
	"xpattern": "lead",
	"cap": false,
	"skyline": "towers",
}

const PACKS := [TEMPLE, JUNGLE, CAVE, AMSTERDAM, ANDALUSIA, FES, LONDON]

static var _cache := {}


## pack of a world; unknown world: temple
static func pack(world: int) -> Dictionary:
	return PACKS[world] if world >= 0 and world < PACKS.size() else TEMPLE


## resolved skin of a world, built once
static func skin(world: int) -> Dictionary:
	var key := world if world >= 0 and world < PACKS.size() else MazeWorlds.World.TEMPLE
	if not _cache.has(key):
		_cache[key] = MazeSkin.from_pack(pack(key))
	return _cache[key]
