extends CharacterBody3D

const SPEED = 8.0
const JUMP_VELOCITY = 12

var sensitivity = 0.005
var gravity = 24.0

#brick is 0, diamond is 1,dirt is 2, grass is 3
var inventory = {0: 0, 1: 0, 2: 0, 3: 0}

var available_blocks = []
var selected_block_index = 0
var block_type = 0 

func _ready():
	#Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass

#how to update if we allow adding labels
func update_inventory():
	for i in inventory.keys():
		if i == 0: #brick
			$CanvasLayer/Brick.text = "Brick: " + str(inventory[i])
		if i == 1: #diamond
			$CanvasLayer/Diamond.text = "Diamond: " + str(inventory[i])
		if i == 2: #dirt
			$CanvasLayer/Dirt.text = "Dirt: " + str(inventory[i])
		if i == 3: #grass
			$CanvasLayer/Grass.text = "Grass: " + str(inventory[i])

func update_selected_label():
	if len(available_blocks) == 0:
		$CanvasLayer/Selected.text = "Selected: None"
		return
		
	var block_index = available_blocks[selected_block_index]
	if block_index == 0:
		$CanvasLayer/Selected.text = "Selected: Brick"
	if block_index == 1:
		$CanvasLayer/Selected.text = "Selected: Diamond"
	if block_index == 2:
		$CanvasLayer/Selected.text = "Selected: Dirt"
	if block_index == 3:
		$CanvasLayer/Selected.text = "Selected: Grass"
	

func update_available_blocks():
	available_blocks.clear()
	for i in inventory.keys():
		if inventory[i] > 0:
			available_blocks.append(i)
	if available_blocks.is_empty():
		selected_block_index = 0
	else:
		selected_block_index = clamp(selected_block_index, 0, available_blocks.size() - 1)
	update_selected_label()

func has_block(block_index):
	if block_index in inventory.keys():
		if inventory[block_index] > 0:
			return true
	return false

func add_blocks(block_index):
	if block_index in inventory.keys():
		inventory[block_index] += 1
	else:
		inventory[block_index] = 1
	update_inventory()
	update_available_blocks()

#implement wraparound in both
func next_block():
	if available_blocks.is_empty():
		return
	selected_block_index = wrapi(selected_block_index + 1, 0, len(available_blocks))
	update_selected_label()

func prev_block():
	if available_blocks.is_empty():
		return
	selected_block_index = wrapi(selected_block_index - 1, 0, len(available_blocks))
	update_selected_label()

func _input(event):
	if event.is_action_pressed("next_block"):
		next_block()
	if event.is_action_pressed("prev_block"):
		prev_block()
	if event.is_action_pressed("craft"):
		craft_recipe()

func _unhandled_input(event):
	if event is InputEventMouseMotion:
		rotation.y = rotation.y - event.relative.x * sensitivity
		$Camera3D.rotation.x = $Camera3D.rotation.x - event.relative.y * sensitivity
		$Camera3D.rotation.x = clamp($Camera3D.rotation.x, deg_to_rad(-70), deg_to_rad(80))

func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir = Input.get_vector("left", "right", "forward", "back")
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)

	if Input.is_action_just_pressed("remove_block"):
		if $Camera3D/RayCast3D.is_colliding():
			# First check what we're colliding with. ONLY GridMap has this method:
			if $Camera3D/RayCast3D.get_collider().has_method("destroy_block"):
				var collision_point = $Camera3D/RayCast3D.get_collision_point()
				var collision_normal = $Camera3D/RayCast3D.get_collision_normal()
				$Camera3D/RayCast3D.get_collider().damage_block(collision_point - collision_normal)

	if Input.is_action_just_pressed("place_block"):
		if $Camera3D/RayCast3D.is_colliding():
			# First check what we're colliding with. ONLY GridMap has this method:
			if $Camera3D/RayCast3D.get_collider().has_method("place_block"):
				if not available_blocks.is_empty():
					var collision_point = $Camera3D/RayCast3D.get_collision_point()
					var collision_normal = $Camera3D/RayCast3D.get_collision_normal()
					block_type = available_blocks[selected_block_index]
					if has_block(block_type):
						$Camera3D/RayCast3D.get_collider().place_block(collision_point + collision_normal, block_type)
						inventory[block_type] -= 1
					update_available_blocks()
					update_inventory()
	move_and_slide()

#crafting section

const RECIPES = {
	# 3 Grass -> 2 Diamond
	"Wood Planks": {"ingredients": {3: 3}, "result": 1, "count": 2},
	# 2 Brick -> 4 Grass
	"Stick": {"ingredients": {0: 2}, "result": 3, "count": 4}
}

var selected_recipe_index = 0
var recipe_names = ["Wood Planks", "Stick"]

func can_be_crafted(recipe_index):
	var recipe_name = recipe_names[recipe_index]
	var recipe_incredients = RECIPES[recipe_name]["ingredients"]
	for i in recipe_incredients.keys():
		if inventory[i] < recipe_incredients[i]:
			return false
	return true

func craft_recipe():
	var recipe_name = recipe_names[selected_recipe_index]
	var recipe_incredients = RECIPES[recipe_name]["ingredients"]
	if can_be_crafted(selected_recipe_index):
		for i in recipe_incredients.keys():
			inventory[i] -= recipe_incredients[i]
			inventory[RECIPES[recipe_name]["result"]] = RECIPES[recipe_name]["count"]
	#update all UI
	update_selected_label()
	update_inventory()

func update_recipe_display():
	for i in len(recipe_names):
		if i == 0:
			if can_be_crafted(i):
				$CanvasLayer/Recipe1.text = recipe_names[i] + "Yes"
			else:
				$CanvasLayer/Recipe1.text = recipe_names[i] + "No"
		if i == 1:
			if can_be_crafted(i):
				$CanvasLayer/Recipe2.text = recipe_names[i] + "Yes"
			else:
				$CanvasLayer/Recipe2.text = recipe_names[i] + "No"
