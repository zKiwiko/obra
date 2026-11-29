package main

import "obra"
import "core:fmt"

main :: proc() {
	root := obra.new_command(
		"obra [options] <command> [<args>]",
		"obra is a command-line argument parser written in Odin.",
		"obra is a command-line argument parser written in Odin. It is designed to be easy to use and extendable.",
		nil,
	)

	if _, err := obra.new_command(
		&root,
		"hello <name>",
		"say hello!",
		"say hello to the world",
		proc(cmd: ^obra.Command, args: []string) -> obra.Error {
			fmt.printf("Hello, world!\n")
			return nil
		},
	); err != nil {
		obra.report_error(err)
		obra.destroy_command(&root)
		return
	}

	obra.execute(&root)
}
