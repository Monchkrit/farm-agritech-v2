class BtcExchangeRateService
  BASE_URL = "https://api.coinbase.com/v2"

  def fetch_rate
    return nil if Rails.env.test?

    Rails.cache.fetch("btc_usd_exchange_rate", expires_in: 5.minutes) do
      response = Faraday.new(url: BASE_URL) do |conn|
        conn.options.open_timeout = 2
        conn.options.timeout = 2
      end.get("exchange-rates", currency: "BTC")

      return nil unless response.success?

      data = JSON.parse(response.body)
      rate = data.dig("data", "rates", "USD").to_f
      rate.positive? ? rate : nil
    end
  rescue StandardError => e
    Rails.logger.warn("BtcExchangeRateService#fetch_rate failed: #{e.class}: #{e.message}")
    nil
  end
end
