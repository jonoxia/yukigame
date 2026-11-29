extends Node

@export var max_spoons: int = 4
@export var spoons: int = max_spoons: set = set_spoons

var last_convo_key = "FudaiConvoData"

var yuki_stats_dict = {}

signal no_spoons
signal spoons_changed
signal max_spoons_changed

func set_spoons(value):
	spoons = value
	emit_signal("spoons_changed", spoons)
	if spoons <= 0:
		emit_signal("no_spoons")
		
func set_max_spoons(value):
	max_spoons = value
	emit_signal("max_spoons_changed", max_spoons)
	
func _ready():
	self.spoons = self.max_spoons
	
func get_current_convo_key():
	print("Returning last convo key " + self.last_convo_key)
	return self.last_convo_key
	
func set_convo_key(key):
	print("Setting last convo key to " + key)
	self.last_convo_key = key

func get_yuki_stat(stat_name):
	if stat_name in yuki_stats_dict:
		return self.yuki_stats_dict[stat_name]
	else:
		return 0

func mod_yuki_stat(stat_name, diff):
	if stat_name in yuki_stats_dict:
		self.yuki_stats_dict[stat_name] += diff
	else:
		self.yuki_stats_dict[stat_name] = diff
