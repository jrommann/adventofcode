extends Control

@export_file("*Data*.txt") var dataFile:String
@export var max_btn_presses:int = 3

enum Operation
{
	Append,
	Multiply,
	Divide,
	Replace,
	Octal,
	Backspace,
}

#region -> support class
class Op extends RefCounted:
	var type:Operation = Operation.Append
	var btn:String
	var value1:String
	var value2:String
	
	func _init(new_btn:String):
		self.btn = new_btn
		
		if btn.contains("oct"):
			type = Operation.Octal
		elif btn.contains("bksp"):
			type = Operation.Backspace
		elif btn[1] == "*":
			type = Operation.Multiply
			value1 = btn.substr(2, btn.length()-3)
		elif btn[1] == "/":
			type = Operation.Divide
			value1 = btn.substr(2, btn.length()-3)
		elif btn.contains(">"):
			type = Operation.Replace
			var split:PackedStringArray = btn.split("->")
			value1 = split[0].trim_prefix("[")
			value2 = split[1].trim_suffix("]")
		else:
			value1 = btn.trim_prefix("[").trim_suffix("]")
	
	func exec(input:String) -> String:
		match type:
			Operation.Append:
				input += value1
			Operation.Multiply:
				input = str(int(input) * int(value1))
			Operation.Divide:
				input = str(floori(float(input) / float(value1)))
			Operation.Replace:
				input = input.replace(value1, value2)
			Operation.Octal:
				input = String.num_int64(int(input), 8)
			Operation.Backspace:
				if input.length() > 0:
					input = input.erase(input.length()-1)
					if input.length() == 0:
						input = "0"
		
		return input
#endregion

var btns:Dictionary[String, Op] = {}
var operations:Array[String] = []
var output:Dictionary[int, String] = {}

func _ready() -> void:
	var text:String = FileAccess.get_file_as_string(dataFile)
	
	_print("Buttons")
	_print("-------------")
	_read_btns(text)
	_print("")
	_print("-------------")
	
	_print("")
	
	_print("Pressing Btns")
	_print("-------------")
	#operations = 
	_allCombos(btns.keys(), max_btn_presses)
	#for o in operations:
		#_execute(o)
	
	var keys = output.keys()
	keys.sort()
	var total:int = 0
	
	for k in keys:
		#_print("%s = %s" % [k, output[k]])
		total += k
	
	_print("-------------")
	_print("TOTAL: %s" % total)
	
func _read_btns(text:String) -> void:
	var entries := text.split(" ")
	for e in entries:
		var b := e.strip_edges()
		
		if b.is_empty():
			continue
		
		_print(b, " ")
		btns[b] = Op.new(b)

	
func _allCombos(keys:Array[String], keyPress:int) -> Array[String]:
	#var combos:Array[String] = []
	var current: Array[String] = [""]
		
	for length in range(1, keyPress + 1):
		var next: Array[String] = []
		for prefix in current:
			for l in keys:
				next.append(prefix + " " + l)
		#combos.append_array(next)
		current = next
		for cmd in current:
			_execute(cmd)
	
	return []#combos

func _execute(cmds:String) -> void:
	var split := cmds.split(" ")
	var out:String = "0"
	for s in split:
		var b = s.strip_edges()
		if b.is_empty():
			continue
		
		if btns.has(b):
			var t := btns[b].exec(out)
			if t.length() < 5:
				out = t
		else:
			_print(b + " not found")
	
	var n:int = int(out)
	if not output.has(n):
		output[n] = cmds

func _print(msg:Variant, join:String = "\n") -> void:
	%TextEdit.text += msg + join
	print(msg)
