@tool
extends Control

@export var numbers: Array[Texture2D]
@export var display_container: HBoxContainer
@export var number_of_digits: int = 3
@export var show_leading_zeros: bool = false
@export var value: int = 0
@export_tool_button("Animate !","Tween") var animate_func = Callable(self, "animate")

enum AnimationStyle {
	EQUAL_CHANGE, ## Animate all digits at the same time at the same speed
	TARGETTED_CHANGE, ## Animate all digits at the same time but with a delay between each digit
	COUNTER_CHANGE, ## Animate all digit but i.e the tens digit will only change when the units digit has completed 10 turn
	INSTANT_CHANGE ## Change all digits from old value (every digit) to new value (every digit) instantly (1 step) (i.e from 453 to 936 by switching from 4 -> 9 etc...)
}

func _ready() -> void:
	_build()

func _build() -> void:
	for i in range(number_of_digits):
		var digit_container = VBoxContainer.new()
		var digit = TextureRect.new()
		var after_digit = TextureRect.new()
		digit.name = "CurrentDigit"
		after_digit.name = "AfterDigit"
		digit_container.add_child(digit)
		digit_container.add_child(after_digit)
		digit_container.name = str(i)
		display_container.add_child(digit_container)

func _cleanup() -> void:
	for child in display_container.get_children():
		child.queue_free()

## Update the displayed value for 1 digit
func _animate_number_one_step(modified_digit: int, current_value: int, new_value: int, speed: float) -> void:
	var digit_container = display_container.get_child(modified_digit)
	var current_digit = digit_container.get_node("CurrentDigit") as TextureRect
	var after_digit = digit_container.get_node("AfterDigit") as TextureRect

	current_digit.texture = numbers[current_value]
	after_digit.texture = numbers[new_value]

	var tween = create_tween()
	tween.tween_property(current_digit, "rect_position:y", -current_digit.rect_size.y, speed)
	tween.tween_property(after_digit, "rect_position:y", 0, speed)


## Animate the change of all digit to fit the new value
func animate(new_value: int, speed: float = 0.5, style: AnimationStyle = AnimationStyle.EQUAL_CHANGE) -> void:
	var current_digits: Array[int] = _get_digits(value)
	var new_digits: Array[int] = _get_digits(new_value)
	
	match style:
		AnimationStyle.EQUAL_CHANGE:
			for i in range(number_of_digits):
				_animate_number_one_step(i, current_digits[i], new_digits[i], speed)
		
		AnimationStyle.TARGETTED_CHANGE:
			for i in range(number_of_digits):
				await get_tree().create_timer(speed * i).timeout
				_animate_number_one_step(i, current_digits[i], new_digits[i], speed)
		
		AnimationStyle.COUNTER_CHANGE:
			var tweens: Array[Tween] = []
			for i in range(number_of_digits):
				var digit_container = display_container.get_child(i)
				var current_digit = digit_container.get_node("CurrentDigit") as TextureRect
				var after_digit = digit_container.get_node("AfterDigit") as TextureRect
				
				var cycles: int = (new_digits[i] - current_digits[i]) % 10
				var tween = create_tween()
				tween.set_parallel(true)
				
				for cycle in range(cycles):
					var digit_val: int = (current_digits[i] + cycle) % 10
					var next_digit_val: int = (digit_val + 1) % 10
					tween.tween_callback(func(): current_digit.texture = numbers[digit_val])
					tween.tween_callback(func(): after_digit.texture = numbers[next_digit_val])
					tween.tween_property(current_digit, "rect_position:y", -current_digit.rect_size.y, speed / cycles)
					tween.tween_property(after_digit, "rect_position:y", 0, speed / cycles)
				tweens.append(tween)
		
		AnimationStyle.INSTANT_CHANGE:
			for i in range(number_of_digits):
				var digit_container = display_container.get_child(i)
				var current_digit = digit_container.get_node("CurrentDigit") as TextureRect
				current_digit.texture = numbers[new_digits[i]]
	
	value = new_value


func _get_digits(num: int) -> Array[int]:
	var digits: Array[int] = []
	var temp: int = num
	for i in range(number_of_digits):
		digits.append(temp % 10)
		temp /= 10
	digits.reverse()
	if show_leading_zeros and digits[0] == 0:
		digits[0] = 0
	return digits
