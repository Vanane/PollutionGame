extends Object
## JSON parser and serializer, using type hints.
## 
## Classes that implement this serializer should have these functions :
## - _serialize(Self) -> Dictionary :[br]
##   - Returns a dictionary of all values that should be stringified[br]
## - static _deserialize(Dictionary) -> Self :[br]
##   - Takes a dictionary containing all the values returned by _serialize() (or we assume so).[br]
##   - Returns a new instance of this class using all of the parsable values.[br]
## assert(MyClass._deserialize(myObject._serialize()).equals(myObject)) should be True.[br]
class_name JSONUtils

const TYPEHINT = "_th_"
const NUMBER:String = "0123456789"
const DOT:String = "."
const STRING:String = "'\""
const WHITESPACE:String = "\r\n\t "
const NULL:String = "null"

var json:String
var cursor:int


static func parse_string(json:String) -> Variant:
	if not json:
		return null
	return JSONUtils.new().parse(json)


static func stringify(variable:Variant) -> String:
	var d:Dictionary
	if variable is Object:
		return JSON.stringify(_serialize(variable))
	else:
		var r:String
		var sep:String
		if variable is Dictionary:
			r = "{"
			for k in variable:
				var v = variable[k]
				r += '%s"%s":%s' % [sep, str(k), stringify(v)]
				sep = ","
			r += "}"
		elif variable is Array:
			r = "["
			for i in variable:
				r += "%s%s" % [sep, stringify(i)]
				sep = ","
			r += "]"
		else:
			r = JSON.stringify(variable)
		return r

## Default object serialization function.[br]
## Returns a dictionary containing the serialized values of all fields of a given object, which should be JSON-parsable, or parsed via the _deserialize function.[br]
## The special key [code]TYPEHINT[/code] contains the type of the object or GDScript class.[br]
## [br]
## To override this function, implement a function in the target class with this signature :[br]
## [code]static func _serialize(Self) -> Dictionary[/code]
static func _serialize(object:Object) -> Dictionary:
	var r:Dictionary = {}
	r[TYPEHINT] = ReflectionUtils.gd_typeof(object)
	if object.has_method("_serialize"):
		r.merge(object.get_script().call("_serialize", object), true)
	else :
		push_warning("Object '%s' of type '%s' doesn't implement '_serialize', using default '_serialize'." % [str(object), ReflectionUtils.gd_typeof(object)])
		for p in object.get_property_list():
			r[p["name"]] = JSONUtils.stringify(object.get(p["name"]))	
	return r


## Default object parsing function.[br]
## Returns an object which fields have been initialized with either the values contained in [code]attrs[/code], or their default value.[br]
## Uses the special key [code]TYPEHINT[/code] to instantiate the right object or GDScript class.[br]
## [br]
## To override this function, implement a function in the target class with this signature :[br]
## [code]static func _deserialize(Dictionary) -> Self[/code]
static func _deserialize(attrs:Dictionary) -> Object:
	var s:GDScript = ReflectionUtils.gd_get_script(attrs[TYPEHINT])
	if ReflectionUtils.gd_has_method(s, "_deserialize"):
		return s.call("_deserialize", attrs)
	else:
		push_warning("Type '%s' doesn't implement '_deserialize', using default '_deserialize'." % str(attrs[TYPEHINT]))		
		return ReflectionUtils.instantiate_class_with_attributes(attrs[TYPEHINT], attrs)


func parse(_json:String) -> Variant: ## Returns...Something. You should know what it returns.
	json = _json
	cursor = 0

	return parse_json()


func parse_json() -> Variant: ## Parses a json element (array, dictionary or literal) and returns it, leaving the head at the closing character.
	read_while(WHITESPACE)
	var r:Variant
	match(head()):
		"{":
			r = parse_dict()
		"[":
			r = parse_array()
		_:
			r = parse_literal()
	return r


func parse_dict() -> Variant: ## Parses the content of a dictionary and returns it, leaving the head at the closing }. If the dictionary has a '__type__' attribute, it will attempt to instantiate an object from said type and return it instead.
	read_while(WHITESPACE)
	if head() != "{":
		error("Not a dictionary (head=%s)" % head())
	var r:Dictionary = {}
	var stop:bool = false
	cursor += 1 # Skipping the opening {
	read_while(WHITESPACE)
	if head() == "}":
		stop = true
	while not stop:
		var n:String = parse_name()
		r[n] = null
		cursor += 1 # Skipping the closing character of the name, normally " or '.
		read_until(":")
		cursor += 1 # Skipping ":"
		r[n] = parse_json()
		cursor += 1 # Skipping the closing character of the parsed value. Normally should land on , or }
		read_while(WHITESPACE)
		if eof():
			stop = true
			break
		if head() == ",":
			cursor += 1 # Skipping the ','.
			read_while(WHITESPACE)
		if head() == "}":
			# If we land on a '}', we should stop. Skipping the '}'.
			stop = true

	if r.has(TYPEHINT): # if TYPEHINT, then it's an object
		return _deserialize(r)
	return r


