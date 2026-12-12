# One sentence that compares the most engaging channel with the one that posts most often.
# Uses the rounded numbers, so that it can be checked against the slide.
class BenchmarkTakeaway
  def initialize(rows)
    @rows = rows
  end

  def to_s
    return most_viewed if leader.nil?
    return "#{name leader} posts most often and has the highest engagement rate (#{leader[:engagement_rate]}%)." if leader == busiest

    "#{name leader} posts #{frequency} #{name busiest} #{engagement}."
  end

  private

  def leader
    @leader ||= @rows.select { |row| row[:engagement_rate] }
      .max_by { |row| [row[:engagement_rate], row[:recent_uploads]] }
  end

  def busiest
    @busiest ||= @rows.max_by { |row| [row[:recent_uploads], row[:engagement_rate] || 0] }
  end

  def most_viewed
    row = @rows.max_by { |r| r[:average_views] }
    "#{name row} averages the most views per video (#{row[:average_views].to_fs(:delimited)})."
  end

  def frequency
    percent = (leader[:recent_uploads] * 100.0 / busiest[:recent_uploads]).round
    case percent
    when 0 then "less often than"
    when 45..55 then "half as often as"
    when 95.. then "about as often as"
    else "#{percent}% as often as"
    end
  end

  def engagement
    high, low = leader[:engagement_rate], busiest[:engagement_rate]
    return "and has the highest engagement rate (#{high}%)" if low.nil? || low.zero?

    times = (high / low).round(1)
    return "with a similar engagement rate (#{high}% vs #{low}%)" if times < 1.2

    "but gets #{times.to_s.delete_suffix(".0")}x the engagement rate (#{high}% vs #{low}%)"
  end

  def name(row)
    row[:title].truncate(28)
  end
end
