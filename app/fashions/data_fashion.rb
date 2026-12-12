class DataFashion
  VIDEO_LIMIT = 20
  UPLOAD_DAYS = 10

  attr_reader :activity

  def initialize(activity)
    @activity = activity
  end

  def fetch_data
    payload = find_channels(activity.channel_url_list.map { |url| channel_id(url) }.uniq).map do |channel|
      videos = recent_videos(channel)
      raise "#{channel.title} has no public videos" if videos.empty?

      { title: channel.title, average_views: average_views(videos), recent_uploads: recent_uploads(channel), engagement_rate: engagement_rate(videos) }
    end
    payload = payload.sort_by { |row| -(row[:engagement_rate] || -1) }

    { channels: payload, takeaway: BenchmarkTakeaway.new(payload).to_s }
  end

  private

  def channel_id(url)
    url = "https://www.youtube.com/channel/#{url}" if url.start_with?("UC")
    channel = Yt::Channel.new(url: url)
    raise Yt::Errors::NoItems unless channel.kind == "channel"
    channel.id
  rescue Yt::Errors::NoItems
    raise "Channel not found: #{url}"
  end

  def find_channels(ids)
    channels = Yt::Collections::Channels.new.where(id: ids.join(","), part: "snippet").map { |channel| channel }
    missing = ids - channels.map(&:id)
    raise "Channel not found: #{missing.join(", ")}" if missing.any?
    channels
  end

  # Reads the uploads playlist ("UC..." => "UU..."), as a search costs 100 times the quota.
  # A page of 50 leaves enough videos after skipping streams that are live or not started yet.
  def recent_videos(channel)
    uploads = Yt::Playlist.new(id: channel.id.sub(/\AUC/, "UU"))
    video_ids = uploads.playlist_items.first(50).map(&:video_id)
    return [] if video_ids.empty?

    Yt::Collections::Videos.new.where(id: video_ids.join(","), part: "snippet,statistics")
      .select { |video| [nil, "none"].include? video.live_broadcast_content }
      .sort_by(&:published_at).reverse.first(VIDEO_LIMIT)
  end

  def average_views(videos)
    (videos.sum { |video| video.view_count.to_i } / videos.size.to_f).round
  end

  # Reads page by page until a page has no recent upload, as a busy channel can have hundreds.
  def recent_uploads(channel)
    uploads = Yt::Playlist.new(id: channel.id.sub(/\AUC/, "UU"))
    start = UPLOAD_DAYS.days.ago
    pages = uploads.playlist_items.each_slice(50).take_while { |items| items.any? { |item| item.published_at >= start } }
    pages.flatten.count { |item| item.published_at >= start }
  end

  # Likes and comments per 100 views. Videos that hide their likes are left out.
  def engagement_rate(videos)
    countable = videos.select(&:like_count)
    views = countable.sum { |video| video.view_count.to_i }
    return if views.zero?

    (countable.sum { |video| video.like_count + video.comment_count.to_i } * 100.0 / views).round(2)
  end
end
