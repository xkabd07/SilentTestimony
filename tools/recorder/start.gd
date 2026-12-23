extends SceneTree
# This file is outside both exports. Only the local movie capture command
# supplies a token and a matching external writer. Play the exported scene.
func _initialize():
	if not Engine.is_movie_writer_hint() or not "--showcase" in OS.get_cmdline_user_args() or OS.get_environment("ST_MOVIE_TOKEN").length()!=32:
		push_error("This launcher is only for a local film run.")
		quit(2)
		return
	var base=get_script().resource_path.get_base_dir()
	var descriptor=base.path_join("stream.gdextension")
	var status=GDExtensionManager.load_extension(descriptor)
	if status!=GDExtensionManager.LOAD_STATUS_OK:
		push_error("MovieWriter registration failed %s"%status)
		quit(3)
		return
	var res=change_scene_to_file(ProjectSettings.get_setting("application/run/main_scene"))
	if res!=OK:
		push_error("Unable to open game's main scene")
		quit(4)

