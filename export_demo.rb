# frozen_string_literal: true

# Export demo for the lokalise_manager gem.
#
# What it does:
# - scans ./locales for YAML files
# - encodes files to Base64
# - uploads them to Lokalise
#
# How to run:
#   bundle exec ruby scripts/export_demo.rb
#
# Required env vars:
#   LOKALISE_API_TOKEN
#   LOKALISE_PROJECT_ID
# Optional:
#   LOKALISE_BRANCH

require "dotenv/load"
require "lokalise_manager"

project_id = ENV.fetch("LOKALISE_PROJECT_ID")
api_token  = ENV.fetch("LOKALISE_API_TOKEN")
# if you're using Lokalise branching...
branch     = ENV["LOKALISE_BRANCH"].to_s

locales_path = File.join(Dir.pwd, "locales")

# ---- Variant A: Simple export (recommended default) ----
exporter = LokaliseManager.exporter(
  project_id: project_id,
  api_token: api_token,
  branch: branch,
  locales_path: locales_path,

  # Retry policy (used for upload requests)
  max_retries_export: 3,

  # If true: raise immediately on first failed upload in any batch
  # If false: return ProcessResult objects with success=false and error populated
  raise_on_export_fail: true,

  # Extra options forwarded to Lokalise upload endpoint (optional)
  export_opts: {
    # convert_placeholders: true,
    # detect_icu_plurals: true
  },

  # Optional: skip some files (example: ignore tmp files)
  skip_file_export: ->(path) { path.to_s.include?("/tmp_") },

  # Optional: preprocess content before uploading
  # Example: normalize line endings, enforce final newline, etc.
  export_preprocessor: ->(raw, _path) { raw },

  # Optional: customize remote filenames (relative_path is like "nested/en.yml")
  export_filename_generator: ->(_full_path, relative_path) { relative_path.to_s }
)

puts "[export_demo] Starting export from: #{locales_path}"
results = exporter.export!
puts "[export_demo] Uploaded results: #{results.count}"

# Print a short summary:
failed = results.select { |r| !r.success }
if failed.any?
  puts "[export_demo] Failed uploads: #{failed.count}"
  failed.each do |r|
    puts "  - #{r.path}: #{r.error.class}: #{r.error.message}"
  end
else
  puts "[export_demo] All uploads succeeded."
end

# ---- Variant B: Keep going on failures (do NOT raise) ----
# Uncomment if you want to upload everything and inspect errors at the end:
#
# exporter_soft = LokaliseManager.exporter(
#   project_id: project_id,
#   api_token: api_token,
#   branch: branch,
#   locales_path: locales_path,
#   max_retries_export: 2,
#   raise_on_export_fail: false
# )
#
# puts "[export_demo] Starting export (soft fail mode)..."
# results = exporter_soft.export!
# puts "[export_demo] Done. Successful: #{results.count { |r| r.success }}, failed: #{results.count { |r| !r.success }}"