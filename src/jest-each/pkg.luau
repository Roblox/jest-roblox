local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-each",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			JestUtil = {
				sourceKind = "path",
				source = "../jest-util",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
			RegExp = root.common.dependencies.RegExp,
		},
		metadata = root.common.metadata,
	},
}
