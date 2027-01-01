-- USA co-op candidate RAM write watch
-- Run with FCEUX against the USA ROM. This script is read-only.
-- It records CPU writes to $05E3-$05EF for 10 minutes (36,000 frames).
-- It also tracks MMC3 PRG bank-register writes so each event includes
-- the currently inferred 8 KB PRG bank. Unknown switchable banks stay blank.
-- Output: usa-p2-ram-watch.csv in FCEUX's working directory.

local first = 0x05E3
local count = 13
local max_frames = 36000
local events = {}
local finished = false
local started = emu.framecount()

-- MMC3 PRG mapping: 16 x 8 KB banks for the 128 KB USA PRG image.
local bank_select = 0
local bank6 = nil
local bank7 = nil

local function prg_bank_for_pc(pc)
    if pc < 0x8000 then
        return nil
    end

    local slot = math.floor((pc - 0x8000) / 0x2000)
    local prg_mode = math.floor(bank_select / 64) % 2

    if slot == 1 then
        return bank7
    elseif slot == 3 then
        return 15
    elseif (slot == 0 and prg_mode == 0)
        or (slot == 2 and prg_mode == 1) then
        return bank6
    else
        return 14
    end
end

memory.registerwrite(0x8000, 0x2000, function(address, size, value)
    -- MMC3 registers are mirrored throughout $8000-$9FFF.
    if address % 2 == 0 then
        bank_select = value
    else
        local register = bank_select % 8
        if register == 6 then
            bank6 = value % 16
        elseif register == 7 then
            bank7 = value % 16
        end
    end
end)

memory.registerwrite(first, count, function(address, size, value)
    local pc = memory.getregister("pc") or 0
    events[#events + 1] = {
        frame = emu.framecount(),
        pc = pc,
        bank = prg_bank_for_pc(pc),
        coop_mode = memory.readbyte(0x0026),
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

    file:write("frame,pc,prg_bank_8k,coop_mode,address,value\n")
    for _, event in ipairs(events) do
        local bank = event.bank and string.format("%d", event.bank) or ""
        file:write(string.format("%d,$%04X,%s,$%02X,$%04X,$%02X\n",
            event.frame, event.pc, bank, event.coop_mode, event.address, event.value))
    end
    file:close()
    print(string.format(
        "USA P2 RAM watch complete: %d writes in %d frames; see usa-p2-ram-watch.csv",
        #events, emu.framecount() - started))
end

local function finish()
    if finished then
        return
    end
    finished = true
    memory.registerwrite(first, count, nil)
    memory.registerwrite(0x8000, 0x2000, nil)
    write_log()
end

emu.registerexit(finish)

emu.speedmode("normal")
while emu.framecount() - started < max_frames do
    emu.frameadvance()
end

finish()
