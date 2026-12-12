# slide-gen-sample

Fetch data from YouTube API data, and automatically generate Google
Slides file with it, for a use case of both API in Ruby (use `yt`
gem and `gslide` gem).

**What problem this solves:** checking what's trending on YouTube and copying it
into a slide deck by hand is slow, so this app builds the report for you in one click.

## Demo

![Generating a Top 5 Comedy Videos slide and downloading it as a PDF](docs/demo.gif)

Paste the ID of an empty Google Slides file and click **Generate**. To share the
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
