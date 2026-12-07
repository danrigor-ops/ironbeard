extends RefCounted
const Ledger = preload("res://progression/run_ledger.gd")
var file: String
var recovered := false
var issue := ""

func _init(path := "user://ironbeard_checkpoint.json") -> void:
	file = path

func _payload(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	var stream := FileAccess.open(path,FileAccess.READ)
	if stream == null or stream.get_length() > 8192:
		return null
	var json := JSON.new()
	return json.data if json.parse(stream.get_as_text()) == OK else null

func _read(path: String) -> Dictionary:
	var value: Variant = _payload(path)
	return value if Ledger.valid(value) else {}

func _future_version(path: String) -> bool:
	var payload: Variant = _payload(path)
	if not payload is Dictionary:
		return false
	var version: Variant = payload.get("version")
	return typeof(version) in [TYPE_INT, TYPE_FLOAT] and version > Ledger.VERSION

func load_checkpoint() -> Dictionary:
	recovered = false
	issue = ""
	if _future_version(file):
		issue = "Checkpoint is from a newer build. Existing data was retained."
		return {}
	var data := _read(file)
	if not data.is_empty():
		return data
	data = _read(file+".previous")
	if not data.is_empty():
		recovered = true
		issue = "Recovered the previous checkpoint."
	elif FileAccess.file_exists(file) or FileAccess.file_exists(file+".previous"):
		issue = "No readable checkpoint. Existing data was retained."
	return data

func save_checkpoint(data: Dictionary) -> bool:
	if _future_version(file):
		issue = "Checkpoint is from a newer build. Existing data was retained."
		return false
	if not Ledger.valid(data):
		issue = "Invalid checkpoint was not saved."
		return false
	var stage := file+".new"
	if not _write_checked(stage,data):
		return false
	var prior := _read(file)
	if not prior.is_empty():
		var backup_stage := file+".previous.new"
		if not _write_checked(backup_stage,prior) or not _rename(backup_stage,file+".previous"):
			return false
	elif (FileAccess.file_exists(file) or FileAccess.file_exists(file+".previous")) and _read(file+".previous").is_empty():
		# Refuse to overwrite an unreadable legacy or newer save on an automatic checkpoint.
		issue = "Unknown checkpoint format. Existing data was retained."
		return false
	if not _rename(stage,file):
		return false
	issue = ""
	return true

func _write_checked(path: String, data: Dictionary) -> bool:
	var stream := FileAccess.open(path,FileAccess.WRITE)
	if stream == null:
		issue = "Checkpoint could not be written."
		return false
	stream.store_string(JSON.stringify(data))
	stream.flush()
	var ok := stream.get_error() == OK
	stream.close()
	if not ok or _read(path).is_empty():
		issue = "Staged checkpoint could not be read back."
		return false
	return true

func _rename(from: String, to: String) -> bool:
	var ok := DirAccess.rename_absolute(ProjectSettings.globalize_path(from),ProjectSettings.globalize_path(to)) == OK
	if not ok:
		issue = "Checkpoint could not be replaced; the previous file was kept."
	return ok
