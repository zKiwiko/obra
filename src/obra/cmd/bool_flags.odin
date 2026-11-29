package cmd

import e "../err"

add_flag_bool :: proc(
	cmd: ^Command,
	name: string,
	default_value: bool,
	usage: string,
) -> (
	value: ^bool,
	err: e.Error,
) {
	allocated_value := new(bool)
	allocated_value^ = default_value
	value, err = register_bool_flag(
		cmd,
		name,
		"",
		usage,
		allocated_value,
		default_value,
		true,
		false,
	)
	if err != nil do free(allocated_value)
	return
}

add_flag_bool_p :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	default_value: bool,
	usage: string,
) -> (
	value: ^bool,
	err: e.Error,
) {
	allocated_value := new(bool)
	allocated_value^ = default_value
	value, err = register_bool_flag(
		cmd,
		name,
		shorthand,
		usage,
		allocated_value,
		default_value,
		true,
		false,
	)
	if err != nil do free(allocated_value)
	return
}

add_flag_bool_var :: proc(
	cmd: ^Command,
	value: ^bool,
	name: string,
	default_value: bool,
	usage: string,
) -> e.Error {
	_, err := register_bool_flag(cmd, name, "", usage, value, default_value, false, false)
	return err
}

add_flag_bool_var_p :: proc(
	cmd: ^Command,
	value: ^bool,
	name: string,
	shorthand: string,
	default_value: bool,
	usage: string,
) -> e.Error {
	_, err := register_bool_flag(cmd, name, shorthand, usage, value, default_value, false, false)
	return err
}

register_bool_flag :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	usage: string,
	value: ^bool,
	default_value: bool,
	owned: bool,
	is_help: bool,
) -> (
	result: ^bool,
	err: e.Error,
) {
	if cmd == nil do return nil, e.new_error("Command is nil", .InvalidCommand)
	if value == nil do return nil, e.new_error("Bool flag value pointer is nil", .InvalidFlag)
	if validation_error := validate_def(cmd, name, shorthand); validation_error != nil do return nil, validation_error

	value^ = default_value
	append(
		&cmd.flags,
		Flag {
			name = name,
			shorthand = shorthand,
			usage = usage,
			value = value,
			default_value = default_value,
			owned = owned,
			is_help = is_help,
		},
	)
	return value, nil
}

parse_bool_value :: proc(value: string) -> (bool, bool) {
	switch value {
	case "1", "t", "T", "TRUE", "true", "True":
		return true, true
	case "0", "f", "F", "FALSE", "false", "False":
		return false, true
	}
	return false, false
}
