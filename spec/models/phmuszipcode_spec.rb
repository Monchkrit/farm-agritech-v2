require 'rails_helper'

RSpec.describe Phmuszipcode, type: :model do
  it "creates valid hardiness zone records" do
    zip = create(:phmuszipcode)
    expect(zip).to be_valid
    expect(zip.zipcode).to eq("93927")
  end
end
