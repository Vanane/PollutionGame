extends Object
class_name ReflectionUtils


static func gd_has_method(script:GDScript, method:String) -> bool:
	return script.get_script_method_list().find_custom(func(x): return x["name"] == method)


static func gd_get_script(name:String) -> GDScript:
	return ResourceLoader.load(gd_get_class(name)["path"], "", ResourceLoader.CACHE_MODE_REUSE)


static func gd_get_class(name:String) -> Dictionary:
	var classes:Array = ProjectSettings.get_global_class_list()
	var found:int = classes.find_custom(func(x): return x["class"] == name)
	if found == -1 :
		printerr("Extension class '%s' not found." % name)
		return {}
	return classes[found]


static func instantiate_class(typeName:String) -> Variant:
	var extClass:Dictionary = gd_get_class(typeName)
	if not extClass.has("path"):
		printerr("Can't instantiate class '%s'." % typeName)
		return null

	print("Instantiating type '%'" % typeName)
	var classRes:GDScript = ResourceLoader.load(extClass["path"], "", ResourceLoader.CACHE_MODE_REUSE)
	return classRes.new()


static func instantiate_class_with_attributes(typeName:String, attributes:Dictionary) -> Variant:
	print("Instantiating type '%s' with attributes keys (%s) and values (%s)" % [typeName, ", ".join(attributes.keys()), ", ".join(attributes.values())])
	var o:Object = instantiate_class(typeName)
	for p in o.get_property_list():
		if attributes.has(p['name']):
			# print("Setting property '%s' to '%s' on object of type '%s'" % [p['name'], attributes[p['name']], typeName])
			o.set(p['name'], attributes[p['name']])
	return o


static func gd_typeof(object:Object) -> String:
	return object.get_script().get_global_name()
