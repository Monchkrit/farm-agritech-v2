require 'rails_helper'

RSpec.describe Enrollment, type: :model do
  it "belongs to user and garden and populates names before save" do
    user = create(:user, first_name: "Maria", last_name: "Lopez")
    garden = create(:garden)
    enrollment = create(:enrollment, user: user, garden: garden)

    expect(enrollment.first_name).to eq("Maria")
    expect(enrollment.last_name).to eq("Lopez")
  end

  it "requires user and garden" do
    expect(build(:enrollment, user: nil)).not_to be_valid
    expect(build(:enrollment, garden: nil)).not_to be_valid
  end
end
