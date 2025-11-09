extends Object
class_name NodeUtils


static var processModeCache:Dictionary[int, Node.ProcessMode]

static func disable(node:Node):
	if node.process_mode == Node.PROCESS_MODE_DISABLED:
		push_warning("Node %s already disabled, skipping" % node.get_instance_id())
		return
	node.hide()
	processModeCache[node.get_instance_id()] = node.process_mode
	node.process_mode = Node.PROCESS_MODE_DISABLED


static func enable(node:Node):
	node.process_mode = processModeCache.get(node.get_instance_id(), Node.PROCESS_MODE_INHERIT)
	node.show()


static func globalize(node:Node, tree:SceneTree):
	localize(node, tree.root)


static func localize(node:Node, parent:Node):
	node.reparent(parent, true)
