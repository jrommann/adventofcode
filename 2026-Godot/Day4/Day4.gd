extends Control

@export_file("*.txt") var dataFile:String
var barCodes:Array[String] = []
var instructionCount:int = 0

func _ready() -> void:
	var text = FileAccess.get_file_as_string(dataFile)
	barCodes.append_array(text.split("\n"))
	barCodes.pop_back() # remove emptyline
	
	for b in barCodes:
		_print("-------------")
		instructionCount += process_barcode(b.strip_edges())
		_print("-------------")
		_print("")
		
	_print("Total: %s" % instructionCount)

func _print(msg:Variant, newLine:bool = true) -> void:
	%TextEdit.text += str(msg)
	if newLine:
		%TextEdit.text += "\n"
	print(msg)

func process_barcode(barcode:String) -> int:
	var count:int = 0
	var length:int = barcode.length()
	var instructions:String = ""
	_print(barcode)
	
	#var dict:Dictionary[String, int]
	#
	#for c in barcode:
		#if dict.has(c):
			#break
		#if c == "?":
			#continue
		#count += 1
		#dict[c] = 0
		#instructions += c
	#
	## all wild cards
	#if barcode.contains("?") == false:
		#pass #instructions and count filled from first barcode read
	#elif dict.size() == 0:
		#count = 1
		#instructions = "r"
	#elif dict.size() == 1:
		#count = 1
		#instructions = dict.keys()[0]
	#else:
	instructions = _brute_force(barcode)
	count = instructions.length()
		
	#var code := build_barcode(instructions, length)
	#if test_barcode(barcode, code):
	#_print("success")
		
	_print(instructions)
	_print(count)
	return count

func _trim(barcode:String) -> String:
	var code := barcode
	while(code.length() > 0 && code[0] == "?"):
		code = code.trim_prefix("?")
	
	while(code.length() > 0 && code[code.length()-1] == "?"):
		code = code.trim_suffix("?")
	
	return code

func _brute_force(barcode:String) -> String:
	var validCodes:PackedStringArray
	for c in barcode:
		if validCodes.has(c):
			break
		if c == "?":
			continue
		validCodes.append(c)
	if validCodes.size() == 0:
		validCodes.append("r")
	
	var validCodeIndex:int = 0
	var instructions:String = ""
	var patternFound:bool = false
	var barcodeLength:int = barcode.length()
	var instructionLength:int = 1
	var lastMatch:PackedByteArray = [0]
	while(patternFound == false and instructionLength < barcodeLength):
		for i in instructionLength:
			if lastMatch[i] == 1:
				continue
			
			var char := ""
			if barcode[i] == "?":
				char = validCodes[validCodeIndex]
			else:
				char = barcode[i]
			
			var ri := instructions.find("?")
			if ri == -1:
				instructions += char
			else:
				instructions[ri] = char
				
		var code = build_barcode(instructions, barcodeLength)
		lastMatch = get_match_indexes(barcode, code)
		if test_barcode(barcode, code):
			_print("success")
			return instructions
		else:
			_print(lastMatch)
		
		var firstMatch:int = -1
		#var newnstructions = ""
		for i in validCodes.size():
			instructions += "?"
			if lastMatch[i] == 1:
				instructions[i] = validCodes[validCodeIndex]
				if firstMatch == -1:
					firstMatch = i

		if firstMatch == -1:
			instructions == ""
		else:
			instructionLength += 1
		
		validCodeIndex += 1
		if validCodeIndex >= validCodes.size():
			validCodeIndex = 0
			instructionLength += 1
		
	
	_print("failure")
	return ""

func build_barcode(instructions:String, length:int) -> String:
	#construct new barcode from instructions
	var newCode:String = ""
	while(newCode.length() < length):
		newCode += instructions
	
	#trim code
	newCode = newCode.substr(0, length)
	
	return newCode

func get_match_indexes(barcode:String, testcode:String) -> PackedByteArray:
	var matches:PackedByteArray = []
	#test code for matching
	for i in range(barcode.length()):
		if barcode[i] == testcode[i]:
			matches.append(1)
		else:
			matches.append(0)
	
	return matches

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
	
	_print("%s = %s : %s" %[testcode , barcode, result])
	return result
