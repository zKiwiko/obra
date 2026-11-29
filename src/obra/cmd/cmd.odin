package cmd

import e "../err"
import "core:fmt"

// Cobra clone YAY

MAX_COMMAND_NAME_LENGTH :: 16

Command :: struct {
	// Command usage string, should be formatted like: "kargs [options] <command> [<args>]"
	use:            string,
	aliases:        []string,
	short:          string,
	long:           string,
	parent:         ^Command,
	flags:          [dynamic]Flag,
	subcommands:    [dynamic]^Command,
	// Functions
	run:            proc(cmd: ^Command, args: []string) -> e.Error,
	args_validator: proc(cmd: ^Command, args: []string) -> e.Error,
}

// Destroys the *contents* of cmd, but does NOT free the cmd pointer.
destroy_command :: proc(cmd: ^Command) {
	if cmd == nil do return

	for flag in cmd.flags {
		switch v in flag.value {
		case ^bool:
			if flag.owned do free(flag.value.(^bool))
		case ^int:
			if flag.owned do free(flag.value.(^int))
		case ^string:
			if flag.owned {
				delete(v^)
				free(v)
			}
			if flag.default_string_owned {
				default_value, ok := flag.default_value.(string)
				if ok do delete(default_value)
			}
		case ^f64:
			if flag.owned do free(v)
		}
	}

	delete(cmd.flags)

	for sub in cmd.subcommands {
		destroy_command(sub)
		free(sub)
	}
	delete(cmd.subcommands)
}

// For heap-allocated roots: destroy + free.
free_command :: proc(cmd: ^Command) {
	if cmd == nil do return

	destroy_command(cmd)
	free(cmd)
}

// Create a new root command
new_rootcommand :: proc(
	use: string,
	short: string,
	long: string,
	run: proc(cmd: ^Command, args: []string) -> e.Error,
) -> Command {
	cmd := Command{}
	cmd.use = use
	cmd.short = short
	cmd.long = long
	cmd.run = run
	return cmd
}

// Add a subcommand to a parent command
new_subcommand_from_params :: proc(
	parent: ^Command,
	use: string,
	short: string,
	long: string,
	run: proc(cmd: ^Command, args: []string) -> e.Error,
) -> (
	subcmd: ^Command,
	err: e.Error,
) {
	name := name_from_use(use)
	if len(name) > MAX_COMMAND_NAME_LENGTH {
		return nil, e.new_owned_error(
			fmt.aprintf(
				"Command name exceeds the %d-character limit: %s",
				MAX_COMMAND_NAME_LENGTH,
				name,
			),
			.InvalidCommand,
		)
	}

	subcmd = new(Command)
	subcmd.parent = parent
	subcmd.use = use
	subcmd.short = short
	subcmd.long = long
	subcmd.run = run

	append(&parent.subcommands, subcmd)
	return subcmd, nil
}

new_subcommand_from_struct :: proc(
	parent: ^Command,
	subcmd: ^Command,
) -> (
	added: ^Command,
	err: e.Error,
) {
	name := name_from_use(subcmd.use)
	if len(name) > MAX_COMMAND_NAME_LENGTH {
		return nil, e.new_owned_error(
			fmt.aprintf(
				"Command name exceeds the %d-character limit: %s",
				MAX_COMMAND_NAME_LENGTH,
				name,
			),
			.InvalidCommand,
		)
	}

	subcmd.parent = parent
	append(&parent.subcommands, subcmd)

	return subcmd, nil
}

name_from_use :: proc(use: string) -> string {
	// Split the use string by spaces and return the first part
	for c, i in use {
		switch c {
		case ' ', '\t', '\n':
			return use[0:i]
		}
	}
	return use
}
