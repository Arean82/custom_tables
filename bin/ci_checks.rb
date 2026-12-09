#!/usr/bin/env ruby

require 'yaml'

root = File.expand_path('..', __dir__)
failures = []

Dir.glob(File.join(root, '**', '*.rb')).each do |file|
  next if file.include?('/.git/')

  begin
    RubyVM::InstructionSequence.compile(File.read(file), file)
  rescue SyntaxError => e
    failures << "#{file}: #{e.message}"
  end
end

Dir.glob(File.join(root, 'app', 'views', '**', '*.erb')).each do |file|
  unless system('erb', '-x', '-T', '-', file, out: File::NULL, err: File::NULL)
    failures << "#{file}: ERB syntax error"
  end
end

Dir.glob(File.join(root, 'config', 'locales', '*.yml')).each do |file|
  begin
    YAML.safe_load(File.read(file), aliases: true)
  rescue StandardError => e
    failures << "#{file}: #{e.message}"
  end
end

if failures.empty?
  puts 'All static checks passed.'
  exit 0
end

failures.each { |failure| warn failure }
exit 1
