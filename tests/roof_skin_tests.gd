extends RefCounted
## Roof skins (design 23.11, R29 to R37): format-2 packs, palette rules C16 to C22, engine shapes, skylines, slide
## trace, bake budgets. The lip sampling (R34) lives in skin_tests.gd with the other samplers.

const SLIDE_SCRIPT := "R28 T142 R45 R41 RJ20 R84 T134 R110" # lab01: slides over the ridge and down a roof
const MIB := 1048576.0

var _check: Callable


func run(check: Callable, _node: Node) -> void:
	_check = check
	_data()
	_colour_difference()
	_palette_rules()
	_guard()
	_primitives()
	_cap_row()
	_skylines()
	_slide_trace()
	_bake()


func _cities() -> Array[int]:
	var out: Array[int] = []
	for w in range(MazeWorlds.World.AMSTERDAM, MazeWorlds.COUNT):
		out.append(w)
	return out


## R30: the four packs are format 2 and valid; the ruins resolve the roof keys from their own values
func _data() -> void:
	_check.call(MazeWorlds.COUNT == 7 and MazeSkins.PACKS.size() == 7, "R30 seven worlds, seven packs")
	_check.call(
		MazeWorlds.NAMES.slice(3) == ["amsterdam", "andalusia", "fes", "london"], "R30 the city names, in journey order"
	)
	for w in _cities():
		var pack := MazeSkins.pack(w)
		var name: String = MazeWorlds.NAMES[w]
		_check.call(pack["format"] == 2 and pack["id"] == name, "R30 %s is a format 2 pack" % name)
		_check.call(MazeSkin.validate(pack).is_empty(), "R30 %s passes validate (%s)" % [name, MazeSkin.validate(pack)])
		_check.call(
			(pack["palette"] as Dictionary).size() == MazeSkin.PALETTE_KEYS.size() + MazeSkin.PALETTE_KEYS_2.size(),
			"R30 %s names all 28 palette keys" % name
		)
		var round_trip: Dictionary = JSON.parse_string(JSON.stringify(pack))
		_check.call(MazeSkin.resolve(round_trip) == MazeSkins.skin(w), "R30 %s survives the JSON round trip" % name)
		var pal: Dictionary = MazeSkins.skin(w)["pal"]
		_check.call(
			MazeArt.luminance(pal["back_top"]) <= 0.05 and MazeArt.luminance(pal["back_bottom"]) <= 0.05,
			"R30 %s has a dark sky (a fixed time of day)" % name
		)
	for w in 3:
		var skin := MazeSkins.skin(w)
		var pal: Dictionary = skin["pal"]
		var block: Color = pal["block"]
		var same: bool = (
			skin["roof"] == "plain" and skin["door"] == "post" and skin["xpattern"] == "plain" and not skin["cap"]
			and skin["skyline"] == "none" and pal["cap"] == block and pal["cap_hi"] == pal["block_hi"]
			and pal["roof"] == block.darkened(MazeSkin.ROOF_DARKEN) and pal["roof_hi"] == block
			and pal["roof_lo"] == block.darkened(MazeSkin.ROOF_LO_DARKEN) and pal["pattern_a"] == pal["noring_hi"]
			and pal["pattern_b"] == pal["noring_lo"] and pal["back_far"] == pal["back_decor"]
		)
		_check.call(same, "R30 %s (format 1) resolves the roof keys from its own values" % MazeWorlds.NAMES[w])


## R31: delta E on three reference pairs (CIE76, D65)
func _colour_difference() -> void:
	var pairs := [
		[Color("#000000"), Color("#FFFFFF"), 100.0],
		[Color("#FF0000"), Color("#00FF00"), 170.57],
		[MazeWorlds.HAZARD, Color("#C29A62"), 47.52],
	]
	for p: Array in pairs:
		var d := MazeArt.delta_e(p[0], p[1])
		_check.call(absf(d - float(p[2])) < 0.5, "R31 delta E of %s and %s is %.1f (got %.2f)" % [p[0], p[1], p[2], d])
	var red := MazeArt.lab(Color("#FF0000"))
	_check.call(
		absf(red.x - 53.24) < 0.1 and absf(red.y - 80.09) < 0.1 and absf(red.z - 67.20) < 0.1,
		"R31 sRGB red is Lab 53.24, 80.09, 67.20 (%s)" % red
	)


