require 'rails_helper'

RSpec.describe User, type: :model do
  it "is valid with valid attributes and defaults admin to false" do
    user = build(:user)
    expect(user).to be_valid
    expect(user.admin?).to be(false)
    expect(build(:user, :admin).admin?).to be(true)
  end

  it "requires first_name, last_name, email, and password" do
    expect(build(:user, first_name: nil)).not_to be_valid
    expect(build(:user, last_name: nil)).not_to be_valid
    expect(build(:user, email: nil)).not_to be_valid
    expect(build(:user, password: nil)).not_to be_valid
  end

  it "has expected associations and enrolled_in? helper" do
    user = create(:user)
    garden = create(:garden)

    expect(user.enrolled_in?(garden)).to be(false)
    create(:enrollment, user: user, garden: garden)
    expect(user.reload.enrolled_in?(garden)).to be(true)
    expect(user.enrolled_gardens).to include(garden)
    expect(User.reflect_on_association(:sales).options[:foreign_key]).to eq("farmer_id")
    expect(User.reflect_on_association(:purchases).options[:foreign_key]).to eq("buyer_id")
  end
end
