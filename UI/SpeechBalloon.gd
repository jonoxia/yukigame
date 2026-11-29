extends Polygon2D

signal tween_finished

var tail_tip_relative = null

var times_floated_up = 0
var inner_width
var inner_height
var ellipse_a
var ellipse_b
var text_tween = null
var polygon_points = []

# Global style settings for speech balloons:
var tail_fatness = 28
var font = preload("res://Fonts/Takadung-pge5O.otf")
var margin = 20
var style = "normal"
var BALLOON_LINE_THICKNESS = 4

func _ready():
	self.tail_tip_relative =  $TailTip.position

func parellipse(a, b, t):
	# Ellipse in parametric: x = a cos(t)   y = b sin(t)  as t goes 0 to 2pi
	return Vector2(a * cos(t), b * sin(t))
	
func set_style(new_style):
	self.style = new_style

func calc_balloon_polygon():
	if self.style == "normal":
		calc_normal_balloon_polygon()
	elif self.style == "Thought":
		calc_thought_cloud_polygon()
	
func calc_normal_balloon_polygon():
	var poly_data = PackedVector2Array()
	var poly_coordinates
	
	var angle_param = 0 # will go up to 2pi
	var angle_step = PI/16
	var ellipse_vector = null

	var tl = Vector2(0, 0)
	var tr = Vector2(inner_width, 0)
	var bl = Vector2(0,  inner_height)
	var br = Vector2(inner_width, inner_height)
	var tail_base = Vector2(inner_width/2, inner_height)
	
	# pseudocode:
	# start at br +  a cos(t) b sin(t)  with t = 0
	# step angle param from 0 to pi/4, at each step adding br + a cos(t) b sin(t)
	ellipse_vector = parellipse(ellipse_a, ellipse_b, angle_param)
	poly_data.append(br + ellipse_vector)
	for x in range(8):
		angle_param += angle_step
		ellipse_vector = parellipse(ellipse_a, ellipse_b, angle_param)
		poly_data.append(br + ellipse_vector)
	#  then keep angle the same and replace br with tail base right
	poly_data.append(tail_base + Vector2(tail_fatness/2, 0) + ellipse_vector)
	# then add tail tip and tail base left
	poly_data.append(self.tail_tip_relative) # tail tip
	poly_data.append(tail_base + Vector2(-tail_fatness/2, 0) + ellipse_vector)
	# then go over to bl plus vector
	poly_data.append(bl + ellipse_vector)
	# then step t from pi/4 to pi/2, at each step adding bl plus vector
	for x in range(8):
		angle_param += angle_step
		ellipse_vector = parellipse(ellipse_a, ellipse_b, angle_param)
		poly_data.append(bl + ellipse_vector)
	# then keep vector the same and replace bl with tl
	poly_data.append(tl + ellipse_vector)
	# then step t from pi/2 to 3pi/4, at each step adding tl plus vector
	for x in range(8):
		angle_param += angle_step
		ellipse_vector = parellipse(ellipse_a, ellipse_b, angle_param)
		poly_data.append(tl + ellipse_vector)
	# then keep vector the same and replace tl with tr
	poly_data.append(tr + ellipse_vector)
	# then step t from 3pi/4 to 2pi, at each step adding tr plus vector
	for x in range(8):
		angle_param += angle_step
		ellipse_vector = parellipse(ellipse_a, ellipse_b, angle_param)
		poly_data.append(tr + ellipse_vector)
	# it automatically closes up
	#print(poly_data)
	#poly_data = [tl, tr, br, bl]
	#poly_coordinates = [[0, 0], [tail_base_1, -80], [left_corneroid_x, -80], [left_corneroid_x, -160],
	#					[left_corneroid_x + width, -160], [left_corneroid_x + width, -80], [tail_base_1 + 20, -80]]
	#$RichText.set_position(Vector2(tl.x - ellipse_a/2, tl.y)) #tip.x - 100, tip.y - 160))

	#for subarray in poly_coordinates:
	#	poly_data.append(Vector2(subarray[0], subarray[1]))
	self.set_polygon(poly_data)
	poly_data.append(poly_data[0]) # Repeat last point to close it up
	self.polygon_points = poly_data
	
