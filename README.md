# LokaliseManager gem: Demo

This is a small demo project that shows how to use the [**`lokalise_manager`** gem](https://github.com/bodrovis/lokalise_manager) to export local translation files to Lokalise and import them back into your project.

## What's inside

- `export_demo.rb` — uploads YAML files from `./locales` to Lokalise
- `import_demo.rb` — downloads YAML files from Lokalise into `./locales`
- `locales/` — sample translation files

## Requirements

- Ruby **3.0+**
- A Lokalise project + API token
- Bundler

## Setup

Install dependencies:

```bash
bundle install
```

Create an `.env` file:

```
cp .env.example .env
```

Fill in:

```
LOKALISE_API_TOKEN=YOUR_LOKALISE_TOKEN
LOKALISE_PROJECT_ID=YOUR_LOKALISE_PROJECT_ID
# not mandatory:
LOKALISE_BRANCH=OPTIONAL_BRANCH_WITHIN_PROJECT
```

## Run export

Exports all matching translation files from `./locales` to Lokalise:

```
bundle exec ruby export_demo.rb
```

## Run import

Imports translations from Lokalise into `./locales`:

```
bundle exec ruby import_demo.rb
```