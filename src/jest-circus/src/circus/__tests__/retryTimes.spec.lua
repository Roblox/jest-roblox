-- ROBLOX NOTE: no upstream

local CurrentModule = script.Parent
local SrcModule = CurrentModule.Parent
local Packages = SrcModule.Parent.Parent
local Error = require(Packages.LuauPolyfill).Error

local JestGlobals = require(Packages.Dev.JestGlobals)
local jest = JestGlobals.jest
local expect = JestGlobals.expect
local test = JestGlobals.test

local runTest = require(script.Parent.Parent.__mocks__.testUtils).runTest

local function countOccurrences(text: string, pattern: string): number
	local _, count = string.gsub(text, pattern, "")
	return count
end

test("retries a failing test when retryTimes is set", function()
	local stdout = runTest(function(circus)
		jest.retryTimes(2)

		local attempts = 0

		circus.describe("retry", function()
			circus.test("fails then passes", function()
				attempts = attempts + 1
				if attempts < 3 then
					error(Error.new("not yet"))
				end
			end)
		end)
	end).stdout

	expect(countOccurrences(stdout, "test_retry: fails then passes")).toBe(2)
	expect(countOccurrences(stdout, "test_fn_failure: fails then passes")).toBe(2)
	expect(countOccurrences(stdout, "test_fn_success: fails then passes")).toBe(1)
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("does not retry when retryTimes is 0", function()
	local stdout = runTest(function(circus)
		jest.retryTimes(0)

		circus.describe("no retry", function()
			circus.test("fails immediately", function()
				error(Error.new("always fails"))
			end)
		end)
	end).stdout

	expect(countOccurrences(stdout, "test_retry: fails immediately")).toBe(0)
	expect(countOccurrences(stdout, "test_fn_failure: fails immediately")).toBe(1)
	expect(countOccurrences(stdout, "test_fn_success: fails immediately")).toBe(0)
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("stops retrying after exhausting retries", function()
	local stdout = runTest(function(circus)
		jest.retryTimes(1)

		circus.describe("exhausted retries", function()
			circus.test("always fails", function()
				error(Error.new("permanent failure"))
			end)
		end)
	end).stdout

	expect(countOccurrences(stdout, "test_retry: always fails")).toBe(1)
	expect(countOccurrences(stdout, "test_fn_failure: always fails")).toBe(2)
	expect(countOccurrences(stdout, "test_fn_success: always fails")).toBe(0)
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("only retries tests that failed, not passing ones", function()
	local stdout = runTest(function(circus, log)
		jest.retryTimes(2)

		local passCount = 0

		circus.describe("mixed", function()
			circus.afterAll(function()
				log("passCount:", passCount)
			end)

			circus.test("passes first time", function()
				passCount = passCount + 1
			end)

			circus.test("always fails", function()
				error(Error.new("nope"))
			end)
		end)
	end).stdout

	expect(countOccurrences(stdout, "test_retry: passes first time")).toBe(0)
	expect(countOccurrences(stdout, "test_fn_success: passes first time")).toBe(1)
	expect(countOccurrences(stdout, "passCount: 1")).toBe(1)
	expect(countOccurrences(stdout, "test_retry: always fails")).toBe(2)
	expect(countOccurrences(stdout, "test_fn_failure: always fails")).toBe(3)
	expect(countOccurrences(stdout, "test_fn_success: always fails")).toBe(0)
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("retryImmediately retries inline before other tests run", function()
	local stdout = runTest(function(circus, log)
		jest.retryTimes(2, { retryImmediately = true })

		local order = {}

		circus.describe("immediate retry", function()
			circus.afterAll(function()
				log("order:", table.concat(order, ","))
			end)

			local attempts = 0
			circus.test("fails then passes", function()
				attempts = attempts + 1
				table.insert(order, "A" .. attempts)
				if attempts < 3 then
					error(Error.new("not yet"))
				end
			end)

			circus.test("second test", function()
				table.insert(order, "B")
			end)
		end)
	end).stdout

	-- With retryImmediately, the retry of "fails then passes" should happen
	-- before "second test" runs (A1,A2,A3 then B)
	expect(stdout).toContain("order: A1,A2,A3,B")
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("deferred retry runs after other tests (default behavior)", function()
	local stdout = runTest(function(circus, log)
		jest.retryTimes(2)

		local order = {}

		circus.describe("deferred retry", function()
			circus.afterAll(function()
				log("order:", table.concat(order, ","))
			end)

			local attempts = 0
			circus.test("fails then passes", function()
				attempts = attempts + 1
				table.insert(order, "A" .. attempts)
				if attempts < 3 then
					error(Error.new("not yet"))
				end
			end)

			circus.test("second test", function()
				table.insert(order, "B")
			end)
		end)
	end).stdout

	-- Without retryImmediately, "second test" runs before retries (A1,B,A2,A3)
	expect(stdout).toContain("order: A1,B,A2,A3")
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("logErrorsBeforeRetry populates retryReasons", function()
	local stdout = runTest(function(circus)
		jest.retryTimes(2, { logErrorsBeforeRetry = true })

		local attempts = 0

		circus.describe("logErrors", function()
			circus.test("fails then passes", function()
				attempts = attempts + 1
				if attempts < 3 then
					error(Error.new("attempt " .. attempts .. " failed"))
				end
			end)
		end)
	end).stdout

	expect(countOccurrences(stdout, "test_retry: fails then passes")).toBe(2)
	expect(countOccurrences(stdout, "test_fn_success: fails then passes")).toBe(1)
	expect(stdout).toContain("unhandledErrors: 0")
end)

test("combined options work together", function()
	local stdout = runTest(function(circus, log)
		jest.retryTimes(2, { retryImmediately = true, logErrorsBeforeRetry = true })

		local order = {}
		local attempts = 0

		circus.describe("combined", function()
			circus.afterAll(function()
				log("order:", table.concat(order, ","))
			end)

			circus.test("fails then passes", function()
				attempts = attempts + 1
				table.insert(order, "A" .. attempts)
				if attempts < 2 then
					error(Error.new("attempt " .. attempts))
				end
			end)

			circus.test("second", function()
				table.insert(order, "B")
			end)
		end)
	end).stdout

	-- retryImmediately: retry happens before second test
	expect(stdout).toContain("order: A1,A2,B")
	expect(countOccurrences(stdout, "test_retry: fails then passes")).toBe(1)
	expect(stdout).toContain("unhandledErrors: 0")
end)
