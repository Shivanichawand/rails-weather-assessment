class ForecastService
  include HTTParty
  base_uri "https://api.openweathermap.org/data/2.5"

  def initialize(lat, lon)
    @lat = lat
    @lon = lon
    @api_key = ENV["OPENWEATHER_API_KEY"]
  end

  def call
    response = self.class.get("/weather", query: { lat: @lat, lon: @lon, units: "metric", appid: @api_key })
    return nil unless response.success?

    data = response.parsed_response
    
    data = {
      city: data["name"],                                
      temperature: data["main"]["temp"],                 
      temp_min: data["main"]["temp_min"],                
      temp_max: data["main"]["temp_max"],               
      description: data["weather"][0]["description"].capitalize, 
      icon: data["weather"][0]["icon"]                 
    }
  rescue StandardError => e
    Rails.logger.error("Forecast error: #{e.message}")
    nil
  end
end
