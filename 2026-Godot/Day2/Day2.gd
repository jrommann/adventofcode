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
	
	#part 2 follow the longest path possible
	path = build_longest_path(path)
	
	#part 1 just follow the path
	travel_path(path)

func build_longest_path(edit_path:String) -> String:
	var dict:Dictionary[String, String]
	for w in waypoints:
		dict[w] = "".lpad(edit_path.count(w), w)
	
	index = 0
	var curWP:String = waypoints[index]
	
	var newPath:String = ""
	var longestDist:int = 0
	var removeWP:String = ""
	
	while(edit_path.length() > 0):
		longestDist = 0
		for wp in edit_path:
			var d := get_distance(curWP, wp)
			if d > longestDist:
				removeWP = wp
				longestDist = d
		
		newPath += dict[removeWP]
		edit_path = edit_path.replace(removeWP, "")
		#print(edit_path)
		#print(newPath)
		
		increase_index()
		curWP = waypoints[index]
	
	return newPath

func get_distance(startWP:String, endWP:String) -> int:
	var d:int = 0
	var si:int = waypoints.find(startWP)
	var ei:int = waypoints.find(endWP)
	if si == ei:
		d = waypoints.length()
	elif si < ei:
		d = abs(ei - si)
	else: #si > ei
		d = abs(si-ei)
	
	return d

func travel_path(path_to_travel):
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
	
	print("Distance travelled")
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
