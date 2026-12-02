extends Control

var dataFile:String = "res://Day2/Day2PuzzleData.txt"

@export var tRect:TextureRect
@export var holder:FlowContainer
@export var path:String

var waypoints:String = "roygbv"
var index:int = 0
var count:int = 0
var length:int = 0
var lastWP:String = "r"

func _ready():
	path = FileAccess.get_file_as_string(dataFile).strip_edges()
	%LabelPath.text += path
	length = waypoints.length()-1
	for c in path:
		if lastWP == waypoints[index]:
			increase_index()
			count += 1
		
		count = next_waypoint(c, count)
		var t = create_rect()
		set_rect(t, c, count)
		lastWP = c
		
	print(count)

func next_waypoint(w:String, c:int) -> int:
	if w != waypoints[index]:
		increase_index()
		c = next_waypoint(w, c+1)
	
	return c

func increase_index():
	index +=1
	if index > length:
		index = 0

func create_rect() -> TextureRect:
	var t = tRect.duplicate()
	t.show()
	holder.add_child(t)
	return t

func set_rect(rect:TextureRect, colorName:String, count:int):
	rect.get_child(0).text = str(count)
	match(colorName):
		"r":
			rect.modulate = Color.RED
		"o":
			rect.modulate = Color.ORANGE
		"y":
			rect.modulate = Color.YELLOW
		"g":
			rect.modulate = Color.GREEN
		"b":
			rect.modulate = Color.BLUE
		"v":
			rect.modulate = Color.VIOLET
