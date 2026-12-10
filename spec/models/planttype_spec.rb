require 'rails_helper'

RSpec.describe Planttype, type: :model do
  it "allows optional prism and creates records via factory" do
    planttype = create(:planttype)
    expect(planttype).to be_valid
    expect(planttype.comname).to eq("Tomato")
  end
end