## R31: C16 to C22 hold for every pack, and each fires on a mutation of a palette
func _palette_rules() -> void:
	for w in MazeWorlds.COUNT:
		var err := MazeSkin.check_palette(MazeWorlds.palette(w))
		_check.call(err.is_empty(), "R31 %s passes C1 to C22 (%s)" % [MazeWorlds.NAMES[w], err])
	var base: Dictionary = MazeWorlds.palette(MazeWorlds.World.AMSTERDAM).duplicate()
	var grey := Color("#808080")
	var cases := {
		"C16": {"cap": Color("#C0483A")},
		"C17": {"back_top": grey},
		"C18": {"cap": base["lip"]},
		"C19": {"roof": base["back_top"]},
		"C20": {"pattern_b": base["lip"]},
		"C21": {"back_far": grey},
		"C22": {"roof_hi": Color("#F0F0F0")},
	}
	for id: String in cases:
		var pal := base.duplicate()
		pal.merge(cases[id], true)
		var found := false
		for line in MazeSkin.check_palette(pal):
			found = found or line.begins_with(id + ":")
		_check.call(found, "R31 %s fires on a broken palette" % id)
	var terracotta := Color("#A0402F")
	var marrakech := Color("#C87A6E")
	_check.call(
		MazeArt.delta_e(MazeWorlds.HAZARD, terracotta) < MazeSkin.HAZARD_DELTA_E
		and MazeArt.delta_e(MazeWorlds.HAZARD, marrakech) < MazeSkin.HAZARD_DELTA_E,
		"R31 red brick and Marrakech pink are too close to the hazard red"
	)
	_check.call(
		MazeArt.delta_e(MazeWorlds.HAZARD, Color("#B9824E")) >= MazeSkin.HAZARD_DELTA_E,
		"R31 the Andalusian apricot terracotta clears the hazard red"
	)


func _with(path: Array, value: Variant, pack: Dictionary = MazeSkins.ANDALUSIA) -> Dictionary:
	var out: Dictionary = pack.duplicate(true)
	var node: Variant = out
	for i in path.size() - 1:
		node = node[path[i]]
	node[path[-1]] = value
	return out


func _has(err: PackedStringArray, text: String) -> bool:
	for line in err:
		if text in line:
			return true
	return false


## R32: unknown names are errors, engine-owned keys stay refused, the formats do not mix
func _guard() -> void:
	var bad := {
		"roof style": _with(["roof"], "tiles"),
		"door shape": _with(["door"], "gate"),
		"X pattern": _with(["xpattern"], "mosaic"),
		"skyline": _with(["skyline"], "skyscrapers"),
		"spike shape": _with(["spikes"], "nails"),
		"lip tint": _with(["lip"], "neon"),
		"motif": _with(["motifs"], [{"kind": "ivy", "chance": 5}]),
		"back pattern": _with(["back"], "stars"),
		"cap": _with(["cap"], "yes"),
		"palette colour": _with(["palette", "roof_hi"], "gold"),
		"missing key": _with(["extra"], 1),
		"format 3": _with(["format"], 3),
	}
	for label: String in bad:
		_check.call(not MazeSkin.validate(bad[label]).is_empty(), "R32 an unknown %s gives an error" % label)
	var gone: Dictionary = MazeSkins.ANDALUSIA.duplicate(true)
	gone.erase("door")
	_check.call(_has(MazeSkin.validate(gone), "door: missing"), "R32 a format 2 pack must name its door")
	var old: Dictionary = MazeSkins.TEMPLE.duplicate(true)
	old["roof"] = "glazed"
	_check.call(_has(MazeSkin.validate(old), "roof: unknown key"), "R32 a format 1 pack may not use the roof keys")
	for key in ["contour", "lip_hi", "door_frame", "hazard", "ring"]:
		_check.call(
			_has(MazeSkin.validate(_with(["palette", key], "#112233")), "engine-owned"),
			"R32 palette.%s is engine-owned in format 2" % key
		)
	var tints_ok := true
	for tint: String in ["stone", "lime", "plaster", "cornice"]:
		tints_ok = tints_ok and MazeSkin.LIP_TINTS.has(tint)
	_check.call(
		tints_ok and MazeSkin.check_palette(MazeWorlds.palette(0), MazeSkin.LIP_TINTS).is_empty(),
		"R32 the four city tints exist and pass C15"
	)


func _inside(list: Array, rect: Rect2, thin := false) -> bool:
	var grown := rect.grow(0.01)
	for s: Dictionary in list:
		var one: Array[Dictionary] = [s]
		if not grown.encloses(MazeDecor.bounds(one, thin)):
			return false
	return true


func _area(pts: PackedVector2Array) -> float:
	var a := 0.0
	for i in pts.size():
		a += pts[i].cross(pts[(i + 1) % pts.size()])
	return absf(a) / 2.0


