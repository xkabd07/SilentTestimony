extends SceneTree
# Run from source with the same Godot version as the release templates.
func _initialize():
	var folder=ProjectSettings.globalize_path("res://../release/授权/Godot")
	DirAccess.make_dir_recursive_absolute(folder)
	var target=FileAccess.open(folder.path_join("GODOT_LICENSE.txt"),FileAccess.WRITE)
	if target==null:quit(1);return
	var revision=Engine.get_version_info().string
	target.store_string("Godot Engine "+revision+"\n\n"+Engine.get_license_text()+"\n")
	target.close()
	var third=FileAccess.open(folder.path_join("THIRD_PARTY.txt"),FileAccess.WRITE)
	if third==null:quit(1);return
	third.store_string("Godot Engine "+revision+"\nCopyright notices\n\n")
	var notices=Engine.get_copyright_info()
	for notice in notices:
		third.store_string(notice.name+"\n")
		for part in notice.parts:
			third.store_string("Files\n  "+"\n  ".join(part.files)+"\nCopyright\n  "+"\n  ".join(part.copyright)+"\nLicense  "+part.license+"\n")
		third.store_string("\n")
	var licenses=Engine.get_license_info()
	for title in licenses:
		third.store_string("\n"+title+"\n\n"+licenses[title]+"\n")
	third.close()
	print("GODOT NOTICES ",revision," ",notices.size()," ",licenses.size()," ",folder)
	quit(0)
