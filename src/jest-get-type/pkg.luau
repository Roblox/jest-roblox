local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-get-type",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			RegExp = root.common.dependencies.RegExp,
		},
		metadata = root.common.metadata,
	},
}
