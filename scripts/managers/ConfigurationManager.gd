'''
Manages the game's custom settings.
'''
extends Node3D

class_name ConfigurationManager


static var params:Dictionary  = {
		"controls": {
			"mouse": {
				"sensitivity":0.005
			},
			"gamepad":{
				"joystick":{
					"left":{
						"sensitivity":1
					}
				}
			}
		}
	}


static func get_param(_name:String):
	var t = ConfigurationManager.params
	for sub in _name.split('.'):
		t = t[sub]
	return t
