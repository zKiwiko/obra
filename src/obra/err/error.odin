package err

import "core:fmt"

ErrorKind :: enum {
	InvalidArgument,
	InvalidCommand,
	InvalidFlag,
	InvalidSubcommand,
}

ErrorData :: struct {
	message:      string,
	kind:         ErrorKind,
	owns_message: bool,
}

Error :: union {
	ErrorData,
}

new_error :: #force_inline proc(message: string, kind: ErrorKind) -> Error {
	return ErrorData{message = message, kind = kind}
}

new_owned_error :: #force_inline proc(message: string, kind: ErrorKind) -> Error {
	return ErrorData{message = message, kind = kind, owns_message = true}
}

free_error :: proc(error: Error) {
	if data, ok := error.(ErrorData); ok {
		if data.owns_message do delete(data.message)
	}
}

format_error :: proc(error: Error) -> string {
	return fmt.aprintf("[%s] %s", error.(ErrorData).kind, error.(ErrorData).message)
}

report_error :: proc(error: Error) {
	if error == nil do return

	data := error.(ErrorData)
	fmt.printf("[%s] %s\n", data.kind, data.message)
	free_error(error)
}
