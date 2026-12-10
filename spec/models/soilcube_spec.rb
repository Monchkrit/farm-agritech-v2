require 'rails_helper'

RSpec.describe Soilcube, type: :model do
  it "links planttype_id by crop_name before save and supports pickCubes" do
    garden = create(:garden, length: 1, width: 1)
    prism = garden.prisms.first
    plant = create(:planttype, comname: "Spinach")

    cube = described_class.pickCubes(prism.id, 1).first
    cube.update!(crop_name: "Spinach")

    expect(cube.reload.planttype_id).to eq(plant.id)
  end
end
