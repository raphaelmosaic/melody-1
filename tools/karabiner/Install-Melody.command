#!/usr/bin/ruby
require 'json'
require 'tempfile'
require 'fileutils'

cli = '/Library/Application Support/org.pqrs/Karabiner-Elements/bin/karabiner_cli'
path = File.realpath(File.expand_path('~/.config/karabiner/karabiner.json'))
raw = File.binread(path)
config = JSON.parse(raw)
profile = config.fetch('profiles').find { |p| p['selected'] }
abort 'Select a profile in Karabiner-Elements first.' unless profile
melody = { 'vendor_id'=>7504, 'product_id'=>24926, 'is_keyboard'=>true }
title = 'Melody One • Release laptop on F23, lock on F24, hold built-in Esc to recover'
variable = 'melody_one_lock_builtin'
optional = {optional: ['any']}
set_lock = ->(v) { [{set_variable: {name: variable, value: v}}] }
locked = [
  {type: 'device_if', identifiers: [{is_built_in_keyboard: true}]},
  {type: 'device_unless', identifiers: [melody]},
  {type: 'device_exists_if', identifiers: [melody]},
  {type: 'variable_if', name: variable, value: 1}
]
actions = %w[f23 f24].each_with_index.map do |key, value|
  {type: 'basic', from: {key_code: key, modifiers: optional},
   conditions: [{type: 'device_if', identifiers: [melody]}], to: set_lock.call(value)}
end
actions << {type: 'basic', from: {key_code: 'escape', modifiers: optional},
            conditions: locked, to_if_held_down: set_lock.call(0),
            parameters: {'basic.to_if_held_down_threshold_milliseconds'=>1500}}
%w[key_code consumer_key_code].each do |kind|
  actions << {type: 'basic', from: {any: kind, modifiers: optional},
              conditions: locked, to: [{key_code: 'vk_none'}]}
end
rule = {description: title, manipulators: actions}
Tempfile.create(['melody', '.json']) do |file|
  file.write(JSON.generate(title: title, rules: [rule]))
  file.flush
  abort 'Karabiner rule validation failed.' unless system(cli, '--lint-complex-modifications', file.path)
end
profile.fetch('devices', []).each do |device|
  ids = device.fetch('identifiers')
  next unless melody.all? { |key, value| ids[key] == value }
  abort 'Enable Modify events for Melody One in Karabiner first.' if device['ignore']
  device.delete('disable_built_in_keyboard_if_exists')
end
rules = ((profile['complex_modifications'] ||= {})['rules'] ||= [])
rules.reject! { |r| r['description'] == title }
rules.unshift(rule)
updated = JSON.pretty_generate(config) + "\n"
if JSON.parse(updated) == JSON.parse(raw)
  puts 'Melody controls already installed.'
  exit
end
backup = path + '.before-melody-' + Time.now.strftime('%Y%m%d-%H%M%S-%N')
Tempfile.create('melody', File.dirname(path)) do |file|
  file.write(updated)
  file.flush
  abort 'Configuration changed. Run again.' unless File.binread(path) == raw
  FileUtils.cp(path, backup, preserve: true)
  File.rename(file.path, path)
end
puts "Installed on #{profile['name']}. Backup: #{backup}"
puts 'Select your Melody slot once after flashing. Hold built-in Escape for 1.5 seconds to unlock.'
