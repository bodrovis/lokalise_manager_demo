# frozen_string_literal: true

# Import demo for the lokalise_manager gem.
#
# What it does:
# - downloads translation bundle from Lokalise
# - extracts YAML files
# - writes them into ./locales (or any path you configure)
#
# How to run:
#   bundle exec ruby scripts/import_demo.rb
#
# Required env vars (use dotenv if you want):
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

# ---- Variant A: Simple synchronous import (recommended default) ----
importer = LokaliseManager.importer(
  project_id: project_id,
  api_token: api_token,
  branch: branch,
  locales_path: locales_path,

  # Safety: if true and directory is NOT empty, it will ask confirmation in terminal
  import_safe_mode: false,

  # Synchronous download (simple & deterministic)
  import_async: false,

  # Retry policy (used for download requests)
  max_retries_import: 3,

  # Options passed to Lokalise "download files" endpoint
  import_opts: {
    format: "ruby_yaml",
    placeholder_format: :icu,
    yaml_include_root: true,
    original_filenames: true,
    directory_prefix: "",
    indentation: "2sp"
  }
)

puts "[import_demo] Starting import into: #{locales_path}"
importer.import!
puts "[import_demo] Done."

# ---- Variant B: Async import (polls Lokalise queued process) ----
importer_async = LokaliseManager.importer(
  project_id: project_id,
  api_token: api_token,
  branch: branch,
  locales_path: locales_path,
  import_async: true,
  max_retries_import: 5,
  import_opts: {
    format: "ruby_yaml",
    placeholder_format: :icu,
    yaml_include_root: true,
    original_filenames: true
  }
)

puts "[import_demo] Starting ASYNC import..."
importer_async.import!
puts "[import_demo] Done."