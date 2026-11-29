local name = "bin/obra"
local version_num = "0.1.0"
local status, stdout, stderr = lush.vexec("git rev-parse --short HEAD")

if status ~= 0 then
    error(("Error obtaining git commit hash: " .. stderr), status)
    os.exit(status)
end

lush.task("dev", {}, function()
    local style = "-vet"
    local opts = "-debug -linker:lld -sanitize:address"
    local vars = table.concat({ ("-define:VERSION=" .. version_num), ("-define:GITHASH=" .. stdout:gsub("\n", "")) }, " ")
    local cmd = table.concat({ "odin build src", vars, opts, style, "-out:" .. name }, " ")
    lush.exec(cmd)
end)

lush.task("run", { "dev" }, function(...)
    local args = table.concat({ ... }, " ")
    lush.exec("./" .. name .. " " .. args)
end)

lush.task("release", {}, function()
    local opts = "-linker:lld -o:speed"
    local vars = table.concat({ ("-define:VERSION=" .. version_num), ("-define:GITHASH=" .. stdout:gsub("\n", "")) }, " ")
    local cmd = table.concat({ "odin build src", vars, opts, "-out:" .. name }, " ")
    lush.exec(cmd)
end)
