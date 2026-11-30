extends RefCounted
## Android export preset, launcher icons and CI test app (White Kit design 16.2 to 16.4).

const AndroidIcons := preload("res://tools/android_icons.gd")
const NAME := "maze"
const TITLE := "White Maze"
# sensor landscape, same as the iOS app
const ORIENTATION := 4
const PRESETS := "res://export_presets.cfg"
const WORKFLOWS := "res://.github/workflows/"
const CI := WORKFLOWS + "ci.yml"

var _check: Callable


func run(check: Callable, _node: Node) -> void:
	_check = check
	var cfg := ConfigFile.new()
	_check.call(cfg.load(PRESETS) == OK, "export_presets.cfg loads (android)")
	_preset_tests(cfg)
	_raw_tests()
	_icon_tests()
	_ci_tests()


## exact lines of design 16.2, each must occur once in export_presets.cfg
static func expected_lines() -> Array[String]:
	return [
		'name="Android"',
		'platform="Android"',
		"runnable=true",
		'export_filter="all_resources"',
		'export_path="build/android/white-%s.aab"' % NAME,
		"gradle_build/use_gradle_build=true",
		"gradle_build/export_format=1",
		'gradle_build/target_sdk="36"',
		'gradle_build/min_sdk=""',
		"architectures/armeabi-v7a=true",
		"architectures/arm64-v8a=true",
		"architectures/x86=false",
		"architectures/x86_64=false",
		"version/code=1",
		'version/name=""',
		'package/unique_name="nl.steefbeest.white%s"' % NAME,
		'package/name="%s"' % TITLE,
		"package/signed=false",
		'launcher_icons/main_192x192="res://export/android/icons/icon_192.png"',
		'launcher_icons/adaptive_foreground_432x432="res://export/android/icons/adaptive_foreground_432.png"',
		'launcher_icons/adaptive_background_432x432="res://export/android/icons/adaptive_background_432.png"',
		'launcher_icons/adaptive_monochrome_432x432=""',
		"permissions/internet=false",
	]


func _platform(cfg: ConfigFile, platform: String) -> Array[String]:
	var out: Array[String] = []
	for s in cfg.get_sections():
		if s.begins_with("preset.") and not s.ends_with(".options") and cfg.get_value(s, "platform", "") == platform:
			out.append(s)
	return out


func _preset_tests(cfg: ConfigFile) -> void:
	var android := _platform(cfg, "Android")
	var ios := _platform(cfg, "iOS")
	var web := _platform(cfg, "Web")
	_check.call(android.size() == 1, "exactly one Android preset")
	if android.size() != 1 or ios.size() != 1 or web.size() != 1:
		return
	var p := android[0]
	var o := p + ".options"
	for key in ["include_filter", "exclude_filter"]:
		_check.call(cfg.get_value(p, key) == cfg.get_value(ios[0], key) and cfg.get_value(p, key) == cfg.get_value(web[0], key),
				"Android %s equals the iOS and web ones" % key)
	_check.call(cfg.get_value(p, "encrypt_pck") == false, "Android pck is not encrypted")
	var perms: Array[String] = []
	for key in cfg.get_section_keys(o):
		var v: Variant = cfg.get_value(o, key)
		if key.begins_with("permissions/") and v is bool and v:
			perms.append(key)
	# no network code in the game (no HTTPRequest, no online feature in the design)
	_check.call(perms.is_empty(), "no Android permissions: %s" % [perms])
	_check.call(ProjectSettings.get_setting("display/window/handheld/orientation") == ORIENTATION,
			"project orientation (Android and iOS) is unchanged")


