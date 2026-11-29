package cmd

import e "../err"
import "core:strings"

add_flag_string :: proc(
	cmd: ^Command,
	name: string,
	default_value: string,
	usage: string,
) -> (
	value: ^string,
	err: e.Error,
) {
	allocated_value := new(string)
	value, err = register_string_flag(cmd, name, "", usage, allocated_value, default_value, true)
	if err != nil do free(allocated_value)
	return
}

add_flag_string_p :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	default_value: string,
	usage: string,
) -> (
	value: ^string,
	err: e.Error,
) {
	allocated_value := new(string)
	value, err = register_string_flag(
		cmd,
		name,
		shorthand,
		usage,
		allocated_value,
		default_value,
		true,
	)
	if err != nil do free(allocated_value)
	return
}

add_flag_string_var :: proc(
	cmd: ^Command,
	value: ^string,
	name: string,
	default_value: string,
	usage: string,
) -> e.Error {
	_, err := register_string_flag(cmd, name, "", usage, value, default_value, false)
	return err
}

add_flag_string_var_p :: proc(
	cmd: ^Command,
	value: ^string,
	name: string,
	shorthand: string,
	default_value: string,
	usage: string,
) -> e.Error {
	_, err := register_string_flag(cmd, name, shorthand, usage, value, default_value, false)
	return err
}

register_string_flag :: proc(
	cmd: ^Command,
	name: string,
	shorthand: string,
	usage: string,
	value: ^string,
	default_value: string,
	owned: bool,
) -> (
	result: ^string,
	err: e.Error,
) {
	if cmd == nil do return nil, e.new_error("Command is nil", .InvalidCommand)
	if value == nil do return nil, e.new_error("String flag value pointer is nil", .InvalidFlag)
	if validation_error := validate_def(cmd, name, shorthand); validation_error != nil do return nil, validation_error

	default_copy, allocation_error := strings.clone(default_value)
	if allocation_error != nil do return nil, e.new_error("Unable to allocate string flag default", .InvalidArgument)

	if owned {
		current_copy, clone_allocation_error := strings.clone(default_value)
		if clone_allocation_error != nil {
			delete(default_copy)
			return nil, e.new_error("Unable to allocate string flag value", .InvalidArgument)
		}
		value^ = current_copy
	} else {
		value^ = default_value
	}

	append(
		&cmd.flags,
		Flag {
			name = name,
			shorthand = shorthand,
			usage = usage,
			value = value,
			default_value = default_copy,
			default_string_owned = true,
			owned = owned,
		},
	)
	return value, nil
}
