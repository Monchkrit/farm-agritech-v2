require 'rails_helper'

RSpec.describe Garden, type: :model do
  it "is valid with valid attributes" do
    expect(build(:garden)).to be_valid
  end

  it "validates required fields and bed/prism limits" do
    %i[street city state zipcode length width].each do |attr|
      expect(build(:garden, attr => nil)).not_to be_valid
    end
    expect(build(:garden, length: 9)).not_to be_valid
    expect(build(:garden, width: 31)).not_to be_valid
  end

  it "formats address and populates rows, prisms, and soilcubes on commit" do
    garden = create(:garden, length: 2, width: 2)
    expect(garden.address).to eq("123 Farm Rd, Greenfield, CA, 93927")
    expect(garden.rows.count).to eq(2)
    expect(garden.prisms.count).to eq(4)
    expect(garden.soilcubes.count).to eq(16)
  end
end
