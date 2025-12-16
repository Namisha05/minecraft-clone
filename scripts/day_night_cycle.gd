extends Timer

var time_of_day = 0.0
var day_duration = 5
var time_scale = 0.2

func _ready():
	start()

func _process(delta):
	time_of_day += delta * time_scale
	time_of_day = wrapf(time_of_day, 0.0, day_duration)
	update_lighting()
	update_display()

func update_lighting():
	var time = time_of_day / day_duration
	
	#adjusting light according to time of the day
	$"../DirectionalLight3D".rotation_degrees.x = (time)*360.0
	$"../DirectionalLight3D".light_energy = sin((time)*PI)
	
	#adjusting environment according to time of the day
	var env = $"../WorldEnvironment".environment
	env.fog_enabled = true
	env.fog_density = (1.0-sin(time*PI))*0.02
	env.ambient_light_color = Color(1,1,1) * max(sin(time*PI),0.1)

func update_display():
	#calculating hours from 0 to 5, mapping
	var hour = (time_of_day/ day_duration) * 24
	var minutes = (hour - floor(hour)) * 60
	$"../timeofday".text = "Time " + str(floor(hour)) + " : " + str(floor(minutes))
