extends SceneTree
## Replays the finish scripts of the native solver in MazeSim (design 23.10.4).
## godot --headless --path . -s res://tools/replay_finishes.gd -- --levels=build/solver/levels.txt
##     --cases=build/solver/finishes.txt
## One case per line: <level id>|<rings as x,y,face;... or empty>|<run script>, face as up, down, left, right.
## Exit 1 unless every script reaches the finish without a death.

const TRACE := preload("res://tools/trace_sim.gd")


func _init() -> void:
	var src := "build/solver/levels.txt"
	var cases := "build/solver/finishes.txt"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--levels="):
			src = a.get_slice("=", 1)
		elif a.begins_with("--cases="):
			cases = a.get_slice("=", 1)
	var root := ProjectSettings.globalize_path("res://")
	var by_id := {}
	for lv in TRACE._read(src if src.is_absolute_path() else root.path_join(src)):
		by_id[lv.id] = lv
	var f := FileAccess.open(cases if cases.is_absolute_path() else root.path_join(cases), FileAccess.READ)
	if f == null:
		printerr("replay: cannot read %s" % cases)
		quit(1)
		return
	var bad := 0
	var count := 0
	for line in f.get_as_text().split("\n", false):
		var p := line.split("|")
		var lv: MazeLevel = by_id.get(p[0])
		if p.size() != 3 or lv == null:
			printerr("replay: bad case %s" % line)
			bad += 1
			continue
		var run := MazeLevel.from_dict({
			"format": 2, "id": lv.id, "name": {"nl": "t", "en": "t"}, "difficulty": "easy", "beads": lv.beads,
			"par": 0, "sky": lv.sky, "rows": Array(lv.render()),
		})
		run.preset_rings = lv.preset_rings.duplicate()
		run.preset_rings.append_array(_rings(p[1]))
		var sim := MazeSim.new(run)
		for inp in MazeRunScript.parse(p[2])["inputs"]:
			sim.step(inp)
			if sim.finished():
				break
		count += 1
		if not sim.finished() or sim.deaths > 0:
			print("replay FAILED: %s (%s) finished %s, deaths %d" % [p[0], p[1], sim.finished(), sim.deaths])
			bad += 1
	print("replay: %d finish scripts, %d failed" % [count, bad])
	quit(1 if bad > 0 else 0)


static func _rings(text: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if text == "":
		return out
	for item in text.split(";"):
		var q := item.split(",")
		out.append({"cell": Vector2i(int(q[0]), int(q[1])), "face": MazeLevel.FACE_NAMES.find(q[2])})
	return out
