extends Node2D
class_name HeroWeapon

var owner_hero: Hero
var weapon_holder: WeaponHolder
var weapon_data: WeaponData

func setup(hero: Hero, holder: WeaponHolder, data: WeaponData) -> void:
	owner_hero = hero
	weapon_holder = holder
	weapon_data = data

func perform_attack(_direction: Vector2) -> float:
	return 0.0
