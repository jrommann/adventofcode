extends Control

@export var isPart2:bool = false
@export_file("*.txt") var dataFile:String
var barCodes:Array[String] = []
var instructions:Array[String] = []

var total:int = 0
var progress:float = 0.0
var instructionCount:int = 0
var successCount:int = 0
var failureCount:int = 0

signal barcode_done(count:int, success:bool)

func _ready() -> void:
	#region update ui
	barcode_done.connect(_update_counts)
	#endregion
	
	var text = FileAccess.get_file_as_string(dataFile)
	barCodes.append_array(text.split("\n"))
	barCodes.pop_back() # remove emptyline
	
	total = barCodes.size()
	instructions.resize(total)
	%Label4.text += str(total)

	_update_ui()
	await get_tree().create_timer(1).timeout

	var taskID:int = WorkerThreadPool.add_group_task(
	_brute_force, barCodes.size(), -1, false, "Process barcodes")
	
	while(WorkerThreadPool.is_group_task_completed(taskID)):
		await get_tree().create_timer(1).timeout
	
	if isPart2:
		var superBarCode:String
		for b in barCodes:
			superBarCode += b.strip_edges()
		var length:=superBarCode.length()
		_print(superBarCode + " L:%s" % length)
		for instruction in instructions:
			#print(instruction)
			var code = build_barcode(instruction, length)
			if test_barcode(superBarCode, code):
				_print("sucess: %s | %s" % [instruction, instruction.length()])
		
		_print("DONE")

func _update_counts(count:int, success:bool): 

	instructionCount += count
	if success:
		successCount += 1
	else:
		failureCount += 1
	
	progress = (float(successCount+failureCount)/float(total))
	_update_ui()

func _update_ui():
	%SpinBoxTotal.value = instructionCount
	%SpinBoxSuccess.value = successCount
	%SpinBoxFailure.value = failureCount
	%ProgressBar.value = progress

func _print(msg:Variant, newLine:bool = true) -> void:
	%TextEdit.text += str(msg)
	if newLine:
		%TextEdit.text += "\n"
	print(msg)

func _trim(barcode:String) -> String:
	var code := barcode
	while(code.length() > 0 && code[0] == "?"):
		code = code.trim_prefix("?")
	
	while(code.length() > 0 && code[code.length()-1] == "?"):
		code = code.trim_suffix("?")
	
	return code

func _valid_codes(barcode:String) -> PackedStringArray:
	var validCodes:PackedStringArray
	for c in barcode:
		if validCodes.has(c):
			continue
		if c == "?":
			continue
		validCodes.append(c)
	
	if validCodes.size() == 0:
		validCodes.append("r")
	return validCodes

func _brute_force(idx:int) -> void:
	var barcode = barCodes[idx].strip_edges()
	var barcodeLength := barcode.length()
	var validCodes:PackedStringArray = _valid_codes(barcode)
	var toCheck := _all_combos(validCodes, barcodeLength)
	
	for instruction in toCheck:
		var code = build_barcode(instruction, barcodeLength)
		if test_barcode(barcode, code):
			#_print("success")
			instructions[idx] = instruction
			barcode_done.emit.call_deferred(instruction.length(), true)
			return
			
	#_print("failure " + barcode)
	barcode_done.emit.call_deferred(0, false)

func _all_combos(codes:PackedStringArray, maxCodeLength:int) -> Array[String]:
	var combos:Array[String] = []
	var current: Array[String] = [""]
	for length in range(1, maxCodeLength + 1):
		var next: Array[String] = []
		for prefix in current:
			for l in codes:
				next.append(prefix + l)
		combos.append_array(next)
		current = next
	
	return combos

func build_barcode(instructions:String, length:int) -> String:
	#construct new barcode from instructions
	var newCode:String = ""
	while(newCode.length() < length):
		newCode += instructions
	
	#trim code
	newCode = newCode.substr(0, length)
	
	return newCode

func test_barcode(barcode:String,  testcode:String) -> bool:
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
	
	#_print("%s = %s : %s" %[testcode , barcode, result])
	return result
