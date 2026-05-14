-- pitchshifter
-- A simple live vocal pitch shifter for monome norns.

engine.name = "None"

local script_name = "pitchshifter"

local buffer = 1
local voices = {1, 2}
local record_voice = 3
local buffer_length = 12
local latency = 0.22
local hop = 0.18
local fade = 0.035

local semitones = 0
local wet = 1.0
local input_gain = 1.0
local output_gain = 1.0
local bypass = false
local active_voice = 1
local write_pos = 0
local redraw_clock_id = nil
local pitch_clock_id = nil

local function clamp(value, low, high)
  return math.max(low, math.min(high, value))
end

local function ratio_from_semitones(value)
  return math.pow(2, value / 12)
end

local function set_softcut_levels()
  audio.level_adc_cut(bypass and 0 or input_gain)
  audio.level_cut(output_gain)
  audio.level_monitor(bypass and input_gain or 0)

  for _, voice in ipairs(voices) do
    softcut.level(voice, bypass and 0 or wet)
  end
end

local function reset_voice(voice, offset)
  local read_pos = (write_pos - latency - offset) % buffer_length

  softcut.position(voice, read_pos)
  softcut.loop_start(voice, 0)
  softcut.loop_end(voice, buffer_length)
  softcut.rate(voice, ratio_from_semitones(semitones))
end

local function initialize_softcut()
  audio.level_eng_cut(0)
  audio.level_adc_cut(input_gain)
  audio.level_cut(output_gain)
  audio.level_monitor(0)

  softcut.buffer_clear()

  softcut.enable(record_voice, 1)
  softcut.buffer(record_voice, buffer)
  softcut.level(record_voice, 0)
  softcut.pan(record_voice, 0)
  softcut.play(record_voice, 1)
  softcut.rec(record_voice, 1)
  softcut.rec_level(record_voice, 1)
  softcut.pre_level(record_voice, 0)
  softcut.fade_time(record_voice, fade)
  softcut.loop(record_voice, 1)
  softcut.loop_start(record_voice, 0)
  softcut.loop_end(record_voice, buffer_length)
  softcut.rate(record_voice, 1)
  softcut.position(record_voice, 0)

  for i, voice in ipairs(voices) do
    softcut.enable(voice, 1)
    softcut.buffer(voice, buffer)
    softcut.level(voice, i == 1 and wet or 0)
    softcut.pan(voice, 0)
    softcut.play(voice, 1)
    softcut.rec(voice, 0)
    softcut.rec_level(voice, 0)
    softcut.pre_level(voice, 0)
    softcut.fade_time(voice, fade)
    softcut.loop(voice, 1)
    softcut.loop_start(voice, 0)
    softcut.loop_end(voice, buffer_length)
    softcut.rate_slew_time(voice, 0.04)
    softcut.level_slew_time(voice, fade)
    reset_voice(voice, (i - 1) * hop)
  end
end

local function set_pitch(value)
  semitones = clamp(value, -12, 12)

  for _, voice in ipairs(voices) do
    softcut.rate(voice, ratio_from_semitones(semitones))
  end
end

local function set_wet(value)
  wet = clamp(value, 0, 1)
  set_softcut_levels()
end

local function set_input_gain(value)
  input_gain = clamp(value, 0, 2)
  set_softcut_levels()
end

local function set_output_gain(value)
  output_gain = clamp(value, 0, 2)
  set_softcut_levels()
end

local function reset_to_unison()
  set_pitch(0)
  for i, voice in ipairs(voices) do
    reset_voice(voice, (i - 1) * hop)
  end
end

local function toggle_bypass()
  bypass = not bypass
  set_softcut_levels()
end

local function jump_next_voice()
  local next_voice = voices[active_voice == 1 and 2 or 1]
  local current_voice = voices[active_voice]

  reset_voice(next_voice, hop)
  softcut.level(next_voice, bypass and 0 or wet)
  softcut.level(current_voice, 0)

  active_voice = active_voice == 1 and 2 or 1
end

local function pitch_clock()
  while true do
    clock.sleep(hop)
    write_pos = (write_pos + hop) % buffer_length

    if not bypass then
      jump_next_voice()
    end
  end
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
  params:add_separator(script_name)

  params:add_control("semitones", "pitch", controlspec.new(-12, 12, "lin", 0.1, 0, "st"))
  params:set_action("semitones", set_pitch)

  params:add_control("wet", "wet", controlspec.new(0, 1, "lin", 0.01, wet))
  params:set_action("wet", set_wet)

  params:add_control("input_gain", "input", controlspec.new(0, 2, "lin", 0.01, input_gain))
  params:set_action("input_gain", set_input_gain)

  params:add_control("output_gain", "output", controlspec.new(0, 2, "lin", 0.01, output_gain))
  params:set_action("output_gain", set_output_gain)

  initialize_softcut()
  pitch_clock_id = clock.run(pitch_clock)
  redraw_clock_id = clock.run(redraw_clock)
end

function key(n, z)
  if z == 0 then
    return
  end

  if n == 2 then
    reset_to_unison()
    params:set("semitones", 0)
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
  if pitch_clock_id ~= nil then
    clock.cancel(pitch_clock_id)
  end

  if redraw_clock_id ~= nil then
    clock.cancel(redraw_clock_id)
  end

  for _, voice in ipairs(voices) do
    softcut.level(voice, 0)
    softcut.rec(voice, 0)
    softcut.play(voice, 0)
    softcut.enable(voice, 0)
  end

  softcut.rec(record_voice, 0)
  softcut.play(record_voice, 0)
  softcut.enable(record_voice, 0)

  audio.level_monitor(0)
  audio.level_adc_cut(0)
end
