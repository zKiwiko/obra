package obra

import c "cmd"
import e "err"
import x "exec"

Command :: c.Command
Flag :: c.Flag
Flag_Value :: c.Flag_Value

Error :: e.Error
ErrorKind :: e.ErrorKind

new_command :: proc {
	c.new_rootcommand,
	c.new_subcommand_from_params,
	c.new_subcommand_from_struct,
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

add_flag_bool :: c.add_flag_bool
add_flag_bool_p :: c.add_flag_bool_p
add_flag_bool_var :: c.add_flag_bool_var
add_flag_bool_var_p :: c.add_flag_bool_var_p
add_flag_int :: c.add_flag_int
add_flag_int_p :: c.add_flag_int_p
add_flag_int_var :: c.add_flag_int_var
add_flag_int_var_p :: c.add_flag_int_var_p
add_flag_string :: c.add_flag_string
add_flag_string_p :: c.add_flag_string_p
add_flag_string_var :: c.add_flag_string_var
add_flag_string_var_p :: c.add_flag_string_var_p
add_flag_float :: c.add_flag_float
add_flag_float_p :: c.add_flag_float_p
add_flag_float_var :: c.add_flag_float_var
add_flag_float_var_p :: c.add_flag_float_var_p

execute :: proc(root: ^Command) {
	x.execute(root)
}

destroy_command :: proc(cmd: ^Command) {
	c.destroy_command(cmd)
}

free_command :: proc(cmd: ^Command) {
	c.free_command(cmd)
}

new_error :: proc(message: string, kind: ErrorKind) -> Error {
	return e.new_error(message, kind)
}

new_owned_error :: proc(message: string, kind: ErrorKind) -> Error {
	return e.new_owned_error(message, kind)
}

free_error :: proc(err: Error) {
	e.free_error(err)
}

format_error :: proc(err: Error) -> string {
	return e.format_error(err)
}

report_error :: proc(err: Error) {
	e.report_error(err)
}
