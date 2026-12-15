# `apimodels-sdk` — Official Ruby SDK for APIMODELS

[![Gem Version](https://badge.fury.io/rb/apimodels-sdk.svg)](https://rubygems.org/gems/apimodels-sdk)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)

Zero-dependency Ruby SDK for **[APIMODELS](https://apimodels.app)** — the unified multimodal AI creation studio, [Creator MCP platform](https://apimodels.app/mcp), and REST API covering **190+ video, image, audio, OCR, SVG, and chat models** (`$0.00` billed on failed tasks).

- **Homepage:** [https://apimodels.app](https://apimodels.app)
- **API Documentation:** [https://apimodels.app/docs](https://apimodels.app/docs)
- **Live 30-Day Model Reliability & Video API Pricing:** [https://apimodels.app/compare/ai-video-api-pricing](https://apimodels.app/compare/ai-video-api-pricing)
- **45s Video API Benchmark (Kling 4.5 vs HappyWan vs Seedance 2.5):** [https://apimodels.app/compare/kling-4-5-vs-happywan-vs-seedance-2-5](https://apimodels.app/compare/kling-4-5-vs-happywan-vs-seedance-2-5)

## Installation

```bash
gem install apimodels-sdk
# or in Gemfile:
gem "apimodels-sdk", "~> 0.1.0"
```

## Quickstart

```ruby
require "apimodels"

client = Apimodels::Client.new # reads APIMODELS_API_KEY

# 1. Kling 4.5: 480p Sample ($0.065/s) -> Frame-Locked 1080p Master (draft_task_id, $0.25/s)
sample = client.generate_video(
  model: "kling-4.5-preview",
  resolution: "480p",
  duration: 10,
  aspect_ratio: "16:9",
  prompt: "Anime cel-shaded tracking shot across neon-lit Tokyo rooftops"
)
puts "480p Sample: #{sample['resultUrls'].first}"

promoted = client.promote_kling45_draft(sample["taskId"])
master = client.wait_for_task("video", promoted["taskId"])
puts "1080p Master: #{master['resultUrls'].first}"

# 2. Nano Banana 3: Transparent RGBA PNG / Editable SVG (0.5K-8K)
svg = client.generate_image(
  model: "nano-banana-3",
  prompt: "Geometric prism SaaS brand emblem",
  resolution: "1K",
  output_format: "svg"
)
```

## License

MIT License — Copyright (c) 2026 [APIMODELS](https://apimodels.app)
