require 'rails_helper'

RSpec.describe GardenPrism, type: :model do
  it "belongs to row and garden and creates four soilcubes on save" do
    garden = create(:garden, length: 1, width: 1)
    prism = garden.prisms.first

    expect(prism.row).to eq(garden.rows.first)
    expect(prism.garden).to eq(garden)
    expect(prism.soilcubes.count).to eq(4)
    expect(prism.column_order).to be_present
  end
end
