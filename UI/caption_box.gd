extends ColorRect

func _ready():
	self.set_z_index(10)
	$RichTextLabel.add_theme_color_override("font_color", Color.BLACK)
	$RichTextLabel.push_color(Color.BLACK)
 
	$RichTextLabel.set_z_index(9)
	$RichTextLabel.visible = true
		
func set_message(msg_text):
	$RichTextLabel.add_text(msg_text)
