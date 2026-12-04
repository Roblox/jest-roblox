local root = require("../../pkg")

return {
	registry = root.registry,

	package = {
		name = "jest-config",
		version = root.common.version,
		content_root = "src",
		files = root.common.files,
		dependencies = {
			ChalkLua = root.common.dependencies.ChalkLua,
			JestEnvironmentLuau = {
				sourceKind = "path",
				source = "../jest-environment-luau",
				version = "^" .. root.common.version,
			},
			JestGetType = {
				sourceKind = "path",
				source = "../jest-get-type",
				version = "^" .. root.common.version,
			},
			JestTypes = {
				sourceKind = "path",
				source = "../jest-types",
				version = "^" .. root.common.version,
			},
			JestUtil = {
				sourceKind = "path",
				source = "../jest-util",
				version = "^" .. root.common.version,
			},
			JestValidate = {
				sourceKind = "path",
				source = "../jest-validate",
				version = "^" .. root.common.version,
			},
			LuauPolyfill = root.common.dependencies.LuauPolyfill,
			Promise = root.common.dependencies.Promise,
			RegExp = root.common.dependencies.RegExp,
			RobloxShared = {
				sourceKind = "path",
				source = "../roblox-shared",
				version = "^" .. root.common.version,
			},
		},
		metadata = root.common.metadata,
	},
}
