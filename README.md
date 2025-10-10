# Rails Weather Forecast Assessment

This is a Rails application for weather forecasts.

## Features
- Accepts an address or ZIP as input
- Retrieves forecast data from OpenWeather API
- Caches results for 30 minutes
- Displays if result is pulled from cache

## Setup
1. `bundle install`
2. Create `.env` file with `OPENWEATHER_API_KEY`
3. `rails db:setup`
4. `rails s` to start the server