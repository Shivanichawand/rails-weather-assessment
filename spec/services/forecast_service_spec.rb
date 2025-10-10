require 'rails_helper'

RSpec.describe ForecastService, type: :service do
  describe '#call' do
    it 'returns forecast data when API responds successfully' do
      response = allow(HTTParty).to receive(:get).and_return(
        double(parsed_response: {
          "main" => { "temp" => 30, "temp_max" => 32, "temp_min" => 28 },
          "weather" => [{ "description" => "Clear sky" }],
          "name" => "Ujjain"
        })
      )

      allow(HTTParty).to receive(:get).and_return(response)

      service = ForecastService.new(23.1765, 75.7885) # Ujjain coordinates
      result = service.call
      expect(result[:city]).to eq("Ujjain")
      expect(result[:description]).to eq("Clear sky")
    end
  end
end
