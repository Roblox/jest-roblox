local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-diff",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			DiffSequences = {
				sourceKind = "path",
				source = "../diff-sequences",
				version = "^" .. root.common.version,
			},
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			PrettyFormat = {
				sourceKind = "path",
				source = "../pretty-format",
				version = "^" .. root.common.version,
			},
			Symbol = root.common.dependencies.Symbol,
		},
		metadata = root.common.metadata,
	},
}
