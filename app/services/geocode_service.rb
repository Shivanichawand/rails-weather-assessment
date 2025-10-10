class GeocodeService
  require 'net/http'
  require 'uri'
  require 'json'

  def initialize(address)
    @address = address
  end

  def call
    response = fetch_data
    return nil unless response

    data = JSON.parse(response.body).first
    return nil unless data

    {
      lat: data['lat'],
      lng: data['lon'],
      zip: data.dig('address', 'postcode') || "unknown"
    }
  rescue
    nil
  end

  private

  def fetch_data
    url = URI("https://nominatim.openstreetmap.org/search?q=#{URI.encode_www_form_component(@address)}&format=json&addressdetails=1&limit=1")
    Net::HTTP.get_response(url)
  end
end
