package cmd

import e "../err"
import "core:fmt"
import "core:strconv"
import "core:strings"

Flag_Value :: union {
	^bool,
	^int,
	^string,
	^f64,
}

Flag_Default_Value :: union {
	bool,
	int,
	string,
	f64,
}

Flag :: struct {
	name:                 string,
	shorthand:            string,
	usage:                string,
	value:                Flag_Value,
	default_value:        Flag_Default_Value,
	default_string_owned: bool,
	required:             bool,
	owned:                bool,
	is_help:              bool,
}

add_flag :: proc {
	add_flag_bool,
	add_flag_bool_p,
	add_flag_bool_var,
	add_flag_bool_var_p,
	add_flag_int,
	add_flag_int_p,
	add_flag_int_var,
	add_flag_int_var_p,
	add_flag_string,
	add_flag_string_p,
	add_flag_string_var,
	add_flag_string_var_p,
	add_flag_float,
	add_flag_float_p,
	add_flag_float_var,
	add_flag_float_var_p,
}

validate_def :: proc(cmd: ^Command, name: string, shorthand: string) -> e.Error {
	if len(name) == 0 do return e.new_error("Flag name cannot be empty", .InvalidFlag)
	if len(name) > MAX_COMMAND_NAME_LENGTH {
		return e.new_owned_error(
			fmt.aprintf(
				"Flag name '%s' exceeds maximum length of %d",
				name,
				MAX_COMMAND_NAME_LENGTH,
			),
			.InvalidFlag,
		)
	}
	if len(shorthand) > 1 {
		return e.new_owned_error(
			fmt.aprintf("Flag shorthand '%s' must be one character", shorthand),
			.InvalidFlag,
		)
	}

	for flag in cmd.flags {
		if flag.name == name {
			return e.new_owned_error(
				fmt.aprintf("Flag name '%s' already exists for this command", name),
				.InvalidFlag,
			)
		}
		if shorthand != "" && flag.shorthand == shorthand {
			return e.new_owned_error(
				fmt.aprintf("Flag shorthand '%s' already exists for this command", shorthand),
				.InvalidFlag,
			)
		}
	}

	return nil
}

add_default_help_flags :: proc(cmd: ^Command) -> e.Error {
	if cmd == nil do return e.new_error("Command is nil", .InvalidCommand)

	has_help_override := false
	for flag in cmd.flags {
		if flag.name == "help" || flag.shorthand == "h" {
			has_help_override = true
			break
		}
	}

	if !has_help_override {
		help_value := new(bool)
		if _, err := register_bool_flag(
			cmd,
			"help",
			"h",
			"show this help message",
			help_value,
			false,
			true,
			true,
		); err != nil {
			free(help_value)
			return err
		}
	}

	for sub in cmd.subcommands {
		if err := add_default_help_flags(sub); err != nil do return err
	}

	return nil
}

parse_flags :: proc(
	cmd: ^Command,
	args: []string,
) -> (
	positionals: [dynamic]string,
	help_requested: bool,
	err: e.Error,
) {
	i := 0
	for i < len(args) {
		arg := args[i]
		if arg == "--" {
			for rest in args[i + 1:] {
				append(&positionals, rest)
			}
			return positionals, help_requested, nil
		}

		if len(arg) > 2 && arg[:2] == "--" {
			name, raw_value, has_value := split_flag_value(arg[2:])
			flag := find_long_flag(cmd, name)
			if flag == nil {
				delete(positionals)
				return nil, false, e.new_owned_error(
					fmt.aprintf("Unknown flag: --%s", name),
					.InvalidFlag,
				)
			}

			if !flag_is_bool(flag) && !has_value {
				if i + 1 >= len(args) {
					delete(positionals)
					return nil, false, missing_flag_value(flag)
				}
				i += 1
				raw_value = args[i]
				has_value = true
			}
			if err = set_flag_value(flag, raw_value, has_value, &help_requested); err != nil {
				delete(positionals)
				return nil, false, err
			}
			i += 1
			continue
		}

		if len(arg) > 1 && arg[0] == '-' {
			group, raw_value, has_value := split_flag_value(arg[1:])
			for _, j in group {
				flag := find_shorthand_flag(cmd, group[j:j + 1])
				if flag == nil {
					delete(positionals)
					return nil, false, e.new_owned_error(
						fmt.aprintf("Unknown flag shorthand: -%s", group[j:j + 1]),
						.InvalidFlag,
					)
				}

				flag_value := raw_value
				flag_has_value := has_value && j + 1 == len(group)
				if !flag_is_bool(flag) {
					if has_value {
						flag_has_value = true
					} else if j + 1 < len(group) {
						flag_value = group[j + 1:]
						flag_has_value = true
					} else {
						if i + 1 >= len(args) {
							delete(positionals)
							return nil, false, missing_flag_value(flag)
						}
						i += 1
						flag_value = args[i]
						flag_has_value = true
					}
				}

				if err = set_flag_value(flag, flag_value, flag_has_value, &help_requested);
				   err != nil {
					delete(positionals)
					return nil, false, err
				}
				if !flag_is_bool(flag) do break
			}
			i += 1
			continue
		}

		append(&positionals, arg)
		i += 1
	}

	return positionals, help_requested, nil
}