func _add_circle(bubble_center, radius):
	var bubble = Polygon2D.new()
	var bubble_data = PackedVector2Array()
	var bubble_angle = 0
	for cycle in range(16):
		var bubble_pt = bubble_center + parellipse(radius, radius, bubble_angle)
		bubble_data.append(bubble_pt)
		bubble_angle += PI/8
	bubble_data.append(bubble_data[0])
	bubble.set_polygon(bubble_data)
	# Isn't there an easier way to make a circle?
	self.add_child(bubble)
	
func calc_thought_cloud_polygon():
	# Thought cloud is a ring of circles, with one big borderless white ellipse in
	# the center to cover up the inward side of the strokes of those circles.
	var poly_data = PackedVector2Array()
	
	var total_width = inner_width + 2*ellipse_a
	var total_height = inner_height + 2*ellipse_b
		
	var center = Vector2(inner_width/2, inner_height/2 )
		
	var cycle_angle = 0
	var lump_size = 32 # Is diameter # Randomize lump_size??
	# https://en.wikipedia.org/wiki/Perimeter_of_an_ellipse
	# There is no closed-form formula for the perimeter of an ellipse? it's the sum
	# of an infinite series
	# uh but we could approximate it as somewhere between 2pi * short axis and
	# 2pi * long axis....
	var approx_perimeter = (PI * total_width + PI * total_height)/2
	var lump_number = ceil(approx_perimeter / lump_size) + 2
	var average_lump_angle = 2*PI/lump_number
	while true:
		# generate a random angle of approx 2*PI/lump_number, but not exactly
		# r times the angle in radians gives the arc length of circle at the outer edge of the
		# pie slice. We can pythagoras from center to epicycle_center to find R, and that should
		# be approximately the same on an ellipse for small enough angles.
		# we can use that outer edge arc length to make an epicycle and advance the cycle_angle
		# by that much.
		var epicycle_start = center + parellipse(total_width/2, total_height/2, cycle_angle)
		# randomize: average lump angle + or - 40%
		var random_size_factor = randf_range(-0.4, 0.4)
		var random_angle = (1 + random_size_factor) * average_lump_angle
		var epicycle_end = center + parellipse(total_width/2, total_height/2,
											   cycle_angle + random_angle)
		# A nice looking thought cloud isn't a series of semicircular lumps. It's slightly
		# smoother than that. Each lump protrudes less than a full semicircle. To achieve this,
		# move the centers of the epicycles inward slightly and increase the radii slightly.
		# The bigger the epicycle, the more it should move inward.
		var lump_diameter = 1.2 * (epicycle_end - epicycle_start).length()
		# Move epicycle center inward a tiny bit on some of the largest
		var epicycle_distance = 0.95 - ( max(random_size_factor, 0 )/4 )
		var epicycle_center = center + epicycle_distance * parellipse(total_width/2, total_height/2,
												  cycle_angle + random_angle/2)


		self._add_circle(epicycle_center, lump_diameter/2)
		poly_data.append(epicycle_center)
		cycle_angle += random_angle
		if cycle_angle > 2*PI:
			break
	
	$RichText.set_position(Vector2(0, 0)) #tip.x - 100, tip.y - 160))
	$RichText.set_z_index(10)
	self.set_polygon(poly_data)
	self.set_z_index(9)
	poly_data.append(poly_data[0])
	self.polygon_points = poly_data
	
	# Add the bubble trail:
	var tail_base = center + Vector2(0, inner_height/2 )
	var trail_direction = self.tail_tip_relative - tail_base
	for i in range(3):
		var ratio = 0.3 + i*0.2
		var radius = 15 - i*3
		var bubble_center = tail_base + trail_direction * ratio
		self._add_circle(bubble_center, radius)
	
func _draw():
	# We draw the outline (black) before filling the polygon in order to cover
	# up all the black border djank in the interior of thought clouds with white
	for node in self.get_children():
		if node is Polygon2D:
			draw_polyline(node.get_polygon(), Color.BLACK, BALLOON_LINE_THICKNESS)
	self.draw_polyline(self.polygon_points, Color.BLACK, BALLOON_LINE_THICKNESS)
	self.draw_polygon(self.get_polygon(), [Color.WHITE])
	# TODO this makes the border look a little thin when its


