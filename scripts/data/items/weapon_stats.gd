class_name WeaponStats
extends ItemStats

## Base damage
@export var damage: float = 10.0

## Damage type
@export var damage_type := DamageInfo.Type.KINETIC

## Attack speed, attacks per second
@export var attack_rate: float = 1.0
@export var max_distance: float = 1000.0

## Deviation from aim, degrees
@export var spread: float = 0.5