split_flag_value :: proc(argument: string) -> (name: string, value: string, has_value: bool) {
	for character, i in argument {
		if character == '=' {
			return argument[:i], argument[i + 1:], true
		}
	}
	return argument, "", false
}

find_long_flag :: proc(cmd: ^Command, name: string) -> ^Flag {
	for i in 0 ..< len(cmd.flags) {
		if cmd.flags[i].name == name do return &cmd.flags[i]
	}
	return nil
}

find_shorthand_flag :: proc(cmd: ^Command, shorthand: string) -> ^Flag {
	for i in 0 ..< len(cmd.flags) {
		if cmd.flags[i].shorthand == shorthand do return &cmd.flags[i]
	}
	return nil
}

set_bool_flag :: proc(flag: ^Flag, value: bool, help_requested: ^bool) -> e.Error {
	if bool_value, ok := flag.value.(^bool); ok {
		bool_value^ = value
		if flag.is_help do help_requested^ = value
		return nil
	}
	return e.new_owned_error(
		fmt.aprintf("Flag --%s is not a boolean flag", flag.name),
		.InvalidFlag,
	)
}

flag_is_bool :: proc(flag: ^Flag) -> bool {
	_, ok := flag.value.(^bool)
	return ok
}

missing_flag_value :: proc(flag: ^Flag) -> e.Error {
	return e.new_owned_error(fmt.aprintf("Flag --%s requires a value", flag.name), .InvalidFlag)
}

set_flag_value :: proc(
	flag: ^Flag,
	raw_value: string,
	has_value: bool,
	help_requested: ^bool,
) -> e.Error {
	switch value in flag.value {
	case ^bool:
		bool_value := true
		if has_value {
			parsed, ok := parse_bool_value(raw_value)
			if !ok {
				return e.new_owned_error(
					fmt.aprintf("Invalid boolean value for --%s: %s", flag.name, raw_value),
					.InvalidFlag,
				)
			}
			bool_value = parsed
		}
		return set_bool_flag(flag, bool_value, help_requested)
	case ^int:
		parsed, ok := strconv.parse_int(raw_value)
		if !has_value || !ok {
			return e.new_owned_error(
				fmt.aprintf("Invalid integer value for --%s: %s", flag.name, raw_value),
				.InvalidFlag,
			)
		}
		value^ = parsed
	case ^string:
		if !has_value do return missing_flag_value(flag)
		if flag.owned {
			parsed, allocation_error := strings.clone(raw_value)
			if allocation_error != nil {
				return e.new_error("Unable to allocate string flag value", .InvalidArgument)
			}
			delete(value^)
			value^ = parsed
		} else {
			value^ = raw_value
		}
	case ^f64:
		parsed, ok := strconv.parse_f64(raw_value)
		if !has_value || !ok {
			return e.new_owned_error(
				fmt.aprintf("Invalid float value for --%s: %s", flag.name, raw_value),
				.InvalidFlag,
			)
		}
		value^ = parsed
	}
	return nil
}

print_flag_default :: proc(flag: Flag) {
	switch default in flag.default_value {
	case bool:
		if default do fmt.print(" (default true)")
	case int:
		if default != 0 do fmt.printf(" (default %d)", default)
	case string:
		if default != "" do fmt.printf(" (default %s)", default)
	case f64:
		if default != 0 do fmt.printf(" (default %g)", default)
	}
}

flag_name_width :: proc(flag: Flag) -> int {
	width := len(flag.name) + 2
	if flag.shorthand != "" do width += len(flag.shorthand) + 3
	return width
}

print_flag_name :: proc(flag: Flag) {
	fmt.printf("--%s", flag.name)
	if flag.shorthand != "" do fmt.printf(", -%s", flag.shorthand)
}