func draw_speech_balloon(text):
	var richtext

	var max_width
	# len(text) is in units of characters, but max_width is in units of pixels
	# These ratios are font-size-dependent though.
	if len(text) < 20:
		max_width = 120
	elif len(text) < 60:
		max_width = 150
	elif len(text) < 100:
		max_width = 180
	else:
		max_width = 210
	
	#self.set_position(tip_pos.position)
	#tip = tip_pos.position
	richtext = $RichText
	richtext.add_theme_font_override("normal_font", font)
	self.visible = true
	richtext.visible = true
	richtext.text = text
	richtext.size.x = max_width
	richtext.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	
	print("Richtext get line count is ")
	print(richtext.get_line_count())
	print("Richtext get content height is ", richtext.get_content_height())
	var total_height_needed = richtext.get_content_height() + 2 * margin
	# There is a bug(?) here where sometimes the text dispalyed in-game is
	# wrapped to 1 more line than what get_line_count() says. The height of
	# the bubble is correct for the get_line_count() number of lines, but since
	# it wraps to one extra line, it goes into the bottom margin and looks bad.
	# Unsure how to diagnose or fix this.
	
	richtext.visible_ratio = 0
	
	print("Richtext get content width is ", richtext.get_content_width())
	
	self.inner_height = total_height_needed * 0.4
	self.ellipse_b = total_height_needed * 0.3
	# Seems that get_content_height is wrong sometimes - it says a 1-line balloon
	# and a 3-line balloon are both 2 lines and 46 pixels height... ???
	var total_width_needed = richtext.get_content_width() + 2 * margin
	self.inner_width = total_width_needed * 0.4
	self.ellipse_a = total_width_needed * 0.3
	print("Inner width is ", self.inner_width)
	print("Inner height is ", self.inner_height)
	print("ellipse A is ", self.ellipse_a)
	print("ellipse B is ", self.ellipse_b)
	print(self.inner_width + self.ellipse_a*2, " should equal ",richtext.get_content_width(), " plus 40 margin" )
	print(self.inner_height +  self.ellipse_b*2, " should equal ",richtext.get_content_height(), " plus 40 margin" )
	#if (total_height_needed > tail_tip_point.y - top_left_point.y):
	#	self.position = self.position + Vector2(0, -50)
	#	tail_tip_point = tail_tip_point + Vector2(0, 50)
	richtext.size = Vector2(richtext.get_content_width(), richtext.get_content_height())
	
	self.calc_balloon_polygon()
	
	# Move the rich text label up in here
	richtext.set_position(Vector2(margin-self.ellipse_a, margin-self.ellipse_b))
	
	#richtext.set_size(Vector2(self.inner_width + self.ellipse_a, self.inner_height + self.ellipse_b))
	
	
	var text_tween = self.create_tween()
	text_tween.tween_property(richtext, "visible_ratio", 1, 2)
	text_tween.tween_callback(self._on_Text_tween_completed)
	self.text_tween = text_tween
	
func float_upward():
	# TODO what do we do if this gets called again while
	# we're alraedy floating upward? (that can happen)
	# In that case, probably disappearing immediately is
	# our best bet.
	#var oldpos = Vector2(self.position.x, self.position.y)
	#var newpos = Vector2(self.position.x, self.position.y - 100)
	#$FloatUpTween.interpolate_property(
	#	self, "position", oldpos, newpos, 0.5
	#)
	var oldpos = self.times_floated_up * 100
	var newpos = (self.times_floated_up + 1)* 100
	var tween = self.create_tween()
	#tween_property($Sprite, "modulate", Color.RED, 1)
	tween.tween_method(self.calc_balloon_polygon, oldpos, newpos, 0.5)
	#tween.tween_method(look_at.bind(Vector3.UP), Vector3(-1, 0, -1), Vector3(1, 0, -1), 1) # The look_at() method takes up vector as second argument.
	tween.tween_callback(self._on_Float_tween_completed)

	#$FloatUpTween.interpolate_method(
	#	self, "calc_balloon_polygon", oldpos, newpos, 0.5
	#)
	#$FloatUpTween.start()
	self.times_floated_up += 1
	
func _on_Text_tween_completed():
	# i cant directly set finished=true here
	# I need to emit a signal that my parent can listen for
	emit_signal("tween_finished")
	
func _on_Float_tween_completed():
	if self.times_floated_up > 1:
		self.set_visible(false)

func skip_to_end():
	# TODO re-implement
	if self.text_tween != null:
		if self.text_tween.is_valid() and self.text_tween.is_running():
			self.text_tween.custom_step(5)
			$RichText.visible_ratio= 1
	
	#$TextTween.stop_all()
	#$RichText.percent_visible = 1
