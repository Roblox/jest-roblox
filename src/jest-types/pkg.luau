local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-types",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			RegExp = root.common.dependencies.RegExp,
		},
		metadata = root.common.metadata,
	},
}
