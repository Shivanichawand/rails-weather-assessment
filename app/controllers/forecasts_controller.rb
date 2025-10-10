class ForecastsController < ApplicationController

  def create
    address = params[:address].to_s.strip

    if address.blank?
      flash[:alert] = "Please enter an address."
      return redirect_to root_path
    end

    geocode_result = GeocodeService.new(address).call

    unless geocode_result
      flash[:alert] = "Unable to find that address."
      return redirect_to root_path
    end

    zip = geocode_result[:zip].to_s.strip
    cache_key = "forecast_#{zip}"


    if Rails.cache.exist?(cache_key)
      @forecast = Rails.cache.read(cache_key)
      @from_cache = true
    else
      @forecast = ForecastService.new(geocode_result[:lat], geocode_result[:lng]).call
      if @forecast
        Rails.cache.write(cache_key, @forecast, expires_in: 30.minutes)
      else
        flash[:alert] = "Unable to fetch forecast data."
        return redirect_to root_path
      end
      @from_cache = false
    end

    redirect_to "/forecasts/show?zip=#{zip}&from_cache=#{@from_cache}"
  end


  def show
    zip = params[:zip].to_s.strip
    @from_cache = ActiveModel::Type::Boolean.new.cast(params[:from_cache])

    @forecast = Rails.cache.read("forecast_#{zip}")

    if @forecast.nil?
      flash[:alert] = "Forecast data expired or not found. Please search again."
      return redirect_to root_path
    end
  end
end
