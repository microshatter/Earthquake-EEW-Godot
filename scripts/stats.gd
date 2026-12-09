extends VBoxContainer

@onready var eqcard = preload("res://scenes/eqcard.tscn")
var max_list = 100

func add_history(intensity, mode: int, location: String, datetime: String, magnitude: float, depth: float, source: String, offset: int = 0, id: String = ""):
	if intensity == null:
		intensity = -1
	var found = false
	datetime = datetime.replace("/", "-")
	if len(id) > 0:
		for i in $HBox/eqHistory/ScrollContainer/eqlist.get_children():
			if i.id == id:
				found = true
				if mode == 0:
					i.set_Shindo(intensity)
				else:
					i.set_Intensity(intensity)
				i.location = location
				i.datetime = datetime
				i.magnitude = magnitude
				i.depth = depth
				i.source = source.to_upper()
				i.datetime_offset_hr = offset
				break
	if not found:
		var eqcard_inst = eqcard.instantiate()
		if mode == 0:
			eqcard_inst.set_Shindo(intensity)
		else:
			eqcard_inst.set_Intensity(intensity)
		eqcard_inst.id = id
		eqcard_inst.location = location
		eqcard_inst.datetime = datetime
		eqcard_inst.magnitude = magnitude
		eqcard_inst.depth = depth
		eqcard_inst.source = source.to_upper()
		eqcard_inst.datetime_offset_hr = offset
		$HBox/eqHistory/ScrollContainer/eqlist.add_child(eqcard_inst)
		sort_children()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

func sort_children():
	var children = $HBox/eqHistory/ScrollContainer/eqlist.get_children()
	children.sort_custom(
		func(a, b): 
			var unix_a = Utils.to_unix_utc(a.datetime, a.datetime_offset_hr)
			var unix_b = Utils.to_unix_utc(b.datetime, b.datetime_offset_hr)
			return unix_a > unix_b
	)
	for i in range(children.size()):
		$HBox/eqHistory/ScrollContainer/eqlist.move_child(children[i], i)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	custom_maximum_size = get_window().size
	sort_children()
	var child_count = $HBox/eqHistory/ScrollContainer/eqlist.get_child_count()
	if child_count > max_list:
		for i in range(child_count - 1, max_list, -1):
			var child = $HBox/eqHistory/ScrollContainer/eqlist.get_child(i)
			child.queue_free()
	
# %07.3f