func parse_array() -> Array: ## Parses the content of an array and returns it, leaving the head at the closing ].
	read_while(WHITESPACE)
	if head() != "[":
		error("Not an array (head=%s)" % head())
	var r:Array = []
	var stop:bool = false
	cursor += 1 # Skipping the opening {
	while not stop:
		var n:Variant = parse_json()
		r.append(n)
		cursor += 1 # Skipping the closing character of the literal.
		read_while(WHITESPACE)
		if head() == ",":
			cursor += 1
			read_while(WHITESPACE)
		if head() == "]":
			stop = true
	return r


func parse_literal() -> Variant: ## Reads either a string (parse_name) or a float/an int (parse_number), leaving the head at the closing character. Ints are considered floats.
	read_while(WHITESPACE)
	if (NUMBER + DOT).contains(head()):
		return parse_number()
	elif STRING.contains(head()):
		return parse_name()
	elif NULL.contains(head()):
		return parse_null()
	error("Not a literal (head=%s)" % head())
	return null


func parse_name() -> String: ## Reads a name between ' or " and returns it, leaving the head at the closing ' or ".
	read_while(WHITESPACE)
	if not STRING.contains(head()):
		error("Not a name (head=%s)" % head())
	var idx:int = json.find(head(), cursor + 1)
	var r:String = json.substr(cursor + 1, idx - 1 - cursor)
	cursor = idx
	return r


func parse_null() -> Variant: ## Reads a case-insensitive "null" keyword and returns null, leavint the head at the closing 'l'.
	read_while(WHITESPACE)
	if not NULL.contains(json.substr(cursor, len(NULL)).to_lower()):
		error("Not a null value (head=%s)" % head())
	cursor += len(NULL) - 1
	return null


func parse_number() -> Variant: ## Reads a number token with format checking handled by Godot and returns it, leaving the head at the last digit read. It will return an int if the token is composed only of digits, or a float if it contains a dot.
	read_while(WHITESPACE)
	var r:String
	if not (NUMBER + DOT).contains(head()):
		error("Not a float (head=%s)" % head())
	r = read_while(NUMBER + DOT)
	cursor -= 1 # read_while() will read one too many characters to find the end of the float literal, we're rollbacking on it
	return float(r) if r.contains(DOT) else int(r)


#region Datatype-specific parsers
static func parse_color(json:String) -> Color: ## Parses a tuple of 4 floats (R, G, B, A) into a color. 
	var f:Array = (json.lstrip("(").rstrip(")").split(",") as Array).map(func(s):return float(s.strip_edges(true, true)))
	if f != [0.0, 0.0, 0.0, 0.0]:
		return Color(f[0], f[1], f[2], f[3])
	return Color(0, 0, 0, 0)
#endregion

func read_while(chars:String): ## Reads the json string until it encounters a char that's not given, leaving the cursor on the first nonmatching char.
## This function is called in many places, because JSON allows for whiteplaces literally anywhere.
	var b:int = cursor
	var r:String
	while not eof() and chars.contains(head()):
		cursor += 1
		
	return json.substr(b, cursor - b)


func read_until(chars:String): ## Reads the json string until it encounters one of the given chars, leaving the cursor on the first matching char.
	var b:int = cursor
	while not eof() and not chars.contains(head()):
		cursor += 1
	return json.substr(b, cursor - b)


func head() -> String:
	return json[cursor]


func eof() -> bool:
	return cursor >= json.length()


func peek_eof() -> bool:
	return cursor + 1 >= json.length()


func peek(ignore:String = "") -> String:
	return json[cursor + 1]


func peek_ignore(ignore:String) -> String:
	var c:int = cursor
	while ignore.contains(json[c+1]):
		c += 1
	return json[c+1]


func error(msg:String):
	printerr(msg)
	printerr("(head=%s, cursor=%s)" % [head(), cursor])
	printerr(json.substr(max(0, cursor - 100), min(json.length(), cursor + 100)).replace("\n", ""))
