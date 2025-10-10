require 'rails_helper'

RSpec.describe ForecastsController, type: :controller do
  describe 'POST #create' do
    let(:address) { 'Ujjain, MP' }

    before do
      allow_any_instance_of(GeocodeService).to receive(:call).and_return(
        { lat: '23.1765', lng: '75.7885', zip: '456001' }
      )
    end

    context 'when forecast is fetched successfully' do
      before do
        allow_any_instance_of(ForecastService).to receive(:call).and_return(
          { temperature: 30, high: 32, low: 28, description: "clear sky", city: "Ujjain" }
        )
      end

      it 'redirects to show path with cache params' do
        post :create, params: { address: address }
        expect(response).to redirect_to("/forecasts/show?zip=456001&from_cache=false")
      end
    end

    context 'when geocode fails' do
      before do
        allow_any_instance_of(GeocodeService).to receive(:call).and_return(nil)
      end

      it 'redirects to root path with alert' do
        post :create, params: { address: address }
        expect(response).to redirect_to(root_path)
        expect(flash[:alert]).to eq("Unable to find that address.")
      end
    end
  end

  describe 'GET #show' do
    before do
      Rails.cache.clear
    end

    it 'renders the show template when forecast exists in cache' do
      Rails.cache.write("forecast_456001", { temperature: 30, city: "Ujjain" })

      get :show, params: { zip: '456001', from_cache: true }

      expect(response).to have_http_status(:ok)
      expect(response).to render_template(:show)
      expect(assigns(:forecast)[:temperature]).to eq(30)
    end

    it 'redirects to root when forecast not found' do
      get :show, params: { zip: '000000', from_cache: false }

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("Forecast data expired or not found. Please search again.")
    end
  end
end
