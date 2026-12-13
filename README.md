# slide-gen-sample

Fetch data from YouTube API data, and automatically generate Google
Slides file with it, for a use case of both API in Ruby (use `yt`
gem and `gslide` gem).

**What problem this solves:** comparing YouTube channels and copying the numbers
into a slide deck by hand is slow, so this app builds the benchmark for you in one click.

The slide compares 2 to 6 channels and writes the takeaway:

- Average views per video
- Recent uploads: how many videos
- Engagement rate: total likes and comments divided by total views

All three use every video of the last 10 days (Shorts included, live and upcoming streams skipped).

## Demo

![Generating a YouTube Channel Benchmark slide from five channel URLs](docs/demo.gif)

Paste the YouTube channel URLs and the URL (or ID) of an empty Google Slides file and click **Generate**. To share the
result as a PDF, use **File → Download → PDF Document** in Google Slides.

## Getting started

```sh
bin/rails server
```

- Environment variables

  Get these from Google Cloud [Console](https://console.cloud.google.com/apis/dashboard)
(client id, client secret, and api key).
```
export YT_CLIENT_ID='...'
export YT_CLIENT_SECRET='...'
export YT_API_KEY='...'
```
