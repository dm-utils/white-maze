extends SceneTree
## Android launcher icons from icon.svg: godot --headless --path . -s res://tools/android_icons.gd
## White Kit design 16.3: opaque 192 icon (same artwork as iOS), adaptive foreground = logo w/o its background tile,
## 256 px, so it stays inside the 264 px safe circle of 432, adaptive background = flat #1B1F26

const IosIcons := preload("res://tools/ios_icons.gd")
const MAIN_SIZE := 192
const ADAPTIVE_SIZE := 432
# safe zone: 66 of 108 dp
const SAFE_SIZE := 264
# logo square; its rounded corners must stay inside the safe circle
const LOGO_SIZE := 256
const BG := Color("#1B1F26")
const DIR := "res://export/android/icons"
const MAIN := DIR + "/icon_192.png"
const FOREGROUND := DIR + "/adaptive_foreground_432.png"
const BACKGROUND := DIR + "/adaptive_background_432.png"


static func main_icon() -> Image:
	return IosIcons.render(MAIN_SIZE)


static func foreground() -> Image:
	var svg := FileAccess.get_file_as_string("res://icon.svg")
	# drop full-size background tile; adaptive background supplies it
	var tile := RegEx.create_from_string('<rect width="128" height="128"[^>]*/>')
	var src := Image.new()
	src.load_svg_from_string(tile.sub(svg, ""), LOGO_SIZE / 128.0)
	src.convert(Image.FORMAT_RGBA8)
	var img := Image.create(ADAPTIVE_SIZE, ADAPTIVE_SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var at := (ADAPTIVE_SIZE - LOGO_SIZE) / 2
	img.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(at, at))
	return img


static func background() -> Image:
	var img := Image.create(ADAPTIVE_SIZE, ADAPTIVE_SIZE, false, Image.FORMAT_RGB8)
	img.fill(BG)
	return img


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var out := {MAIN: main_icon(), FOREGROUND: foreground(), BACKGROUND: background()}
	for path in out:
		var err: int = out[path].save_png(path)
		print("%s %s" % [path, "ok" if err == OK else "error %d" % err])
		if err != OK:
			quit(1)
			return
	quit(0)