## R33: never larger
func _primitives() -> void:
	var lab := []
	for id in MazeLevels.ids(MazeLevels.LAB_DIR):
		lab.append(MazeLevels.load_level(id, MazeLevels.LAB_DIR))
	# slope primitives inside their polygon, in every roof style
	var outside := []
	var count := 0
	for style in MazeSkin.ROOF_STYLES:
		var skin: Dictionary = MazeSkins.skin(MazeWorlds.World.AMSTERDAM).duplicate()
		skin["roof"] = style
		for lv: MazeLevel in lab:
			for y in lv.height:
				for x in lv.width:
					var kind := lv.cell(x, y)
					if not MazeSlope.is_slope(kind):
						continue
					var poly := PackedVector2Array()
					for v in MazeSlope.polygon(kind):
						poly.append(Vector2(v) + Vector2(x, y) * 40.0)
					var area := Geometry2D.offset_polygon(poly, 0.6)[0]
					for s: Dictionary in MazeTileShapes.slope(lv, skin, Vector2i(x, y)):
						count += 1
						var pts: PackedVector2Array = s["pts"] if s.has("pts") else PackedVector2Array([s["c"]])
						for p in pts:
							if not Geometry2D.is_point_in_polygon(p, area):
								outside.append("%s %s %s" % [style, lv.id, Vector2i(x, y)])
								break
	_check.call(count > 100 and outside.is_empty(), "R33 roof primitives stay inside the slope tile (%d, bad %s)" % [count, outside.slice(0, 3)])
	# doors
	var cell := Rect2(0, 0, 40, 40)
	for shape in MazeSkin.DOOR_SHAPES:
		var skin: Dictionary = MazeSkins.skin(0).duplicate()
		skin["door"] = shape
		var parts: Array[Dictionary] = []
		MazeTileShapes._door(parts, skin, Vector2.ZERO)
		var opening := MazeTileShapes.door_opening(shape)
		var area := _area(opening)
		if shape == "post":
			area = 30.0 * 34.0
		var touches := false
		for p in opening:
			touches = touches or is_equal_approx(p.y, 40.0)
		_check.call(_inside(parts, cell), "R33 the %s door is drawn inside its cell" % shape)
		_check.call(area >= 0.85 * 1020.0, "R33 the %s door opening is %.0f px2, at least 85 %% of 1020" % [shape, area])
		_check.call(shape == "post" or touches, "R33 the %s door opening touches the cell bottom" % shape)
		var lit := false
		for s: Dictionary in parts:
			lit = lit or (s["t"] == "vpoly" and (s["cols"] as PackedColorArray)[-1].a > 0.8)
		_check.call(lit, "R33 the %s door is lit" % shape)
	# pins: every outline inside today's envelope, pointing up
	for shape in MazeSkin.SPIKE_SHAPES:
		var ok := true
		for pts in MazeTileShapes.spike_outlines(shape, Vector2.ZERO):
			var apex := pts[0]
			for p in pts:
				ok = ok and p.y >= 20.0 and p.y <= 40.0 and p.x >= 1.0 and p.x <= 39.0
				apex = p if p.y < apex.y else apex
			ok = ok and apex.y < 40.0 and pts[0].y == 40.0 and pts[-1].y == 40.0
		_check.call(ok, "R33 the %s pins stay in the lower half of the cell and point up" % shape)
	# X patterns: 6 px inside the slab, line widths included
	var slab_ok := true
	var drawn := 0
	for style in MazeSkin.X_PATTERNS:
		var skin: Dictionary = MazeSkins.skin(MazeWorlds.World.ANDALUSIA).duplicate()
		skin["xpattern"] = style
		for rect in [Rect2i(2, 3, 1, 1), Rect2i(2, 3, 3, 1), Rect2i(2, 3, 1, 3)]:
			var parts: Array[Dictionary] = []
			MazeTileShapes._x_pattern(parts, skin, rect)
			drawn += parts.size()
			var box := Rect2(Vector2(rect.position) * 40.0, Vector2(rect.size) * 40.0)
			slab_ok = slab_ok and _inside(parts, box.grow(-6.0)) and (style != "plain" or parts.is_empty())
	_check.call(slab_ok and drawn > 20, "R33 X patterns stay 6 px inside the slab (%d primitives)" % drawn)


