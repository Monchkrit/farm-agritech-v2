require 'rails_helper'

RSpec.describe Job, type: :model do
  it "is valid with user, gardener, and farmer" do
    expect(create(:job)).to be_valid
  end

  it "requires user, gardener, and farmer associations" do
    expect(build(:job, user: nil)).not_to be_valid
    expect(build(:job, gardener: nil)).not_to be_valid
    expect(build(:job, farmer: nil)).not_to be_valid
  end
end
