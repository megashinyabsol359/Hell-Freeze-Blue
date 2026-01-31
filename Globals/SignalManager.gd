extends Node

# This script handles all the signal in the project.
# it's a singleton (autoload) that only emits signals.
# It allows one node to react to a global event in the game or an event 
# triggered by a node that’s very far from it in the node tree. 
# And that without having to connect the two nodes directly.


signal hp_changed(new_hp)
signal player_die
signal ammo_changed
signal weapon_changed
signal enemy_killed
signal show_end_screen
signal load_next_level
