-- pitchshifter
-- A low-latency live vocal pitch shifter for monome norns.

engine.name = "Pitchshifter"

local script_name = "pitchshifter"

local semitones = 0
local wet = 1.0
local input_gain = 1.0
local output_gain = 1.0
local bypass = false
local redraw_clock_id = nil

local function clamp(value, low, high)
  return math.max(low, math.min(high, value))
end

local function ratio_from_semitones(value)
  return math.pow(2, value / 12)
end

local function send_levels()
  engine.input_gain(input_gain)
  engine.output_gain(output_gain)
  engine.wet(wet)
  engine.bypass(bypass and 1 or 0)
end

local function set_pitch(value)
  semitones = clamp(value, -7, 7)
  engine.pitch(ratio_from_semitones(semitones))
end

local function set_wet(value)
  wet = clamp(value, 0, 1)
  engine.wet(wet)
end

local function set_input_gain(value)
  input_gain = clamp(value, 0, 2)
  engine.input_gain(input_gain)
end

local function set_output_gain(value)
  output_gain = clamp(value, 0, 2)
  engine.output_gain(output_gain)
end

local function reset_to_unison()
  params:set("semitones", 0)
end

local function toggle_bypass()
  bypass = not bypass
  engine.bypass(bypass and 1 or 0)
end

local function redraw_clock()
  while true do
    redraw()
    clock.sleep(1 / 15)
  end
end

local function screen_bar(x, y, width, value)
  screen.level(3)
  screen.rect(x, y, width, 4)
  screen.stroke()
  screen.level(15)
  screen.rect(x, y, width * clamp(value, 0, 1), 4)
  screen.fill()
end

function init()
  audio.level_monitor(0)
  audio.level_adc_cut(0)

  params:add_separator(script_name)

  params:add_control("semitones", "pitch", controlspec.new(-7, 7, "lin", 0.1, 0, "st"))
  params:set_action("semitones", set_pitch)

  params:add_control("wet", "wet", controlspec.new(0, 1, "lin", 0.01, wet))
  params:set_action("wet", set_wet)

  params:add_control("input_gain", "input", controlspec.new(0, 2, "lin", 0.01, input_gain))
  params:set_action("input_gain", set_input_gain)

  params:add_control("output_gain", "output", controlspec.new(0, 2, "lin", 0.01, output_gain))
  params:set_action("output_gain", set_output_gain)

  send_levels()
  set_pitch(semitones)

  redraw_clock_id = clock.run(redraw_clock)
end

function key(n, z)
  if z == 0 then
    return
  end

  if n == 2 then
    reset_to_unison()
  elseif n == 3 then
    toggle_bypass()
  end
end

function enc(n, d)
  if n == 1 then
    params:delta("input_gain", d)
  elseif n == 2 then
    params:delta("semitones", d)
  elseif n == 3 then
    params:delta("wet", d)
  end
end

function redraw()
  screen.clear()
  screen.aa(1)

  screen.level(15)
  screen.move(0, 10)
  screen.text(script_name)

  screen.level(bypass and 3 or 15)
  screen.move(0, 24)
  screen.text(string.format("%+.1f st", semitones))

  screen.level(4)
  screen.move(65, 24)
  screen.text(bypass and "bypass" or "live")

  screen.level(15)
  screen.move(0, 39)
  screen.text("wet")
  screen_bar(28, 35, 96, wet)

  screen.move(0, 53)
  screen.text("in")
  screen_bar(28, 49, 96, input_gain / 2)

  screen.level(2)
  screen.move(0, 63)
  screen.text("K2 zero  K3 bypass")

  screen.update()
end

function cleanup()
  if redraw_clock_id ~= nil then
    clock.cancel(redraw_clock_id)
  end

  audio.level_monitor(0)
  audio.level_adc_cut(0)
end
