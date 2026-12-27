# frozen_string_literal: true

require_relative "../support/job_buffer"

class EncodedArgumentsJob < ActiveJob::Base
  class DecodeError < StandardError; end

  discard_on(DecodeError) { |_job, error| JobBuffer.add("Discarded: #{error.message}") }

  before_perform { JobBuffer.add("before_perform") }

  def perform(*arguments, **options)
    JobBuffer.add([arguments, options])
  end

  private
    def serialize_arguments(arguments)
      [ActiveSupport::JSON.encode(super)]
    end

    def deserialize_arguments(serialized_arguments)
      super(ActiveSupport::JSON.decode(serialized_arguments.first))
    rescue JSON::ParserError
      raise DecodeError, "can't decode the arguments"
    end
end
