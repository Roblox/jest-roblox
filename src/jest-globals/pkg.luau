local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-globals",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			Expect = {
				sourceKind = "path",
				source = "../expect",
				version = "^" .. root.common.version,
			},
			JestEnvironment = {
				sourceKind = "path",
				source = "../jest-environment",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
