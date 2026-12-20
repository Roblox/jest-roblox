local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-test-utils",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestEnvironmentLuau = {
				sourceKind = "path",
				source = "../jest-environment-luau",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