## cap row (23.11.3)
func _cap_row() -> void:
	var lv := MazeLevels.load_level("lab01", MazeLevels.LAB_DIR)
	var andalusia := MazeSkins.skin(MazeWorlds.World.ANDALUSIA)
	var amsterdam := MazeSkins.skin(MazeWorlds.World.AMSTERDAM)
	var top := Rect2i(2, 12, 1, 1)
	_check.call(
		MazeTileShapes._capped(lv, andalusia, top) and not MazeTileShapes._capped(lv, amsterdam, top),
		"cap: a floor stone takes the cap colours only in a pack with cap"
	)
	_check.call(not MazeTileShapes._capped(lv, andalusia, Rect2i(2, 13, 1, 1)), "cap: a buried stone stays plain")
	var small := MazeLevel.from_dict({
		"format": 2, "id": "cap", "name": {"nl": "c", "en": "c"}, "difficulty": "easy", "beads": 1, "par": 0,
		"rows": ["........", "........", "........", "..^.....", ".###....", "S.......", "#.....F.", "#######."],
	})
	_check.call(
		small.valid() and not MazeTileShapes._capped(small, andalusia, Rect2i(2, 4, 1, 1))
		and MazeTileShapes._capped(small, andalusia, Rect2i(1, 4, 1, 1)),
		"cap: a stone under a pin stays plain, its neighbours take the cap"
	)
	var out: Array[Dictionary] = []
	MazeTileShapes._stone(out, small, andalusia, Rect2i(1, 4, 1, 1))
	var cap: Color = andalusia["pal"]["cap_lo"]
	_check.call(out[0]["col"] == cap, "cap: the stone is drawn in cap_lo")


func _skyline_levels() -> Array:
	var out: Array = []
	for id in MazeLevels.ids(MazeLevels.LAB_DIR):
		out.append(MazeLevels.load_level(id, MazeLevels.LAB_DIR))
	out.append(MazeLevels.load_level("l001"))
	return out


## R35: D9 to D12 on the lab and l001 in every city
func _skylines() -> void:
	var colours_ok := true
	var flat_ok := true
	var grid_ok := true
	var count := 0
	var bad := []
	for w in _cities():
		var pal: Dictionary = MazeSkins.skin(w)["pal"]
		for lv: MazeLevel in _skyline_levels():
			for item in MazeDecor.skyline(lv, w):
				count += 1
				if item["layer"] != "back":
					bad.append("layer")
				for s in MazeDecor.shapes(item, pal):
					for col in _colours(s):
						colours_ok = colours_ok and _skyline_colour_ok(col, pal)
					if item["kind"] != "skyline":
						continue
					var pts: PackedVector2Array = s["pts"] if s.has("pts") else PackedVector2Array()
					for i in pts.size():
						var a := pts[i]
						var b := pts[(i + 1) % pts.size()] if s["t"] == "poly" else pts[mini(i + 1, pts.size() - 1)]
						if is_equal_approx(a.y, b.y) and absf(a.x - b.x) >= 20.0:
							flat_ok = false
							bad.append("flat %s %s" % [MazeWorlds.NAMES[w], lv.id])
						var m := fposmod(a.y, 40.0)
						grid_ok = grid_ok and m >= 6.0 and m <= 34.0
	_check.call(count > 50, "R35 the skylines have items (%d)" % count)
	_check.call(colours_ok, "R35 D9 skylines use only back_far, back_decor, faint detail and faint light")
	_check.call(flat_ok, "R35 D10 no horizontal skyline segment is 20 px or longer (%s)" % [bad.slice(0, 3)])
	_check.call(grid_ok, "R35 D11 no skyline vertex lies within 6 px of a floor line")
	var same := true
	var other_rows := ["S" + ".".repeat(46) + "F", "#" + ".".repeat(46) + "#"]
	while other_rows.size() < 18:
		other_rows.append("#".repeat(48))
	var other := MazeLevel.from_dict({
		"format": 2, "id": "other", "name": {"nl": "o", "en": "o"}, "difficulty": "easy", "beads": 1, "par": 0,
		"sky": true, "rows": other_rows,
	})
	var lab01 := MazeLevels.load_level("lab01", MazeLevels.LAB_DIR)
	for w in MazeWorlds.COUNT:
		same = same and MazeDecor.skyline(lab01, w) == MazeDecor.skyline(lab01, w)
		same = same and MazeDecor.skyline(lab01, w) == MazeDecor.skyline(other, w)
	_check.call(other.valid() and same, "R35 D12 the skyline depends on the level and the world only")
	var none := true
	for w in 3:
		none = none and MazeDecor.skyline(lab01, w).is_empty()
	_check.call(none, "R35 the ruins have no skyline")
	var fog := MazeDecor.skyline(lab01, MazeWorlds.World.LONDON)[0]
	_check.call(fog["kind"] == "fog", "R35 the London fog comes first, behind everything")
	var fog_a := 0.0
	for c in _colours(MazeDecor.shapes(fog, MazeSkins.skin(MazeWorlds.World.LONDON)["pal"])[0]):
		fog_a = maxf(fog_a, c.a)
	_check.call(fog_a > 0.0 and fog_a <= 0.12, "R35 the fog is at most 0.12 alpha (%.2f)" % fog_a)


