class_name GameLogger extends RefCounted


var name: String


func _init(logger_name: String) -> void:
    name = logger_name


func print(msg: String) -> void:
    print("[%s] %s" % [name, msg])


func error(msg: String) -> void:
    push_error("[%s] %s" % [name, msg])


func warning(msg: String) -> void:
    push_warning("[%s] %s" % [name, msg])
