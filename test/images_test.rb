# frozen_string_literal: true

require_relative "test_helper"

class ImagesTest < Minitest::Test
  BASE = "https://images.nohead.io/plain/0199f5c2-7b1e-7c3a-9d4f-2a6b8c0e1f3d" \
         "/0199f5c2-8a2d-7e4b-b1c3-5d7e9f1a2b4c"
  Asset = Struct.new(:image_url)

  def at(options) = BASE.sub("/plain/", "/#{options}/plain/")

  def test_writes_the_options_before_the_source_and_the_format_after_it
    url = Nohead::Images.url(BASE, width: 800, height: 600, fit: "cover", gravity: "sm", dpr: 2, quality: 80,
                                   format: "webp", options: ["bl:2"])

    assert_equal "#{at('rs:fill:800:600/g:sm/dpr:2/q:80/bl:2')}@webp", url
    assert_equal at("rs:fit:320:0"), Nohead::Images.url(Asset.new(BASE), width: 320)
    assert_equal BASE, Nohead::Images.url(BASE)
    assert_equal "#{BASE}@avif", Nohead::Images.url("#{BASE}@png", format: "avif")
    assert_equal at("rs:fit:200:0"), Nohead::Images.url({ "image_url" => BASE }, width: 200, height: 0)
  end

  def test_replaces_the_options_of_a_url_it_made_rather_than_adding_to_them
    made = Nohead::Images.url(BASE, width: 800, height: 600, quality: 80)

    assert_equal at("rs:fit:400:0"), Nohead::Images.url(made, width: 400)
    assert_equal BASE, Nohead::Images.url(made)
    assert_equal "#{at('rs:fit:400:0')}@webp", Nohead::Images.url("#{made}@webp", width: 400)
    assert_equal "/rs:fit:400:0/plain/0000/0000", Nohead::Images.url("/rs:fit:800:0/plain/0000/0000", width: 400)
    # A port in the host isn't an option.
    assert_equal "http://localhost:3002/rs:fit:400:0/plain/0000/0000",
                 Nohead::Images.url("http://localhost:3002/rs:fit:800:0/plain/0000/0000", width: 400)
  end

  def test_writes_numbers_as_the_other_sdks_do
    assert_equal at("rs:fit:800:600/dpr:2/q:80"),
                 Nohead::Images.url(BASE, width: 800.0, height: 600.0, dpr: 2.0, quality: 80.0)
    assert_equal at("rs:fit:400:0/dpr:1.5"), Nohead::Images.url(BASE, width: 400, dpr: 1.5)
    assert_equal at("rs:fit:400:0"), Nohead::Images.url(BASE, width: 400, dpr: 0, quality: 0)
    assert_equal at("rs:fit:0:300"), Nohead::Images.url(BASE, width: 0.0, height: 300, dpr: 0.0, quality: 0.0)
  end

  def test_empty_options_are_left_out
    empty = { height: "", fit: "", gravity: "", format: "", quality: "", dpr: "", options: ["", nil] }
    assert_equal at("rs:fit:300:0"), Nohead::Images.url(BASE, width: 300, **empty)
  end

  def test_no_fit_is_contain
    assert_equal at("rs:fit:300:0"), Nohead::Images.url(BASE, width: 300, fit: nil)
    assert_equal BASE, Nohead::Images.url(BASE, fit: nil)
  end

  def test_refuses_options_image_urls_dont_take_by_name
    %w[sa:0 mc:1 co:10 min_width:50 pr:other pr pr:preview:other].each do |option|
      error = assert_raises(ArgumentError) { Nohead::Images.url(BASE, options: [option]) }
      assert_match(/isn't an option Nohead image URLs take/, error.message)
    end
    refused = ->(option) { assert_raises(ArgumentError) { Nohead::Images.url(BASE, options: [option]) }.message }
    assert_match(/\Asa isn't/, refused.call("sa:0"))
    assert_match(/\Apr:other isn't/, refused.call("pr:other"))
    # Short and long names alike.
    assert_equal at("blur:2/min-width:50/pr:preview"),
                 Nohead::Images.url(BASE, options: ["blur:2", "min-width:50", "pr:preview"])
  end

  def test_refuses_options_that_would_break_the_path
    assert_raises(ArgumentError) { Nohead::Images.url(BASE, gravity: "fp:0.5/0.3") }
    assert_raises(ArgumentError) { Nohead::Images.url(BASE, options: ["bl:2@x"]) }
    assert_raises(ArgumentError) { Nohead::Images.url(BASE, width: 300, fit: "crop") }
  end

  def test_refuses_what_is_not_a_ready_images_url
    assert_raises(ArgumentError) { Nohead::Images.url(Asset.new(nil)) }
    assert_raises(ArgumentError) { Nohead::Images.url("https://example.com/cat.png") }
  end
end
