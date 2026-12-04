extends Control

func _ready():
	%InfoButton.pressed.connect(open_info)
	%CloseButton.pressed.connect(close_info)
	%SecretButton.pressed.connect(reveal_secret)

func open_info():
	$VBoxContainer.hide()
	$InfoPanel.show()

func close_info():
	$InfoPanel.hide()
	$VBoxContainer.show()
	
func reveal_secret():
	%SecretButton.hide()
	%SecretText.show()
