# frozen_string_literal: true

Gem::Specification.new do |spec|
  spec.name          = "apimodels-sdk"
  spec.version       = "0.1.0"
  spec.authors       = ["APIMODELS"]
  spec.email         = ["support@apimodels.app"]

  spec.summary       = "Official Ruby SDK for APIMODELS (apimodels.app): Kling 4.5, HappyWan, Seedance 2.5, Nano Banana 3 & 190+ AI models"
  spec.description   = "Zero-dependency Ruby SDK for APIMODELS (https://apimodels.app) — unified multimodal AI creation studio, Creator MCP platform (/mcp), and REST API for 190+ video, image, audio, OCR, SVG, and chat models."
  spec.homepage      = "https://apimodels.app"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.6.0"

  spec.metadata["homepage_uri"]      = "https://apimodels.app"
  spec.metadata["documentation_uri"] = "https://apimodels.app/docs"
  spec.metadata["source_code_uri"]   = "https://github.com/apimodels/apimodels-ruby"
  spec.metadata["bug_tracker_uri"]   = "https://github.com/apimodels/apimodels-ruby/issues"

  spec.files         = Dir["lib/**/*.rb", "README.md", "LICENSE"]
  spec.require_paths = ["lib"]
end
