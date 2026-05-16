# frozen_string_literal: true

require 'active_record'
require 'ancestry'
require 'orthoses'
require 'orthoses/ancestry'
require 'orthoses-rails'
require_relative 'support/fake_schema'

Orthoses.logger.level = :error

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = '.rspec_status'

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
