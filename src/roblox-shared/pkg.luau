local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-roblox-shared",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
		},
		metadata = root.common.metadata,
	},
}
