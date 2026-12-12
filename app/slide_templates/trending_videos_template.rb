class TrendingVideosTemplate < BaseTemplate
  def render
    @slide_id = new_page

    heading_text("Top 5 Comedy Videos (#{Date.current.strftime("%b %-d")})", margin_x - 7, margin_y)

    start_y = 88
    data["videos"].first(5).each_with_index do |video, index|
      thumbnail(video["video_id"], margin_x, start_y)
      title_text("#{index + 1}. #{video["title"].truncate(70)}\n#{video["view_count"].to_fs(:delimited)} views", 112, start_y)
      start_y += 62
    end
  end

  def black_color
    {
      red: 0,
      green: 0,
      blue: 0
    }
  end

  def heading_text(text, start_x, start_y)
    generated_id = generate_id(12)

    presentation.batch_update({
      requests: [
        {
          create_shape: {
            object_id: generated_id,
            element_properties: {
              page_object_id: @slide_id,
              size: {
                height: { magnitude: 45, unit: "PT" },
                width: { magnitude: 656, unit: "PT" }
              },
              transform: {
                scale_x: 1,
                scale_y: 1,
                translate_x: start_x,
                translate_y: start_y,
                unit: "PT"
              }
            },
            shape_type: "TEXT_BOX"
          }
        },
        {
          insert_text: {
            object_id: generated_id,
            text: text,
            insertion_index: 0
          }
        },
        {
          update_text_style: {
            object_id: generated_id,
            style: {
              weighted_font_family: { font_family: "Montserrat", weight: 400 },
              font_size: { magnitude: 28, unit: "PT" },
              foreground_color: {
                opaque_color: {
                  rgb_color: black_color
                }
              }
            },
            fields: "*"
          }
        },
        {
          update_paragraph_style: {
            object_id: generated_id,
            style: {
              alignment: "START"
            },
            fields: "alignment"
          }
        }
      ]
    })
  end

  def title_text(text, start_x, start_y)
    generated_id = generate_id(12)

    presentation.batch_update({
      requests: [
        {
          create_shape: {
            object_id: generated_id,
            element_properties: {
              page_object_id: @slide_id,
              size: {
                height: { magnitude: 54, unit: "PT" },
                width: { magnitude: 576, unit: "PT" }
              },
              transform: {
                scale_x: 1,
                scale_y: 1,
                translate_x: start_x,
                translate_y: start_y,
                unit: "PT"
              }
            },
            shape_type: "TEXT_BOX"
          }
        },
        {
          insert_text: {
            object_id: generated_id,
            text: text,
            insertion_index: 0
          }
        },
        {
          update_text_style: {
            object_id: generated_id,
            style: {
              weighted_font_family: { font_family: "Inter", weight: 400 },
              font_size: { magnitude: 14, unit: "PT" }
            },
            fields: "*"
          }
        },
        {
          update_paragraph_style: {
            object_id: generated_id,
            style: {
              alignment: "START"
            },
            fields: "alignment"
          }
        }
      ]
    })
  end

  def thumbnail(video_id, start_x, start_y)
    generated_id = generate_id(12)

    presentation.batch_update({
      requests: [
        {
          create_image: {
            object_id: generated_id,
            url: "https://i.ytimg.com/vi/#{video_id}/hqdefault.jpg",
            element_properties: {
              page_object_id: @slide_id,
              size: {
                height: { magnitude: 54, unit: "PT" },
                width: { magnitude: 72, unit: "PT" }
              },
              transform: {
                scale_x: 1,
                scale_y: 1,
                translate_x: start_x,
                translate_y: start_y,
                unit: "PT"
              }
            }
          }
        },
        {
          update_image_properties: {
            object_id: generated_id,
            image_properties: {
              link: { url: "https://www.youtube.com/watch?v=#{video_id}" }
            },
            fields: "link"
          }
        }
      ]
    })
  end
end
