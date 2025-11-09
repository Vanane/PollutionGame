extends Label
class_name CompletableLabel

@export
var base_text:String # Text with 

func complete_text(_text:Dictionary):
		self.set_text(self.base_text.format(_text))
