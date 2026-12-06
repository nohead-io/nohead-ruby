# frozen_string_literal: true

# Writes samples.json: for each operation, a Ruby code sample that calls
# it, from the calls in test/calls.rb (which the contract test checks
# against the contract). The docs repository's daily samples workflow pulls
# them into the API reference (x-codeSamples).
#
#   rake samples

require "json"
require "prism"
require "stringio"

root = File.expand_path("..", __dir__)
$LOAD_PATH.unshift File.join(root, "lib")
require "nohead"
require_relative "../test/fake_transport"
require_relative "../test/calls"

# What a list's items are called in the block, by operation.
ITEMS = { "record_revisions" => "revision", "schema_changes" => "change",
          "webhook_deliveries" => "delivery", "webhook_secrets" => "secret", "record_drafts" => "draft",
          "scheduled_changes" => "change", "audit_events" => "event",
          "collections_search" => "record", "projects_search" => "record" }.freeze
ROUTES = Nohead::OPERATIONS.map do |id, (method, path)|
  [id, method, Regexp.new("\\A#{path.gsub(/\{\w+\}/, '[^/]+')}\\z")]
end

def item_name(operation)
  ITEMS.find { |prefix, _| operation.start_with?(prefix) }&.last || operation.split("_").first.delete_suffix("s")
end

# Operations an API key can't call are a connection's: its access token, from
# signing the person in with OAuth, takes the key's place.
CONNECTION_ONLY = JSON.parse(File.read(File.join(root, "openapi.json"), encoding: "UTF-8"))
                      .fetch("paths").values.flat_map(&:values).filter_map do |operation|
  next unless operation.is_a?(Hash) # a path's `parameters`

  security = operation["security"]
  operation["operationId"] if security&.any? && security.none? { |s| s.key?("apiKey") }
end.to_set

# The source of each lambda's body in Calls::EVERY_CALL, in order.
source = File.read(File.join(root, "test/calls.rb"), encoding: "UTF-8")
array = Prism.parse(source).value.breadth_first_search do |node|
  node.is_a?(Prism::ConstantWriteNode) && node.name == :EVERY_CALL
end.value
array = array.receiver if array.is_a?(Prism::CallNode) # .freeze
bodies = array.elements.map { |lambda_node| lambda_node.body.slice }

samples = {}
Calls::EVERY_CALL.zip(bodies).each do |call, body|
  transport = FakeTransport.new([Calls.method(:reply)])
  nohead = Nohead::Client.new(api_key: "nohead_sk_sample", base_url: "https://api.test",
                              project_id: "prj_sample", transport: transport)
  result = call.call(nohead)
  request = transport.requests.find { |r| r.uri.host == "api.test" }
  operation = ROUTES.find { |_, method, pattern| method == request.method && request.path.match?(pattern) }&.first
  raise "No operation for #{body}" unless operation

  requires = body.include?("StringIO") ? %(require "nohead"\nrequire "stringio") : %(require "nohead")
  statement = if result.is_a?(Nohead::Page)
                name = item_name(operation)
                "#{body}.each do |#{name}|\n  puts #{name}\nend"
              else
                "result = #{body}"
              end
  client = CONNECTION_ONLY.include?(operation) ? "Nohead::Client.new(api_key: access_token)" : "Nohead::Client.new"
  samples[operation] ||= "#{requires}\n\nnohead = #{client}\n\n#{statement}\n"
end

File.write(File.join(root, "samples.json"), "#{JSON.pretty_generate(samples.sort.to_h)}\n")
puts "samples.json: #{samples.size} operations"
