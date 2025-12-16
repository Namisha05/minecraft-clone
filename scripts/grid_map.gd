extends GridMap

var damaged_blocks = {}
@onready var breakparticle = $"../Break_particles"

func damage_block(world_coordinate):
	var map_coordinate = local_to_map(world_coordinate)
	var block_type = get_cell_item(map_coordinate)
	if block_type == null:
		return
	if block_type in damaged_blocks:
		damaged_blocks[block_type] += 1
		if damaged_blocks[block_type] == 2:
			$"../Player".add_blocks(block_type)
			destroy_block(world_coordinate)
			damaged_blocks.erase(block_type)
			#play break sound
			$"../break_sound".play()
			#display particles
			breakparticle.global_transform.origin = world_coordinate
			breakparticle.emitting = true
		else:
			#play hit sound
			$"../hit_sound".play()
	if block_type not in damaged_blocks:
		damaged_blocks[block_type] = 1
		#play hit sound
		$"../hit_sound".play()

func destroy_block(world_coordinate):
	var map_coordinate = local_to_map(world_coordinate)
	set_cell_item(map_coordinate, -1)

func place_block(world_coordinate, block_index):
	var map_coordinate = local_to_map(world_coordinate)
	set_cell_item(map_coordinate, block_index)