## lines of the Android preset: its [preset.N] and [preset.N.options] sections
static func android_lines(lines: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	var section := PackedStringArray()
	var android := false
	for line in lines + PackedStringArray(["[end]"]):
		if line == "[end]" or (line.begins_with("[preset.") and not line.ends_with(".options]")):
			if android:
				out.append_array(section)
			section = PackedStringArray()
			android = false
		if line == "[end]":
			break
		section.append(line)
		android = android or line == 'platform="Android"'
	return out


func _raw_tests() -> void:
	var lines := FileAccess.get_file_as_string(PRESETS).split("\n")
	var own := android_lines(lines)
	var bad: Array[String] = []
	for want in expected_lines():
		if own.count(want) != 1:
			bad.append(want)
	_check.call(not own.is_empty() and bad.is_empty(),
			"each line of kit design 16.2 occurs exactly once in the Android preset: missing or doubled %s" % [bad])
	# release route replaces both lines by exact match in its snapshot
	for prefix in ["version/name=", "version/code=", "package/unique_name=", "package/name="]:
		var hits := 0
		for line in lines:
			if line.begins_with(prefix):
				hits += 1
		_check.call(hits == 1, "%s occurs exactly once in export_presets.cfg" % prefix)
	var text := "\n".join(lines)
	_check.call(not text.contains("com.st33f."), "no com.st33f. package in export_presets.cfg")
	_check.call(not text.contains('.debug"'), "debug package is never committed")
	_check.call(not text.contains("keystore/"), "no keystore settings in export_presets.cfg")


func _icon_tests() -> void:
	var main := Image.load_from_file(AndroidIcons.MAIN)
	_check.call(main != null and main.get_size() == Vector2i(192, 192) and main.detect_alpha() == Image.ALPHA_NONE
			and _near(main.get_pixel(0, 0), AndroidIcons.BG), "Android 192 icon is an opaque 192 px square with #1B1F26 corners")
	_check.call(main != null and main.get_data() == AndroidIcons.main_icon().get_data(), "Android 192 icon is up to date with icon.svg")
	var fg := Image.load_from_file(AndroidIcons.FOREGROUND)
	_check.call(fg != null and fg.get_size() == Vector2i(432, 432) and fg.detect_alpha() != Image.ALPHA_NONE,
			"adaptive foreground is 432 px with alpha")
	_check.call(fg != null and fg.get_data() == AndroidIcons.foreground().get_data(), "adaptive foreground is up to date with icon.svg")
	if fg != null:
		_check.call(_clear_outside_safe_circle(fg), "adaptive foreground is clear outside the 264 px safe circle")
		_check.call(fg.get_pixel(216, 216).a > 0.99, "adaptive foreground has the logo in the centre")
	var bg := Image.load_from_file(AndroidIcons.BACKGROUND)
	_check.call(bg != null and bg.get_size() == Vector2i(432, 432) and bg.detect_alpha() == Image.ALPHA_NONE
			and _near(bg.get_pixel(0, 0), AndroidIcons.BG), "adaptive background is an opaque 432 px #1B1F26 square")
	_check.call(bg != null and bg.get_data() == AndroidIcons.background().get_data(), "adaptive background is up to date")


func _ci_tests() -> void:
	var dir := DirAccess.open(WORKFLOWS)
	var st33f: Array[String] = []
	if dir != null:
		for f in dir.get_files():
			if FileAccess.get_file_as_string(WORKFLOWS + f).contains("com.st33f."):
				st33f.append(f)
	_check.call(dir != null and st33f.is_empty(), "no com.st33f. package in the workflows: %s" % [st33f])
	var ci := FileAccess.get_file_as_string(CI)
	_check.call(ci.contains("- name: Android debug build (test app <app id>.debug, never committed)"),
			"CI has the Android debug build step of kit design 16.4")
	_check.call(ci.contains("apk=build/android/white-%s-debug.apk" % NAME) and ci.contains("name: android-debug"),
			"CI builds white-%s-debug.apk into the android-debug artifact" % NAME)
	_check.call(ci.contains('[ "$got" = "$pkg.debug" ]'), "CI checks the test app package is <app id>.debug")
	_check.call(ci.contains("cp build/android/*.apk build/web/android.apk"), "CI puts the test app next to the play version")


func _clear_outside_safe_circle(img: Image) -> bool:
	var c := Vector2(img.get_width(), img.get_height()) / 2.0
	var r := AndroidIcons.SAFE_SIZE / 2.0
	for y in img.get_height():
		for x in img.get_width():
			if Vector2(x + 0.5, y + 0.5).distance_to(c) > r and img.get_pixel(x, y).a > 0.0:
				return false
	return true


func _near(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) <= 1.5 / 255.0 and absf(a.g - b.g) <= 1.5 / 255.0 and absf(a.b - b.b) <= 1.5 / 255.0
