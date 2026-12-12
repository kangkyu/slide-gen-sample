class Slide < ApplicationRecord
  CHANNEL_COUNT = 2..6 # more rows do not fit on one slide

  belongs_to :user

  # Text from the form. Not saved, only passed to the job.
  attr_accessor :channel_urls

  enum :status, %i[pending successful failed]

  validates :presentation_id, format: { with: /\A[a-zA-Z0-9_-]{44}\Z/,
    message: "must be a Google Slides URL or ID" }, allow_nil: true
  validate :channel_urls_can_be_compared, on: :create

  after_commit :process, on: :create

  def process
    ActivityJob.perform_later self, channel_urls
  end

  def run
    fetch_youtube
    generate_slide
    successful! if pending?

    broadcast_status_update
  rescue Gslide::UnauthorizedError
    begin
      user.token_refreshed
      sleep 0.1  # Give the db time to save
      @editor = Gslide::Editor.new(user.access_token)
      @presentation = Gslide::Presentation.new(presentation_id, auth: @editor)
      retry
    rescue => e
      Rails.logger.error "Slide #{id} failed: #{e.full_message(highlight: false)}"
      failed!
      broadcast_status_update
    end
  rescue => e
    Rails.logger.error "Slide #{id} failed: #{e.full_message(highlight: false)}"
    failed!
    broadcast_status_update
  end

  def channel_url_list
    channel_urls.to_s.split(/[\s,]+/).reject(&:empty?).uniq
  end

  # Accepts the URL of a presentation, too
  def presentation_id=(id_or_url)
    super Gslide::Presentation.file_id_in(id_or_url.to_s.strip).to_s
  end

  def presentation_url
    presentation.link_url if presentation
  end

  private

  def fetch_youtube
    self.data = data_fashion.fetch_data
  end

  def generate_slide
    template = ChannelBenchmarkTemplate.new(presentation, data)
    template.render
  end

  def channel_urls_can_be_compared
    unless CHANNEL_COUNT.cover?(channel_url_list.size)
      errors.add :channel_urls, "must list #{CHANNEL_COUNT.min} to #{CHANNEL_COUNT.max} channels"
    end

    unless channel_url_list.all? { |url| url.include?("youtube.com/") || url.start_with?("UC") }
      errors.add :channel_urls, "must be YouTube channel URLs or IDs"
    end
  end

  def data_fashion
    @data_fashion ||= DataFashion.new self
  end

  def presentation
    @presentation ||= Gslide::Presentation.new(presentation_id, auth: editor) if presentation_id
  end

  def editor
    @editor ||= Gslide::Editor.new(user.access_token)
  end

  def broadcast_status_update
    broadcast_replace_to "slide_#{id}",
      target: "status_indicator_#{id}",
      partial: "slides/status_indicator",
      locals: { activity: self }

    broadcast_replace_to "slide_#{id}",
      target: "content_status_#{id}",
      partial: "slides/content_status",
      locals: { activity: self }
  end
end
