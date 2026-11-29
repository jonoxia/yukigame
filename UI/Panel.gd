extends NinePatchRect

signal exchange_ended

var exchange_index = 0
var SpeechBalloonScene = preload("res://UI/SpeechBalloon.tscn")
var CaptionBoxScene = preload("res://UI/CaptionBox.tscn")
var balloon_queue = []  # Move to be owned by panel
var finished
var active
var text_resource = null
var caption = null

var font = preload("res://Fonts/Takadung-pge5O.otf")

# Called when the node enters the scene tree for the first time.
func _ready():
	self.exchange_index = 0
	self.finished = false
	self.active = true

func set_panel_description(panel_desc):
	# panel_desc is dictionary. It must have:
	#   "dialog": an array of strings.
	#     Each string is like:
	#     Speaker, mood: dialog text"
	#      or
	#     Speaker, mood (style): dialog text"
	#  "background": a filename
	#  "zoom" (optional): factor to multiply by
	
	self.text_resource = []
	var unique_charas = []
	for line: String in panel_desc["dialog"]:
		var parts = line.split(":") # Currently assumes no second ":" exists
		var header = parts[0]
		var body = parts[1]
		var chara_and_mood = ""
		var balloon_style = null
		if "(" in header:
			chara_and_mood = header.split("(")[0]
			balloon_style = header.split("(")[1].replace(")", "")
		else:
			chara_and_mood = header
		if len(unique_charas) == 0 or unique_charas[-1] != chara_and_mood:
			unique_charas.append(chara_and_mood)
		var parsed_speech_data = {
			"Name": chara_and_mood.split(",")[0],
			"Expression": chara_and_mood.split(",")[1],
			"Text": body
		}
		if balloon_style != null:
			parsed_speech_data["Balloon"] = balloon_style
		self.text_resource.append(parsed_speech_data)

	# Next is setting graphics resource:
	# Whenever a character has a new mood there must be a new panel.
	# Unique charas must be same length as number of Sprite2Ds in my children
	var character_index = 0
	for child: Node in self.get_children():
		if child is Sprite2D:
			var char_img = unique_charas[character_index].to_lower().replace(", ", "_") + ".jpg"
			# print an error if the path doesn't exist
			var portrait_path = "res://Player/FacialExpressions/" + char_img
			if not ResourceLoader.exists(portrait_path):
				print("Can't load portrait " + portrait_path)
			else:
				child.texture = load("res://Player/FacialExpressions/" + char_img)
			# Decide whether they should be facing left or right.
			# If not provided, the default is for char 1 (on the right) to face left
			# and char 2 (on the left) to face right.
			# yuki's portraits face left while the other ones face right (this is probably
			# a mistake).
			var desired_facing = "l"
			var flip_it = false
			if "facing" in panel_desc:
				desired_facing = panel_desc["facing"][character_index]
			else:
				if child.name == "Character1":
					desired_facing = "l"
				else:
					desired_facing = "r"
			if "yuki" in char_img:
				flip_it = not (desired_facing == "l")
			else:
				flip_it = not (desired_facing == "r")
			child.flip_h = flip_it

			print("Child node name is ", child.name)
			child.scale = Vector2(0.2, 0.2)
			if "zoom" in panel_desc:
				child.scale *= panel_desc["zoom"]

			character_index += 1

	var background = self.get_node("TextureRect")
	# some backgrounds include: "bubbles_screentone.jpg", "burst_screentone.jpg", "grainy_screentone.jpg", "hearts_screentone.jpg", "sakura_screentone.jpg",

	# Panel description may provide background:
	if "background" in panel_desc and panel_desc["background"] != "":
		var filename = panel_desc["background"]
		if not ResourceLoader.exists("res://Backgrounds/" + filename):
			print("Can't load background " + filename)
		else:
			print("Loading background " + filename)
			background.texture = load("res://Backgrounds/" + filename)
			background.size = Vector2(500, 500)
			#background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			#background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
			# TODO: get the size from the .tscn being instantiated?
	# Or set dynamically based on number of charas, amount of text, etc.

	if "stat_mod" in panel_desc:
		# now this panel has an "execution effect"... at what point do we consider the
		# panel "executed"?
		var stat_mod = panel_desc["stat_mod"]
		var message_txt = ""
		for stat_name in stat_mod:
			message_txt += "Your " + stat_name + " increased by " + str(stat_mod[stat_name]) + ". "
			PlayerStats.mod_yuki_stat( stat_name, stat_mod[stat_name])
		print(message_txt)
		# create a caption showing stat change (TODO: maybe give this a place at the end of the
		# dialog sequence in this panel?)

		self.caption = CaptionBoxScene.instantiate()
		self.add_child(self.caption)
		self.caption.set_message( message_txt)
		self.caption.set_position(Vector2(0, 0))
		

	
func continue_exchange():
	if self.exchange_index < self.text_resource.size():
		self.active = true
		self.finished = false
		var next_balloon_data = self.text_resource[self.exchange_index]
		var balloon_candidates = []
		for child: Node in self.get_children():
			if child is Polygon2D:
				balloon_candidates.push_back(child)
		#var balloon_index = int(next_balloon_data["Position"])
		var new_balloon = balloon_candidates[ self.exchange_index ]
		
		# All previous balloons float upward
		#for balloon in self.balloon_queue:
		#	balloon.float_upward()
		#var new_balloon = SpeechBalloonScene.instantiate()
		
		if next_balloon_data.has("Balloon"):
			new_balloon.set_style(next_balloon_data["Balloon"])
		
		# TODO is there a way to pass args to instance?
		#$SpeechBalloonGroup.add_child(new_balloon)
		#new_balloon_parent_node.add_child(new_balloon)
		balloon_queue.append(new_balloon)
		
		new_balloon.connect("tween_finished", Callable(self, "on_tween_finished"))
	
		new_balloon.draw_speech_balloon(next_balloon_data["Text"])
		# TODO: Move all previous balloons in the ballon_queue
		# upward, and delete any ones that scroll off screen
		self.exchange_index += 1
		
	else:
		self.active = false
		self.finished = true
		self.exchange_ended.emit() # signal to the main conversation object
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if self.active:
		if Input.is_action_just_pressed("ui_accept"):
			if self.finished:
				self.continue_exchange()
			else:
				if len(self.balloon_queue) > 0:
					var active_balloon = balloon_queue[-1]
					active_balloon.skip_to_end()
				
				self.finished = true
