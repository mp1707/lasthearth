extends Node
class_name SceneRouter

const ROUTES: Dictionary[StringName, String] = {
	&"main": "res://scenes/main/Main.tscn",
	&"game": "res://scenes/game/GameWorld.tscn",
	&"game_over": "res://scenes/ui/GameOverScreen.tscn",
}

func goto(route: StringName) -> Error:
	if not ROUTES.has(route):
		push_error("SceneRouter: unknown route '%s'" % String(route))
		return ERR_DOES_NOT_EXIST

	return get_tree().change_scene_to_file(ROUTES[route])
