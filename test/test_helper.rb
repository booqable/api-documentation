require 'bundler/setup'
require 'minitest/autorun'

ROOT = File.expand_path('..', __dir__)
$LOAD_PATH.unshift(File.join(ROOT, 'test'))
