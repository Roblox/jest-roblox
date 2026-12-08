local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-fake-timers",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			JestMock = {
				sourceKind = "path",
				source = "../jest-mock",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
