@tool
extends OmniLight3D
class_name CandleLight

@export var noise : FastNoiseLite
@export var flicker_speed : float = 1.0
@export var base_energy : float = 1.0
@export var flicker_intensity : float = 0.5

var time : float = 0.0

func _ready() -> void:
	if not noise:
		noise = FastNoiseLite.new()
		noise.seed = randi()
		noise.frequency = 0.1

func _process(delta: float) -> void:
	time += delta * flicker_speed * 100.0
	var noise_val = noise.get_noise_1d(time)
	# noise.get_noise_1d returns -1 to 1, we map it to [base - intensity, base + intensity]
	light_energy = base_energy + (noise_val * flicker_intensity)
