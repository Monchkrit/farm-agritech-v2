require 'rails_helper'

RSpec.describe Row, type: :model do
  it "belongs to garden and populates prisms and soilcubes on save" do
    garden = create(:garden, length: 1, width: 2)
    row = garden.rows.first

    expect(row.prisms.count).to eq(2)
    expect(row.soilcubes.count).to eq(8)
    row.irrigate(row.id)
    expect(row.irrtime(row.id)).to be_present
  end
end
