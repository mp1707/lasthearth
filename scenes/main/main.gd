extends Node

func _ready() -> void:
	if has_node("/root/SceneRouterSingleton"):
		var router: SceneRouter = get_node("/root/SceneRouterSingleton")
		router.call_deferred("goto", &"game")
	else:
		push_error("SceneRouterSingleton Autoload fehlt.")
