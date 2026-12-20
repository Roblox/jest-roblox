local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-benchmark",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestGlobals = {
				sourceKind = "path",
				source = "../jest-globals",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
		},
		metadata = root.common.metadata,
	},
}
