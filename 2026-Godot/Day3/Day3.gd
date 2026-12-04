extends Control

const GROUND:int = 0
const TREE:int = 1
const GROUND_CHR:String = "."
const TREE_CHR:String = "#"
const GROUND_COLOR:Color = Color.SADDLE_BROWN
const TREE_COLOR:Color = Color.DARK_GREEN
const HIGH_COLOR:Color = Color.YELLOW

@export_file("*.txt") var mapFile:String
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
	
	build_map()
	await get_tree().create_timer(.25).timeout
	count_squares()

#region -> build map
func build_map() -> void:
	#read map file and split on newline
	var text = FileAccess.get_file_as_string(mapFile)
	var lines := text.split("\n")
	
	#get rows and cols
	cols = lines[0].length()
	rows = lines.size()-1 #last is empty	
	lbl.text = "Rows: %s Cols: %s" % [rows, cols]
	
	mapGrid.columns = cols
	tileSize = 900 / cols 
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
				if _is_square(rPos, cPos, sqSize):
					countedSquares += 1
					_hightlight(rPos, cPos, sqSize, true)
					await get_tree().create_timer(.1).timeout
				cPos += 1
				#print("%s.%s" % [rPos, cPos])
			rPos += 1
		sqSize -= 1
			
	lbl.text += " | Total squares: %s" % countedSquares
	
func _is_square(row:int, col:int, sqSize:int) -> bool:
	#check if sqaure is in the map
	if row < 0: return false
	if row + sqSize >= rows: return false
	if col < 0: return false
	if col + sqSize >= cols: return false
	
	#check if any corner is ground
	if map[row][col] == GROUND: return false #top left
	if map[row+sqSize][col+sqSize] == GROUND: return false #bot right
	if map[row+sqSize][col] == GROUND: return false #bot left
	if map[row][col+sqSize] == GROUND: return false #top right
	
	return true

func _hightlight(row:int, col:int, sqSize:int, on:bool) -> void:
	if row < 0: return
	if row + sqSize >= rows: return
	if col < 0: return
	if col + sqSize >= cols: return
	
	if on:
		mapTiles[row][col].modulate = HIGH_COLOR
		mapTiles[row+sqSize][col+sqSize].modulate = HIGH_COLOR
		mapTiles[row+sqSize][col].modulate = HIGH_COLOR
		mapTiles[row][col+sqSize].modulate = HIGH_COLOR
	else:
		pass

func _print_square(sqSize:int) -> void:
	for l in sqSize:
		print(String().rpad(sqSize, "."))
	print(String().rpad(cols+1, "-"))
#endregion
	
	
