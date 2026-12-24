require 'test_helper'
require 'tmpdir'
require 'support/mutation'

class MutationTest < Minitest::Test
  def with_file(content)
    Dir.mktmpdir do |dir|
      path = File.join(dir, 'code.rb')
      File.write(path, content)
      yield path
    end
  end

  def test_applies_the_change_while_the_block_runs_and_restores_the_file_after
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'never dedupe', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      inside = mutation.apply { File.read(path) }

      assert_equal "false\n", inside
      assert_equal "count > 1\n", File.read(path)
    end
  end

  def test_restores_the_file_when_the_block_raises
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'x', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      assert_raises(RuntimeError) { mutation.apply { raise 'boom' } }
      assert_equal "count > 1\n", File.read(path)
    end
  end

  def test_refuses_a_change_whose_text_is_not_in_the_file
    with_file("count > 1\n") do |path|
      mutation = Mutation.new('name' => 'stale', 'file' => path, 'from' => 'count > 2', 'to' => 'false')

      error = assert_raises(Mutation::NotApplicable) { mutation.apply { flunk 'block ran' } }
      assert_match(/stale/, error.message)
    end
  end

  def test_refuses_a_change_whose_text_is_in_the_file_more_than_once
    with_file("count > 1\ncount > 1\n") do |path|
      mutation = Mutation.new('name' => 'ambiguous', 'file' => path, 'from' => 'count > 1', 'to' => 'false')

      assert_raises(Mutation::NotApplicable) { mutation.apply { flunk 'block ran' } }
      assert_equal "count > 1\ncount > 1\n", File.read(path)
    end
  end
end
