extends Node
class_name SceneRouter

const ROUTES: Dictionary[StringName, String] = {
	&"main": "res://scenes/main/Main.tscn",
	&"game": "res://scenes/game/GameWorld.tscn",
	&"game_over": "res://scenes/ui/GameOverScreen.tscn",
	&"victory": "res://scenes/ui/VictoryScreen.tscn",
}

func goto(route: StringName) -> Error:
	if not ROUTES.has(route):
		push_error("SceneRouter: unknown route '%s'" % String(route))
		return ERR_DOES_NOT_EXIST

	if route == &"game":
		_reset_run_state()

	return get_tree().change_scene_to_file(ROUTES[route])

func _reset_run_state() -> void:
	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	if game_state != null:
		game_state.reset_run()

	var economy: Economy = get_node_or_null("/root/EconomySingleton") as Economy
	if economy != null:
		economy.reset()
