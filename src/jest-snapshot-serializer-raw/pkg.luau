local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-snapshot-serializer-raw",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		metadata = root.common.metadata,
	},
}
