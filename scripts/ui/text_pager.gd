class_name TextPager
extends RefCounted
## Splits text into word-wrapped lines and pages, so a box can show a fixed
## number of lines at a time (like old handheld RPG text boxes).


static func wrap_lines(text: String, font: Font, size: int, width: float) -> PackedStringArray:
	var lines := PackedStringArray()
	for para in text.split("\n"):
		var cur := ""
		for word in para.split(" ", false):
			var trial: String = word if cur == "" else cur + " " + word
			if cur != "" and font.get_string_size(trial, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > width:
				lines.append(cur)
				cur = word
			else:
				cur = trial
		lines.append(cur)
	return lines


static func pages(text: String, font: Font, size: int, width: float, lines_per_page := 2) -> PackedStringArray:
	var lines := wrap_lines(text, font, size, width)
	var out := PackedStringArray()
	for i in range(0, lines.size(), lines_per_page):
		out.append("\n".join(lines.slice(i, i + lines_per_page)))
	return out
