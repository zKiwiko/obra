package exec

import c "../cmd"
import e "../err"
import "core:fmt"
import "core:os"

execute :: proc(root: ^c.Command) {
	if err := c.add_default_help_flags(root); err != nil {
		e.report_error(err)
		c.destroy_command(root)
		return
	}

	e.report_error(execute_inner(root))
	c.destroy_command(root)
}

execute_inner :: proc(root: ^c.Command) -> e.Error {
	cmd := root
	args := os.args[1:]

	if len(args) == 0 && cmd.run == nil {
		show_help(cmd)
		return e.new_error("No command provided", .InvalidCommand)
	}

	for len(args) > 0 {
		matched := false

		for sub in cmd.subcommands {
			if match_command(sub, args[0]) {
				cmd = sub
				args = args[1:]
				matched = true
				break
			}
		}

		if !matched do break
	}

	positionals, help_requested, err := c.parse_flags(cmd, args)
	if err != nil do return err
	if help_requested {
		show_help(cmd)
		delete(positionals)
		return nil
	}

	if validate_err := validate_args(cmd, positionals[:]); validate_err != nil {
		delete(positionals)
		return validate_err
	}

	if cmd.run == nil {
		show_help(cmd)
		delete(positionals)
		return e.new_error("No run function defined for command", .InvalidCommand)
	}

	err = cmd.run(cmd, positionals[:])
	delete(positionals)
	return err
}

validate_args :: proc(cmd: ^c.Command, args: []string) -> e.Error {
	if cmd.args_validator != nil {
		return cmd.args_validator(cmd, args)
	}

	if len(cmd.subcommands) == 0 {
		return nil
	}

	if cmd.parent == nil && len(args) > 0 {
		show_help(cmd)
		return e.new_owned_error(fmt.aprintf("Unknown command: %s", args[0]), .InvalidCommand)
	}

	return nil
}

match_command :: proc(cmd: ^c.Command, arg: string) -> bool {
	return c.name_from_use(cmd.use) == arg
}

show_help :: proc(cmd: ^c.Command) {
	if cmd.long != "" {
		fmt.println(cmd.long)
	} else if cmd.short != "" {
		fmt.println(cmd.short)
	}

	fmt.println()
	fmt.printfln("Usage:\n    %s", cmd.use)
	fmt.println()

	if len(cmd.subcommands) > 0 {
		fmt.println("Commands:")
		column_width := 0
		for sub in cmd.subcommands {
			name := c.name_from_use(sub.use)
			if len(name) > column_width {
				column_width = len(name)
			}
		}

		for sub in cmd.subcommands {
			name := c.name_from_use(sub.use)
			fmt.printf("    %s", name)
			for i := len(name); i < column_width; i += 1 {
				fmt.print(" ")
			}
			fmt.printfln(" | %s", sub.short)
		}
		fmt.println()
	}

	if len(cmd.flags) > 0 {
		fmt.println("Flags:")
		column_width := 0
		for flag in cmd.flags {
			width := c.flag_name_width(flag)
			if width > column_width {
				column_width = width
			}
		}

		for flag in cmd.flags {
			fmt.printf("    ")
			c.print_flag_name(flag)
			for i := c.flag_name_width(flag); i < column_width; i += 1 {
				fmt.print(" ")
			}
			fmt.printf(" | %s", flag.usage)
			c.print_flag_default(flag)
			fmt.println()
		}
	}
}
