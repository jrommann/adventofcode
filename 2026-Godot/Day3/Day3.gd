extends Control

const GROUND:int = 0
const TREE:int = 1
const GROUND_CHR:String = "."
const TREE_CHR:String = "#"
const GROUND_COLOR:Color = Color.SADDLE_BROWN
const TREE_COLOR:Color = Color.DARK_GREEN
const HIGH_COLOR:Color = Color.YELLOW
const ROT_HIGH_COLOR:Color = Color.AQUA

@export_file("*.txt") var mapFiles:Array[String]
@export var lbl:Label
@export var mapGrid:GridContainer
@export var mapTile:TextureRect

var map:Array[PackedInt32Array] = []
var mapTiles:Array[Array] = []
var rows:int = 0
var cols:int = 0
var countedSquares:int = 0
var tileSize:float

func _ready() -> void:
	
	for file in mapFiles:
		reset_map()
		await get_tree().create_timer(.25).timeout
		build_map(file)
		await get_tree().create_timer(.25).timeout
		await count_squares()
		await get_tree().create_timer(1).timeout
		
	lbl.text += "DONE"
	reset_map()

func reset_map() -> void:
	countedSquares = 0
	map.clear()
	mapTiles.clear()
	var nodes = mapGrid.get_children()
	for n in nodes:
		n.queue_free()

#region -> build map
func build_map(file:String) -> void:
	
	#read map file and split on newline
	var text = FileAccess.get_file_as_string(file)
	var lines := text.split("\n")
	
	#get rows and cols
	cols = lines[0].length()
	rows = lines.size()-1 #last is empty	
	lbl.text += "Map: %s | %s x %s" % [file.get_file(), rows, cols]
	
	#set the grid container cols
	mapGrid.columns = cols
	
	#calc how big to make the map tiles to try and fit them all on the screen
	tileSize = 900.0 / cols 
	mapTile.custom_minimum_size = Vector2(tileSize, tileSize)
	mapTile.custom_maximum_size = Vector2(tileSize, tileSize)
	
	#build the map
	for i in range(rows):
		var line = lines[i].strip_edges()
		var row := PackedInt32Array()
		var tileRow := Array()
		for c in line:
			if c == TREE_CHR:
				row.append(TREE)
				tileRow.append(_add_tile(true))
			else:
				row.append(GROUND)
				tileRow.append(_add_tile(false))
		map.append(row)
		mapTiles.append(tileRow)

func _add_tile(isTree:bool) -> TextureRect:
	var t:TextureRect = mapTile.duplicate()
	t.show()
	t.set_meta("tree", isTree)
	if isTree:
		t.modulate = TREE_COLOR
	else:
		t.modulate = GROUND_COLOR
	mapGrid.add_child(t)
	
	return t
#endregion

#region -> count the squares
func count_squares() -> void:
	var sqSize:int = cols
	while(sqSize > 0):
		#_print_square(sqSize)
		var rPos:int = 0
		while(rPos < rows):
			var cPos:int = 0
			while(cPos < cols):
				var rect := Rect2i(cPos, rPos, sqSize, sqSize)
				if _is_square(rect):
					await get_tree().create_timer(.1).timeout
				if sqSize > 1 and _is_rotated_square(rect):
					await get_tree().create_timer(.1).timeout
				cPos += 1
			rPos += 1
		sqSize -= 1
		print(sqSize)
			
	lbl.text += " | Total squares: %s\n" % countedSquares
	
func _in_map(row:int, col:int, sqSize:int, rot:int) -> bool:
	#check if sqaure is in the map
	if row < 0: return false
	if row + sqSize >= rows: return false
	if col < 0: return false
	if col + sqSize >= cols: return false
	
	if rot > 0:
		if row + rot >= rows: return false
		if row + sqSize - rot >= rows: return false
		if col + rot >= cols: return false
		if col + sqSize - rot >= cols: return false
	
	return true
	
func _is_square(rect:Rect2i) -> bool:
	var sqSize := rect.size.x
	if not _in_map(rect.position.y, rect.position.x, sqSize, 0): return false
	#check if any corner is ground
	if map[rect.position.y][rect.position.x] == GROUND: return false #top left
	if map[rect.position.y+sqSize][rect.position.x+sqSize] == GROUND: return false #bot right
	if map[rect.position.y+sqSize][rect.position.x] == GROUND: return false #bot left
	if map[rect.position.y][rect.position.x+sqSize] == GROUND: return false #top right
	
	countedSquares += 1
	_hightlight(rect, 0)
	
	return true
	
func _is_rotated_square(rect:Rect2i) -> bool:
	var found:bool = false
	var sqSize := rect.size.x
	for i in range(1, sqSize):
		if not _in_map(rect.position.y, rect.position.x, sqSize, i): continue
		#top left
		if map[rect.position.y][rect.position.x+i] == GROUND: continue
		#bot right
		if map[rect.position.y+sqSize][rect.position.x+sqSize-i] == GROUND: continue
		#bot left
		if map[rect.position.y+sqSize-i][rect.position.x] == GROUND: continue
		#top right
		if map[rect.position.y+i][rect.position.x+sqSize] == GROUND: continue
		
		#got a square
		_hightlight(rect, i)
		
		countedSquares += 1
		found = true
		
	return found

func _hightlight(rect:Rect2i, rot:int) -> void:
	if rot == 0:
		mapTiles[rect.position.y][rect.position.x+rot].modulate = HIGH_COLOR
		mapTiles[rect.end.y][rect.end.x-rot].modulate = HIGH_COLOR
		mapTiles[rect.end.y-rot][rect.position.x].modulate = HIGH_COLOR
		mapTiles[rect.position.y+rot][rect.end.x].modulate = HIGH_COLOR
	else:
		mapTiles[rect.position.y][rect.position.x+rot].modulate = ROT_HIGH_COLOR
		mapTiles[rect.end.y][rect.end.x-rot].modulate = ROT_HIGH_COLOR
		mapTiles[rect.end.y-rot][rect.position.x].modulate = ROT_HIGH_COLOR
		mapTiles[rect.position.y+rot][rect.end.x].modulate = ROT_HIGH_COLOR

func _print_square(sqSize:int) -> void:
	for l in sqSize:
		print(String().rpad(sqSize, "."))
	print(String().rpad(cols+1, "-"))
#endregion
	
	
