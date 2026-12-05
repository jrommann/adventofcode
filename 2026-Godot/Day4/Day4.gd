extends Control

@export_file("*.txt") var dataFile:String
var barCodes:Array[String] = []
var instructionCount:int = 0

func _ready() -> void:
	var text = FileAccess.get_file_as_string(dataFile)
	barCodes.append_array(text.split("\n"))
	barCodes.pop_back() # remove emptyline
	
	for b in barCodes:
		print("-------------")
		instructionCount += process_barcode(b.strip_edges())
		print("-------------")
		print("")
		
	print(instructionCount)

func process_barcode(barcode:String) -> int:
	var count:int = 0
	var length:int = barcode.length()
	var split:PackedStringArray = barcode.split("?")
	var instructions:String = ""
	print(barcode)
	print(split)
	
	var dict:Dictionary[String, int]
	
	for c in barcode:
		if dict.has(c):
			break
		if c == "?":
			continue
		count += 1
		dict[c] = 0
		instructions += c
	
	# all wild cards
	if dict.size() == 0:
		count = 1
		instructions = "r"
		
	var code := build_barcode(instructions, length)
	if not test_barcode(barcode, code):
		instructions = instructions.reverse()
		code = build_barcode(instructions, length)
		if not test_barcode(barcode, code):
			instructions = _get_sub_pattern(barcode)
			instructions = _brute_force(instructions, barcode)
			count = instructions.length()
		
	print(instructions)
	print(count)
	return count

func _get_sub_pattern(barcode:String) -> String:
	barcode = barcode.trim_prefix("?").trim_suffix("?")
	return barcode

func _brute_force(instructions:String, barcode:String) -> String:
	var chars:PackedStringArray = []
	for c in instructions:
		if c != "?":
			chars.append(c)
	
	var i:int = 0
	var newInstuctions:String = ""
	while(newInstuctions.length() != instructions.length()):
		newInstuctions += chars[i]
		i += 1
		if i >= chars.size():
			i = 0
	
	var code = build_barcode(newInstuctions, barcode.length())
	if test_barcode(barcode, code):
		return instructions
	
	
	return ""

func build_barcode(instructions:String, length:int) -> String:
	#construct new barcode from instructions
	var newCode:String = ""
	while(newCode.length() < length):
		newCode += instructions
	
	#trim code
	newCode = newCode.substr(0, length)
	
	return newCode

func test_barcode(barcode:String, testcode:String) -> bool:
	if barcode.length() != testcode.length():
		push_error("codes are not the same length")
		return false
	
	var result:bool = true
	
	#test code for matching
	for i in range(barcode.length()):
		if barcode[i] == "?":
			continue
		if barcode[i] != testcode[i]:
			result = false
	
	print("%s = %s : %s" %[testcode , barcode, result])
	return result
