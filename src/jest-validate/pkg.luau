local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-validate",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
