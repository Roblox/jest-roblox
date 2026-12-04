local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-throat",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			Promise = root.common.dependencies.Promise,
		},
		metadata = root.common.metadata,
	},
}
