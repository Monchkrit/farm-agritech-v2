Geocoder.configure(lookup: :test, ip_lookup: :test)

Geocoder::Lookup::Test.set_default_stub(
  [
    {
      "coordinates" => [36.3208, -121.2438],
      "address" => "Greenfield, CA 93927, USA",
      "city" => "Greenfield",
      "state" => "California",
      "state_code" => "CA",
      "country" => "United States",
      "country_code" => "US"
    }
  ]
)
