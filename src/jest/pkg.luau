local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestCore = {
				sourceKind = "path",
				source = "../jest-core",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
