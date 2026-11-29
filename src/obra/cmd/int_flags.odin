package cmd

import e "../err"

add_flag_int :: proc(
	cmd: ^Command,
	name: string,
	default_value: int,
	usage: string,
) -> (
	value: ^int,
	err: e.Error,
) {
	allocated_value := new(int)
	value, err = register_int_flag(cmd, name, "", usage, allocated_value, default_value, true)
	if err != nil do free(allocated_value)
	return
}

add_flag_int_p :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	default_value: int,
	usage: string,
) -> (
	value: ^int,
	err: e.Error,
) {
	allocated_value := new(int)
	value, err = register_int_flag(cmd, name, shorthand, usage, allocated_value, default_value, true)
	if err != nil do free(allocated_value)
	return
}

add_flag_int_var :: proc(
	cmd: ^Command,
	value: ^int,
	name: string,
	default_value: int,
	usage: string,
) -> e.Error {
	_, err := register_int_flag(cmd, name, "", usage, value, default_value, false)
	return err
}

add_flag_int_var_p :: proc(
	cmd: ^Command,
	value: ^int,
	name: string,
	shorthand: string,
	default_value: int,
	usage: string,
) -> e.Error {
	_, err := register_int_flag(cmd, name, shorthand, usage, value, default_value, false)
	return err
}

register_int_flag :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	usage: string,
	value: ^int,
	default_value: int,
	owned: bool,
) -> (
	result: ^int,
	err: e.Error,
) {
	if cmd == nil do return nil, e.new_error("Command is nil", .InvalidCommand)
	if value == nil do return nil, e.new_error("Int flag value pointer is nil", .InvalidFlag)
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
