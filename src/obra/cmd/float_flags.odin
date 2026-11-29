package cmd

import e "../err"

add_flag_float :: proc(
	cmd: ^Command,
	name: string,
	default_value: f64,
	usage: string,
) -> (
	value: ^f64,
	err: e.Error,
) {
	allocated_value := new(f64)
	value, err = register_float_flag(cmd, name, "", usage, allocated_value, default_value, true)
	if err != nil do free(allocated_value)
	return
}

add_flag_float_p :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	default_value: f64,
	usage: string,
) -> (
	value: ^f64,
	err: e.Error,
) {
	allocated_value := new(f64)
	value, err = register_float_flag(cmd, name, shorthand, usage, allocated_value, default_value, true)
	if err != nil do free(allocated_value)
	return
}

add_flag_float_var :: proc(
	cmd: ^Command,
	value: ^f64,
	name: string,
	default_value: f64,
	usage: string,
) -> e.Error {
	_, err := register_float_flag(cmd, name, "", usage, value, default_value, false)
	return err
}

add_flag_float_var_p :: proc(
	cmd: ^Command,
	value: ^f64,
	name: string,
	shorthand: string,
	default_value: f64,
	usage: string,
) -> e.Error {
	_, err := register_float_flag(cmd, name, shorthand, usage, value, default_value, false)
	return err
}

register_float_flag :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	usage: string,
	value: ^f64,
	default_value: f64,
	owned: bool,
) -> (
	result: ^f64,
	err: e.Error,
) {
	if cmd == nil do return nil, e.new_error("Command is nil", .InvalidCommand)
	if value == nil do return nil, e.new_error("Float flag value pointer is nil", .InvalidFlag)
	if validation_error := validate_def(cmd, name, shorthand); validation_error != nil do return nil, validation_error

	value^ = default_value
	append(&cmd.flags, Flag{
		name = name,
		shorthand = shorthand,
		usage = usage,
		value = value,
		default_value = default_value,
		owned = owned,
	})
	return value, nil
}
