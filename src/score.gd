class_name Score
extends Container

var score := 0

func add_score(s: int) -> void:
	score += s
	$Label.text=str(score)
