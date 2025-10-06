extends Node3D

@onready var grab_system: Node3D = $"../GrabSystem"

func _ready():
	grab_system.item_picked.connect(_on_item_picked)
	grab_system.item_dropped.connect(_on_item_dropped)

func _on_item_picked(itemID: int):
	print("Grabbedd item with ID: %d" % itemID)

func _on_item_dropped():
	print("Item Grabbed")
	
	
	
