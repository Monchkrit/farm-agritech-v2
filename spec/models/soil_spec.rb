require 'rails_helper'

RSpec.describe Soil, type: :model do
  it "humanizes capability ratings and allows optional garden" do
    soil = create(:soil, nirrcapcl: 1, irrcapcl: 3)
    expect(soil).to be_valid
    expect(soil.nicap_humanized_rating).to eq("Few Limitations")
    expect(soil.icap_humanized_rating).to eq("Severe Limitations")
  end
end
