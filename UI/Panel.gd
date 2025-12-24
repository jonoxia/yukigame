extends NinePatchRect

signal exchange_ended

var exchange_index = 0
var SpeechBalloonScene = preload("res://UI/SpeechBalloon.tscn")
var balloon_queue = [] 
var finished
var active
var text_resource = null


# Need to extend into multiple Panel subclasses. Some with one character, some with two.
# semi-randomly choose one to instantiate.
# Each one knows its own dimensions, so the camera knows how far to go (width of panel)
# and we know how many panels fit in a row before we gotta go to the next row or page.

# Called when the node enters the scene tree for the first time.
func _ready():
	self.exchange_index = 0
	self.finished = false
	self.active = true
	
func set_text_resource(text_resource):
	self.text_resource = text_resource
	
	# set pictures too?
	for xc_index in range(len(self.text_resource)):
		var mood = self.text_resource[xc_index]["Expression"]
		var speaker = self.text_resource[xc_index]["Name"]
		#if speaker == "Fudai":
		var img_name = "res://Portraits/sato_closeup_" + mood + ".png"
		$Sato.set_texture(load(img_name))
	
func continue_exchange():
	var new_balloon_parent_node
	if self.exchange_index < self.text_resource.size():
		self.active = true
		self.finished = false
		var tail_is_left
		var next_balloon = self.text_resource[self.exchange_index]
		if next_balloon["Position"] == "1":
			new_balloon_parent_node = $Position2DA
			tail_is_left = true
		else:
			new_balloon_parent_node = $Position2DB
			tail_is_left = false
		
		# All previous balloons float upward
		for balloon in self.balloon_queue:
			balloon.float_upward()
		var new_balloon = SpeechBalloonScene.instantiate()
		
		if next_balloon.has("Balloon"):
			new_balloon.set_style(next_balloon["Balloon"])
		
		# TODO is there a way to pass args to instance?
		new_balloon_parent_node.add_child(new_balloon)
		balloon_queue.append(new_balloon)
		
		new_balloon.connect("tween_finished", Callable(self, "on_tween_finished"))
	
		new_balloon.draw_speech_balloon(next_balloon["Text"],
						tail_is_left)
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
