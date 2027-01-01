-- Host-side regression test for tools/usa-p2-ram-watch.lua.
-- Provides a minimal FCEUX API stub and checks MMC3 bank inference/CSV fields.

local hooks = {}
local frame = 0
local pc = 0
local coop_mode = 0
local csv = ""
local flush_count = 0
local close_count = 0
local exit_callback

memory = {
    registerwrite = function(address, size, callback)
        hooks[address] = { size = size, callback = callback }
    end,
    getregister = function(name)
        assert(name == "pc")
        return pc
    end,
    readbyte = function(address)
        assert(address == 0x0026)
        return coop_mode
    end
}

emu = {
    framecount = function() return frame end,
    speedmode = function() end,
    registerexit = function(callback) exit_callback = callback end,
    frameadvance = function()
        local mapper = assert(hooks[0x8000]).callback
        local ram = assert(hooks[0x05E3]).callback

        local function mapper_write(address, value)
            mapper(address, 1, value)
        end
        local function ram_write(address, instruction_pc)
            pc = instruction_pc
            ram(address, 1, 0xA5)
        end

        -- PRG mode 0: slots 0/1/2/3 -> bank6/bank7/14/15.
        mapper_write(0x9FFE, 0x06) -- mirrored even $8000
        mapper_write(0x9FFF, 0x03) -- mirrored odd $8001
        mapper_write(0x8000, 0x07)
        mapper_write(0x8001, 0x05)
        ram_write(0x05E3, 0x8123)
        ram_write(0x05E4, 0xA123)
        ram_write(0x05E5, 0xC123)
        ram_write(0x05E6, 0xE123)

        -- Switch the live flag and prove later writes snapshot the new mode.
        coop_mode = 1

        -- PRG mode 1: slots 0/1/2/3 -> 14/bank7/bank6/15.
        mapper_write(0x8000, 0x46)
        mapper_write(0x8001, 0x29) -- physical bank 9 after 16-bank mask
        mapper_write(0x8000, 0x47)
        mapper_write(0x8001, 0x17) -- physical bank 7 after 16-bank mask
        ram_write(0x05E7, 0x8123)
        ram_write(0x05E8, 0xA123)
        ram_write(0x05E9, 0xC123)
        ram_write(0x05EA, 0xE123)
        ram_write(0x05EB, 0x8123)
        ram_write(0x05EC, 0xA123)
        ram_write(0x05ED, 0xC123)
        ram_write(0x05EE, 0xE123)
        ram_write(0x05EF, 0x8123)

        -- Cross the periodic checkpoint threshold and verify an intermediate flush.
        for _ = 1, 256 do
            ram_write(0x05E3, 0x8123)
        end

        frame = 36000
    end
}

io.open = function(path, mode)
    assert(path == "usa-p2-ram-watch.csv")
    assert(mode == "w")
    csv = "" -- opening with "w" truncates the previous contents
    return {
        write = function(_, value) csv = csv .. value end,
        flush = function() flush_count = flush_count + 1 end,
        close = function() close_count = close_count + 1 end
    }
end

dofile("tools/usa-p2-ram-watch.lua")

assert(hooks[0x8000].size == 0x2000, "MMC3 watch range size changed")
assert(hooks[0x05E3].size == 13, "candidate RAM watch size changed")
assert(type(exit_callback) == "function", "exit cleanup callback was not registered")
-- Normal completion already called finish(); the exit callback must be harmless.
exit_callback()

assert(csv:find("frame,pc,prg_bank_8k,coop_mode,address,value\\n", 1, true))
local _, line_count = csv:gsub("\\n", "")
assert(line_count == 270, "CSV should contain one header and all 269 captured writes")
local expected = {
    "$8123,3,$00,$05E3",
    "$A123,5,$00,$05E4",
    "$C123,14,$00,$05E5",
    "$E123,15,$00,$05E6",
    "$8123,14,$01,$05E7",
    "$A123,7,$01,$05E8",
    "$C123,9,$01,$05E9",
    "$E123,15,$01,$05EA",
    "$8123,14,$01,$05EB",
    "$A123,7,$01,$05EC",
    "$C123,9,$01,$05ED",
    "$E123,15,$01,$05EE",
    "$8123,14,$01,$05EF"
}
for _, fragment in ipairs(expected) do
    assert(csv:find(fragment, 1, true), "missing CSV fragment: " .. fragment)
end

assert(flush_count >= 3, "CSV did not flush at startup, checkpoint, and completion")
assert(close_count == 1, "CSV should be closed exactly once")
assert(hooks[0x05E3].callback == nil, "RAM watch was not unregistered")
assert(hooks[0x8000].callback == nil, "MMC3 watch was not unregistered")
local _, header_count = csv:gsub("frame,pc,prg_bank_8k,coop_mode,address,value", "")
assert(header_count == 1, "CSV header was written more than once")
print("USA RAM watch regression tests passed")
