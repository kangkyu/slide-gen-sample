require "test_helper"

class ChannelBenchmarkTemplateTest < ActiveSupport::TestCase
  class FakePresentation
    attr_reader :batches

    def batch_update(options)
      (@batches ||= []) << options[:requests]
    end

    def get_slide_ids
      [ "slide_1" ]
    end
  end

  test "renders one slide with a row for each channel" do
    channels = [
      { title: "Beta", average_views: 500, recent_uploads: 5, engagement_rate: 15.0 },
      { title: "Alpha", average_views: 1_234_567, recent_uploads: 10, engagement_rate: nil }
    ]
    slide = Slide.new(data: { channels: channels, takeaway: "Beta wins." })
    presentation = FakePresentation.new

    travel_to Time.zone.local(2026, 12, 12) do
      ChannelBenchmarkTemplate.new(presentation, slide.data).render
    end

    requests = presentation.batches.flatten
    texts = requests.filter_map { |request| request.dig(:insert_text, :text) }

    assert_equal %w[BLANK], requests.filter_map { |r| r.dig(:create_slide, :slide_layout_reference, :predefined_layout) }
    assert_equal [3], requests.filter_map { |r| r.dig(:create_table, :rows) }
    assert_equal [
      "YouTube Channel Benchmark",
      "Channel", "Avg views", "Recent 10-day uploads", "Engagement rate",
      "Beta", "500", "5", "15.0%",
      "Alpha", "1,234,567", "10", "n/a",
      "Beta wins.",
      "Public YouTube data, Dec 12, 2026. All videos of the last 10 days, Shorts included. Engagement = (likes + comments) / views."
    ], texts
  end
end
