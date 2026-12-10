require 'rails_helper'

RSpec.describe Listing, type: :model do
  it "is valid with valid attributes and preserves listing price without platform fee" do
    listing = create(:listing, price: 10.00)
    expect(listing).to be_valid
    expect(listing.price.to_f).to be_within(0.001).of(10.00)
    expect(listing.address).to eq("123 Farm Rd, Greenfield, CA, 93927")
  end

  it "validates presence of required attributes" do
    %i[name description product_type weight market_date price street city state zipcode telephone maxorder].each do |attr|
      expect(build(:listing, attr => nil)).not_to be_valid
    end
  end

  it "filters by product_type scopes (including agritech, tool, supply) and city search" do
    pc = create(:listing, product_type: "FAT PC", city: "Charlotte")
    tool = create(:listing, product_type: "Tool", city: "Charlotte")
    supply = create(:listing, product_type: "Supply", city: "Charlotte")
    veg = create(:listing, product_type: "Vegetable", city: "Greenfield")
    fruit = create(:listing, product_type: "Fruit", city: "Salinas")

    expect(Listing.agritech).to contain_exactly(pc)
    expect(Listing.tool).to contain_exactly(tool)
    expect(Listing.supply).to contain_exactly(supply)
    expect(Listing.vegetable).to contain_exactly(veg)
    expect(Listing.fruit).to contain_exactly(fruit)
    expect(Listing.search("Greenfield")).to contain_exactly(veg)
  end

  it "computes BTC prices in sats when rate is available and returns nil cleanly when unavailable" do
    listing = create(:listing, price: 100.00, fatsupportcost1yr: 600.00)

    service = instance_double(BtcExchangeRateService, fetch_rate: 100_000.0)
    allow(BtcExchangeRateService).to receive(:new).and_return(service)

    expect(listing.price_in_btc.to_f).to be_within(0.01).of(100_000.0)
    expect(listing.sup_in_btc.to_f).to be_within(0.01).of(600_000.0)
    expect(listing.month_sup_in_btc.to_f).to be_within(0.01).of(50_000.0)

    offline_service = instance_double(BtcExchangeRateService, fetch_rate: nil)
    allow(BtcExchangeRateService).to receive(:new).and_return(offline_service)

    expect(listing.price_in_btc).to be_nil
    expect(listing.sup_in_btc).to be_nil
    expect(listing.month_sup_in_btc).to be_nil
  end
end
