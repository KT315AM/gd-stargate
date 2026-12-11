class_name Character
extends CharacterBody3D
## Base class for all characters.


enum CharacterState
{
    Idle,
    Combat,
    Interaction,
}


var _logger := GameLogger.new("Character")


@export var info: CharacterInfo

var state: CharacterState = CharacterState.Idle

# Basic nodes
@onready var collider: CollisionShape3D = get_node_or_null(^"Collider")
@onready var model: Node3D = get_node_or_null(^"Model")
@onready var rig: CharacterRig = get_node_or_null(^"Rig")
@onready var name_label: WorldLabel = get_node_or_null(^"NameLabel")

# Components
var aim_component: AimComponent:
    get:
        if not aim_component:
            aim_component = get_node_or_null(^"%AimComponent")
        
        return aim_component

var health_component: HealthComponent:
    get:
        if not health_component:
            health_component = get_node_or_null(^"%HealthComponent")
        
        return health_component

var combat_component: CombatComponent:
    get:
        if not combat_component:
            combat_component = get_node_or_null(^"%CombatComponent")
        
        return combat_component

var equipment_component: EquipmentComponent:
    get:
        if not equipment_component:
            equipment_component = get_node_or_null(^"%EquipmentComponent")
        
        return equipment_component


func _ready() -> void:
    _logger.name = name

    if info:
        if equipment_component:
            equipment_component.equip_set_from_scenes(info.equipment_set)
        
        if name_label:
            name_label.text = info.display_name
