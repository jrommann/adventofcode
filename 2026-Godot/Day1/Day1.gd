extends Control

@export var dataFilePath:String = "res://Day1/Day1-Puzzle1-Data.txt"
@export var sampleDataFilePath:String = "res://Day1/Day1-Puzzle1-Sample-Data.txt"

class Entry:
	var id:int = 0
	var count:int = 0

func _ready() -> void:
	
	#read text file and split on newline
	var text:String = FileAccess.get_file_as_string(dataFilePath)
	
	var numbers:PackedStringArray = text.split("\n")
	
	#init vars
	var entries:Dictionary[int, Entry] = {}
	var entry1:Entry = Entry.new()
	var entry2:Entry = Entry.new()
	var entry3:Entry = Entry.new()
	
	#count the entries
	for n in numbers:
		if n.is_empty():
			continue
		
		var i:int = int(n)
		if not entries.has(i):
			entries[i] = Entry.new()
			entries[i].id = i
			
		entries[i].count += 1
	
	#get first highest count
	for k in entries:
		if entries[k].count > entry1.count:
			entry1 = entries[k]
	
	#region - find the 3 highest ids by count
	#remove id from list and get second higest count
	entries.erase(entry1.id)
	for k in entries:
		if entries[k].count > entry2.count:
			entry2 = entries[k]
	
	#remove id from list and get third higest count
	entries.erase(entry2.id)
	for k in entries:
		if entries[k].count > entry3.count:
			entry3 = entries[k]
	
	#remove the entry from the list
	entries.erase(entry3.id)
	
	#print the ids multiplied together
	print(entry1.id * entry2.id * entry3.id)
	#endregion
	
	#region -> find the three lowest ids by count
	#get first lowest count
	for k in entries:
		if entries[k].count < entry1.count:
			entry1 = entries[k]
	
	#remove id from list and get second lowest count
	entries.erase(entry1.id)
	for k in entries:
		if entries[k].count < entry2.count:
			entry2 = entries[k]
	
	#remove id from list and get third lowest count
	entries.erase(entry2.id)
	for k in entries:
		if entries[k].count < entry3.count:
			entry3 = entries[k]
	
	#print the ids multiplied together
	print(entry1.id * entry2.id * entry3.id)
	#endregion
