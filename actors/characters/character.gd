class_name Character
extends CharacterBody3D
## Base class for all characters.


var _logger := GameLogger.new("Character")

# FIX: Temporary export weapons for debug purpose
@export var main_weapon_scene: PackedScene
@export var secondary_weapon_scene: PackedScene

# Basic nodes
@onready var collider: CollisionShape3D = get_node_or_null(^"Collider")
@onready var model: Node3D = get_node_or_null(^"Model")
@onready var rig: CharacterRig = get_node_or_null(^"Rig")

# Components
var health_component: HealthComponent:
    get:
        if not health_component:
            health_component = get_node_or_null(^"HealthComponent")
        
        return health_component

var combat_component: CombatComponent:
    get:
        if not combat_component:
            combat_component = get_node_or_null(^"CombatComponent")
        
        return combat_component

var equipment_component: EquipmentComponent:
    get:
        if not equipment_component:
            equipment_component = get_node_or_null(^"EquipmentComponent")
        
        return equipment_component


func _ready() -> void:
    _logger.name = name

    # FIX: Temporary workaround unless Equipment system implementation
    if equipment_component:
        if main_weapon_scene:
            var main_weapon = main_weapon_scene.instantiate() as Weapon
            if main_weapon:
                equipment_component.equip(main_weapon)
                main_weapon.arm()

        if secondary_weapon_scene:
            var secondary_weapon = secondary_weapon_scene.instantiate() as Weapon
            if secondary_weapon:
                equipment_component.equip(secondary_weapon, Equipment.Slot.LEFT_HAND)
                secondary_weapon.arm()
