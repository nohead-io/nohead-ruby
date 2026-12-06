# frozen_string_literal: true

$LOAD_PATH.unshift File.expand_path("../lib", __dir__)
require "nohead"
require "minitest/autorun"
require "json"
require "stringio"

# Retries wait no time in tests; `pauses` lists the waits they asked for.
Nohead::Client.prepend(Module.new do
  def pauses = @pauses ||= []
  def pause(seconds) = pauses << seconds
end)

# While `Clock.now` is set, Time.now is that time: a frozen clock.
module Clock
  class << self
    attr_accessor :now
  end

  def now(...) = Clock.now || super
end
Time.singleton_class.prepend(Clock)

# The client reads NOHEAD_API_URL: one in the shell mustn't move the tests off
# their fake API.
ENV.delete("NOHEAD_API_URL")

# A test that made no assertions checks nothing: it fails. (assert_raises
# and refute count; a test that already failed or was skipped is left be.)
Minitest::Test.prepend(Module.new do
  def after_teardown
    super
    flunk "#{name} made no assertions" if assertions.zero? && failures.empty?
  end
end)

require_relative "fake_transport"

module Helpers
  def in_time_zone(zone)
    saved = ENV.fetch("TZ", nil)
    ENV["TZ"] = zone
    yield
  ensure
    ENV["TZ"] = saved
  end

  # Whether the block came true within `seconds`, checking every millisecond.
  def eventually?(seconds = 5)
    deadline = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
    until yield
      return false if Process.clock_gettime(Process::CLOCK_MONOTONIC) > deadline

      sleep 0.001
    end
    true
  end

  def at_time(time)
    Clock.now = time
    yield
  ensure
    Clock.now = nil
  end

  def client(replies, **)
    transport = FakeTransport.new(replies)
    nohead = Nohead::Client.new(api_key: "nohead_sk_test", base_url: "https://api.test",
                                project_id: "prj_1", transport: transport, **)
    [nohead, transport]
  end

  def json(status, body, headers = {})
    Nohead::Response.new(status, { "content-type" => "application/json" }.merge(headers),
                         JSON.generate(body))
  end

  # A reply that breaks the contract on purpose, which FakeTransport passes
  # on unchecked.
  def raw(response) = FakeTransport::Raw.new(response)

  def api_error(status, type, headers = {}, **extra)
    json(status, { error: { type: type, message: "#{type} message", request_id: "req_1", **extra } },
         headers)
  end

  # The contract's example of an operation's reply (test/spec.rb), with
  # `fields` in place of its own.
  def example(operation, **fields)
    route = Spec::ROUTES.find { |candidate| candidate.id == operation }
    JSON.parse(JSON.generate(Spec.example(route.response.schema))).merge(JSON.parse(JSON.generate(fields)))
  end

  def record(id, **data)
    {
      id: id, object: "record", collection_id: "col_1", collection: "posts", published_at: nil,
      revision: 1, schema_version: 1, deleted_at: nil, purge_after: nil, history_pruned_through: nil,
      data: data, editor_url: "https://app.nohead.io/projects/prj_1/collections/col_1/records/#{id}",
      created_at: "2026-10-02T12:00:00.000Z", updated_at: "2026-10-02T12:00:00.000Z"
    }
  end

  def page(items, next_cursor: nil, has_more: false, **meta)
    json(200, { data: items, meta: { next_cursor: next_cursor, has_more: has_more, **meta } })
  end
end
