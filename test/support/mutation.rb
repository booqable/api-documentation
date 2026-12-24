# A deliberate bug: replaces +from+ with +to+ in +file+ for as long as a block
# runs. If the test suite still passes with the bug in place, the tests don't
# cover that behaviour. See test/mutations.yml and `rake mutations`.
class Mutation
  class NotApplicable < StandardError; end

  attr_reader :name, :file

  def initialize(attributes)
    @name = attributes.fetch('name')
    @file = attributes.fetch('file')
    @from = attributes.fetch('from')
    @to = attributes.fetch('to')
  end

  def apply
    original = File.read(file)
    count = original.scan(@from).size
    unless count == 1
      raise NotApplicable, "#{name}: expected the text once in #{file}, found it #{count} times"
    end

    File.write(file, original.sub(@from) { @to })
    yield
  ensure
    File.write(file, original) if original && count == 1
  end
end
