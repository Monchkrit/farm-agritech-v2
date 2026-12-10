require 'rails_helper'

RSpec.describe Order, type: :model do
  it "is valid with buyer, farmer, and optional listing" do
    order = create(:order, county: "Mecklenburg")
    expect(order).to be_valid
    expect(order.county).to eq("Mecklenburg")
    expect(build(:order, listing: nil)).to be_valid
  end

  it "requires buyer and farmer" do
    expect(build(:order, buyer: nil)).not_to be_valid
    expect(build(:order, farmer: nil)).not_to be_valid
  end

  it "sends an order confirmation email after create" do
    expect {
      create(:order)
    }.to change { ActionMailer::Base.deliveries.count }.by(1)
  end
end
