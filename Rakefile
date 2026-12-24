require 'rake/testtask'

Rake::TestTask.new(:test) do |t|
  t.libs << 'test'
  t.pattern = 'test/**/*_test.rb'
  t.warning = false
end

task default: :test

desc 'Check that the tests catch each deliberate bug in test/mutations.yml'
task :mutations do
  require 'open3'
  require 'yaml'
  require_relative 'test/support/mutation'

  run_tests = -> { Open3.capture2e('bundle', 'exec', 'rake', 'test') }

  output, status = run_tests.call
  abort "The tests fail without any deliberate bug, fix them first:\n#{output}" unless status.success?

  problems = YAML.load_file('test/mutations.yml').filter_map do |attributes|
    mutation = Mutation.new(attributes)
    _, status = mutation.apply(&run_tests)

    if status.success?
      puts "survived  #{mutation.name}"
      "#{mutation.name} (#{mutation.file}): the tests still pass with this bug"
    else
      puts "caught    #{mutation.name}"
      nil
    end
  rescue Mutation::NotApplicable => e
    puts "stale     #{mutation.name}"
    e.message
  end

  abort "\n#{problems.size} problem(s):\n#{problems.map { |p| "- #{p}" }.join("\n")}" if problems.any?
  puts "\nThe tests caught every deliberate bug."
end
