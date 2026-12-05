extends Node

var checkpoint = null
var show_tip = false

func _ready():
	var music = AudioStreamPlayer.new()
	music.stream = preload("res://music.mp3")
	music.volume_db = -12
	add_child(music)
	music.play()
