# frozen_string_literal: true

ENV["OTEL_LOGS_EXPORTER"] = "console"
ENV["OTEL_TRACES_EXPORTER"] = "none"
ENV["OTEL_METRICS_EXPORTER"] = "none"
ENV["RAILS_ENV"] ||= "test"

require_relative "../config/environment"
require "rails/test_help"
require "opentelemetry-test-helpers"

LOGS_EXPORTER = OpenTelemetry::SDK::Logs::Export::InMemoryLogRecordExporter.new
LOG_RECORD_PROCESSOR = OpenTelemetry::SDK::Logs::Export::SimpleLogRecordProcessor.new(LOGS_EXPORTER)

# Instrumentation >= 0.5.0 of the Logger caches the logger from the provider
# configured at boot, so attach the processor to that provider rather than
# re-configuring the SDK (which would create a new, unused provider).
OpenTelemetry.logger_provider.add_log_record_processor(LOG_RECORD_PROCESSOR)

OpenTelemetry.error_handler = ->(exception:, message:) { raise(exception || message) }
OpenTelemetry.logger = Logger.new($stderr, level: ENV.fetch('OTEL_LOG_LEVEL', 'fatal').to_sym)

class ActiveSupport::TestCase
  # Run tests in parallel with specified workers
  parallelize(workers: :number_of_processors)

  # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
  fixtures :all

  # Add more helper methods to be used by all tests here...
end