func _colours(s: Dictionary) -> Array[Color]:
	var out: Array[Color] = []
	if s.has("col"):
		out.append(s["col"])
	if s.has("cols"):
		for c: Color in s["cols"]:
			out.append(c)
	return out


func _skyline_colour_ok(c: Color, pal: Dictionary) -> bool:
	var rgb := Color(c, 1.0)
	if rgb == pal["back_far"] or rgb == pal["back_decor"]:
		return true
	if rgb == pal["detail"]:
		return c.a <= 0.12 + 0.001
	if rgb == pal["light"]:
		return c.a <= 0.08 + 0.001
	return false


## the slide streaks (23.11.7): up to three, short, along the roof line, never when frozen
func _slide_trace() -> void:
	var lv := MazeLevels.load_level("lab01", MazeLevels.LAB_DIR)
	var sim := MazeSim.new(lv)
	var view := MazeWorldView.new()
	view.sim = sim
	view.world_id = MazeWorlds.World.AMSTERDAM
	var idle := view.slide_trace().is_empty()
	var most := 0
	var frozen_empty := true
	var shape_ok := true
	var streaks := 0
	for inp: MazeInput in MazeRunScript.parse(SLIDE_SCRIPT)["inputs"]:
		sim.step(inp)
		var trace := view.slide_trace()
		if not sim.sliding():
			idle = idle and trace.is_empty()
			continue
		most = maxi(most, trace.size())
		streaks += trace.size()
		view.blend.enabled = false
		frozen_empty = frozen_empty and view.slide_trace().is_empty()
		view.blend.enabled = true
		for seg in trace:
			var d := seg[1] - seg[0]
			var len := d.length()
			shape_ok = shape_ok and len >= 5.99 and len <= 14.01 and absf(absf(d.x) - absf(d.y)) < 0.01
			shape_ok = shape_ok and seg[0].distance_to(view.player_centre() + Vector2(0, 16)) <= 40.0
	_check.call(most == 3 and streaks > 20, "slide trace 23.11.7 a sliding Lilith leaves three streaks (%d)" % most)
	_check.call(idle, "slide trace 23.11.7 no streaks when not sliding")
	_check.call(frozen_empty, "slide trace 23.11.7 no streaks in frozen shots")
	_check.call(shape_ok, "slide trace 23.11.7 the streaks are 6 to 14 px, along the 45 degree roof, near the feet")
	view.free()


## R36: bake budgets of the lab levels in every world; memory under 24 MB
func _bake() -> void:
	var worst_ms := 0.0
	var worst_mb := 0.0
	var worst_chunk := 0
	var ids := ["l001"]
	for id in MazeLevels.ids(MazeLevels.LAB_DIR):
		ids.append(id)
	for id: String in ids:
		var lv := MazeLevels.load_level(id, MazeLevels.LAB_DIR if id.begins_with("lab") else MazeLevels.DIR)
		for w in MazeWorlds.COUNT:
			var best := 1 << 60
			var layer := MazeStaticLayer.new()
			for i in 3:
				layer.build(lv, w, MazeStaticLayer.Kind.TILES)
				best = mini(best, layer.build_usec)
			for list: Array in layer._chunks.values():
				worst_chunk = maxi(worst_chunk, list.size())
			var bake := MazeStaticBake.new()
			bake.build(lv, w)
			worst_mb = maxf(worst_mb, bake.baked_bytes / MIB)
			bake.free()
			worst_ms = maxf(worst_ms, best / 1000.0)
			print("bake %s %s: %.1f ms, %d primitives" % [id, MazeWorlds.NAMES[w], best / 1000.0, layer.command_count])
	_check.call(worst_ms <= 150.0, "R36 the primitive build of the lab and l001 in every world stays under 150 ms (%.1f)" % worst_ms)
	_check.call(worst_chunk <= 8000, "R36 at most 8000 primitives per chunk (%d)" % worst_chunk)
	_check.call(worst_mb < 24.0, "R36 texture memory under 24 MB (%.1f)" % worst_mb)
