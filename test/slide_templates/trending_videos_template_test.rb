require "test_helper"

class TrendingVideosTemplateTest < ActiveSupport::TestCase
  class FakePresentation
    attr_reader :batches

    def batch_update(options)
      (@batches ||= []) << options[:requests]
    end

    def get_slide_ids
      [ "slide_1" ]
    end
  end

  test "renders one slide, then adds videos one by one" do
    videos = Array.new(5) { |i| { video_id: "video#{i}", title: "Video #{i}", view_count: 1_234_567 } }
    slide = Slide.new(data: { videos: videos })
    presentation = FakePresentation.new

    travel_to Time.zone.local(2026, 12, 11) do
      TrendingVideosTemplate.new(presentation, slide.data).render
    end

    requests = presentation.batches.flatten
    texts = requests.filter_map { |request| request.dig(:insert_text, :text) }
    images = requests.filter_map { |request| request.dig(:create_image, :url) }

    assert_equal %w[BLANK], requests.filter_map { |r| r.dig(:create_slide, :slide_layout_reference, :predefined_layout) }
    assert_includes texts, "Top 5 Comedy Videos (Dec 11)"
    assert_includes texts, "1. Video 0\n1,234,567 views"
    assert_equal 5, images.size
    assert_equal "https://i.ytimg.com/vi/video0/hqdefault.jpg", images.first

    links = requests.filter_map { |request| request.dig(:update_image_properties, :image_properties, :link, :url) }
    fonts = requests.filter_map { |request| request.dig(:update_text_style, :style, :weighted_font_family, :font_family) }
    assert_equal 5, links.size
    assert_equal "https://www.youtube.com/watch?v=video0", links.first
    assert_equal({ "Montserrat" => 1, "Inter" => 5 }, fonts.tally)
  end
end
