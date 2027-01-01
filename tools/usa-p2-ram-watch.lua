-- USA co-op candidate RAM write watch
-- Run with FCEUX against the USA ROM. This script is read-only.
-- It records CPU writes to $05E3-$05EF for 10 minutes (36,000 frames).
-- Output: usa-p2-ram-watch.csv in FCEUX's working directory.

local first = 0x05E3
local count = 13
local max_frames = 36000
local events = {}
local started = emu.framecount()

memory.registerwrite(first, count, function(address, size, value)
    events[#events + 1] = {
        frame = emu.framecount(),
        pc = memory.getregister("pc") or 0,
        address = address,
        value = value
    }
end)

local function write_log()
    local file = io.open("usa-p2-ram-watch.csv", "w")
    if not file then
        print("ERROR: could not create usa-p2-ram-watch.csv")
        return
    end

    file:write("frame,pc,address,value\n")
    for _, event in ipairs(events) do
        file:write(string.format("%d,$%04X,$%04X,$%02X\n",
            event.frame, event.pc, event.address, event.value))
    end
    file:close()
    print(string.format(
        "USA P2 RAM watch complete: %d writes in %d frames; see usa-p2-ram-watch.csv",
        #events, emu.framecount() - started))
end

emu.registerexit(function()
    memory.registerwrite(first, count, nil)
    write_log()
end)

emu.speedmode("normal")
while emu.framecount() - started < max_frames do
    emu.frameadvance()
end

memory.registerwrite(first, count, nil)
write_log()
