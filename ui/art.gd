class_name MazeArt
extends RefCounted
## Pure helpers for the look: deterministic hash of a cell, ring-face rule, contrast maths (design 18.5).


## integer-only hash of (x, y, salt); same value on every platform
static func hash3(x: int, y: int, salt: int) -> int:
	var h := (x * 374761393 + y * 668265263 + salt * 2147483647) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	return h ^ (h >> 16)


static func pick(x: int, y: int, salt: int, n: int) -> int:
	return hash3(x, y, salt) % n


static func chance(x: int, y: int, salt: int, percent: int) -> bool:
	return hash3(x, y, salt) % 100 < percent


## true when a ring may sit on this face: # block, cell in front neither solid, slope nor spike (design 3.10 step 6)
static func lip_face(level: MazeLevel, cell: Vector2i, face: int) -> bool:
	if level.cell(cell.x, cell.y) != MazeLevel.Cell.SOLID:
		return false
	var front := cell + MazeLevel.FACE_STEP[face]
	return not level.covered(front.x, front.y) and level.cell(front.x, front.y) != MazeLevel.Cell.SPIKE


## WCAG relative luminance
static func luminance(c: Color) -> float:
	return 0.2126 * _lin(c.r) + 0.7152 * _lin(c.g) + 0.0722 * _lin(c.b)


## WCAG contrast ratio, symmetric
static func contrast(a: Color, b: Color) -> float:
	var la := luminance(a)
	var lb := luminance(b)
	return (maxf(la, lb) + 0.05) / (minf(la, lb) + 0.05)


## sRGB to CIELAB, D65 (design 23.11.4)
static func lab(c: Color) -> Vector3:
	var r := _lin(c.r)
	var g := _lin(c.g)
	var b := _lin(c.b)
	var x := (0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047
	var y := 0.2126729 * r + 0.7151522 * g + 0.0721750 * b
	var z := (0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883
	var fx := _lab_f(x)
	var fy := _lab_f(y)
	var fz := _lab_f(z)
	return Vector3(116.0 * fy - 16.0, 500.0 * (fx - fy), 200.0 * (fy - fz))


## CIE76 colour difference: distance in Lab
static func delta_e(a: Color, b: Color) -> float:
	return lab(a).distance_to(lab(b))


static func _lab_f(t: float) -> float:
	return pow(t, 1.0 / 3.0) if t > 0.008856 else 7.787 * t + 16.0 / 116.0


static func _lin(v: float) -> float:
	return v / 12.92 if v <= 0.04045 else pow((v + 0.055) / 1.055, 2.4)
