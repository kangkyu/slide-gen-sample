class ChannelBenchmarkTemplate < BaseTemplate
  def render
    @slide_id = new_page

    heading_text("YouTube Channel Benchmark", margin_x - 7, margin_y)
    benchmark_table(margin_x, 88)
    takeaway_text(data["takeaway"], margin_x, 316)
    footnote_text("Public YouTube data, #{Date.current.strftime("%b %-d, %Y")}. All videos of the last #{DataFashion::RECENT_DAYS} days, Shorts included. Engagement = (likes + comments) / views.", margin_x, 374)
  end

  def black_color
    {
      red: 0,
      green: 0,
      blue: 0
    }
  end

  def gray_color
    {
      red: 0.4,
      green: 0.45,
      blue: 0.5
    }
  end

  def green_color
    {
      red: 0.02,
      green: 0.47,
      blue: 0.34
    }
  end

  def light_green_color
    {
      red: 0.93,
      green: 0.99,
      blue: 0.96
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

  def benchmark_table(start_x, start_y)
    generated_id = generate_id(12)
    channels = data["channels"]
    row_height = [36, 216 / (channels.size + 1)].min

    presentation.batch_update({
      requests: [
        {
          create_table: {
            object_id: generated_id,
            element_properties: {
              page_object_id: @slide_id,
              size: {
                height: { magnitude: row_height * (channels.size + 1), unit: "PT" },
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
            rows: channels.size + 1,
            columns: 4
          }
        },
        {
          update_table_row_properties: {
            object_id: generated_id,
            table_row_properties: {
              min_row_height: { magnitude: row_height, unit: "PT" }
            },
            fields: "minRowHeight"
          }
        },
        {
          update_table_column_properties: {
            object_id: generated_id,
            column_indices: [0],
            table_column_properties: {
              column_width: { magnitude: 220, unit: "PT" }
            },
            fields: "columnWidth"
          }
        },
        {
          update_table_column_properties: {
            object_id: generated_id,
            column_indices: [1, 3],
            table_column_properties: {
              column_width: { magnitude: 134, unit: "PT" }
            },
            fields: "columnWidth"
          }
        },
        {
          update_table_column_properties: {
            object_id: generated_id,
            column_indices: [2],
            table_column_properties: {
              column_width: { magnitude: 168, unit: "PT" }
            },
            fields: "columnWidth"
          }
        },
        {
          update_table_cell_properties: {
            object_id: generated_id,
            table_range: {
              location: { row_index: 0, column_index: 0 },
              row_span: channels.size + 1,
              column_span: 4
            },
            table_cell_properties: {
              content_alignment: "MIDDLE"
            },
            fields: "contentAlignment"
          }
        }
      ]
    })

    table_row(generated_id, 0, ["Channel", "Avg views", "Recent #{DataFashion::RECENT_DAYS}-day uploads", "Engagement rate"], gray_color)

    channels.each_with_index do |channel, index|
      table_row(generated_id, index + 1, [
        channel["title"].truncate(28),
        channel["average_views"].to_fs(:delimited),
        channel["recent_uploads"].to_s,
        channel["engagement_rate"] ? "#{channel["engagement_rate"]}%" : "n/a"
      ], black_color)
    end
  end

  def table_row(table_id, row_index, texts, color)
    requests = texts.each_with_index.flat_map do |text, column_index|
      [
        {
          insert_text: {
            object_id: table_id,
            cell_location: { row_index: row_index, column_index: column_index },
            text: text,
            insertion_index: 0
          }
        },
        {
          update_text_style: {
            object_id: table_id,
            cell_location: { row_index: row_index, column_index: column_index },
            style: {
              weighted_font_family: { font_family: "Inter", weight: 400 },
              font_size: { magnitude: 13, unit: "PT" },
              foreground_color: {
                opaque_color: {
                  rgb_color: color
                }
              }
            },
            fields: "*"
          }
        },
        {
          update_paragraph_style: {
            object_id: table_id,
            cell_location: { row_index: row_index, column_index: column_index },
            style: {
              alignment: column_index.zero? ? "START" : "END"
            },
            fields: "alignment"
          }
        }
      ]
    end

    presentation.batch_update({ requests: requests })
  end

  def takeaway_text(text, start_x, start_y)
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
              weighted_font_family: { font_family: "Inter", weight: 700 },
              bold: true,
              font_size: { magnitude: 15, unit: "PT" },
              foreground_color: {
                opaque_color: {
                  rgb_color: green_color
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
        },
        {
          update_shape_properties: {
            object_id: generated_id,
            shape_properties: {
              shape_background_fill: {
                solid_fill: {
                  color: {
                    rgb_color: light_green_color
                  }
                }
              },
              content_alignment: "MIDDLE"
            },
            fields: "shapeBackgroundFill.solidFill.color,contentAlignment"
          }
        }
      ]
    })
  end

  def footnote_text(text, start_x, start_y)
    generated_id = generate_id(12)

    presentation.batch_update({
      requests: [
        {
          create_shape: {
            object_id: generated_id,
            element_properties: {
              page_object_id: @slide_id,
              size: {
                height: { magnitude: 24, unit: "PT" },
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
              weighted_font_family: { font_family: "Inter", weight: 400 },
              font_size: { magnitude: 9, unit: "PT" },
              foreground_color: {
                opaque_color: {
                  rgb_color: gray_color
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
end
