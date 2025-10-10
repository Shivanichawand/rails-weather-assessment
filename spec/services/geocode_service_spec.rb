require 'rails_helper'

RSpec.describe GeocodeService, type: :service do
  describe '#call' do
    let(:address) { 'Ujjain, MP' }

    it 'returns latitude, longitude, and zip for a valid address' do
      body = [
        {
          "lat" => "23.1885131",
          "lon" => "75.7716562",
          "address" => { "postcode" => "456001" }
        }
      ].to_json
      response = double('HTTPResponse', body: body)
      
      allow(Net::HTTP).to receive(:get_response).and_return(response)

      result = described_class.new(address).call
      expect(result[:lat]).to eq("23.1885131")
      expect(result[:lng]).to eq("75.7716562")
      expect(result[:zip]).to eq("456001")
    end

    it 'returns nil if API call fails' do
      service = GeocodeService.new(address)

      allow(service).to receive(:fetch_data).and_return(nil)

      result = service.call
      expect(result).to be_nil
    end
  end
end
