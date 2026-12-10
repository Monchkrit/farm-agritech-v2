require 'rails_helper'

RSpec.describe Accounting, type: :model do
  it "records job line items and calculates time spent" do
    start_at = Time.zone.parse("2019-09-07 08:00:00")
    finish_at = Time.zone.parse("2019-09-07 09:30:00")
    record = described_class.new

    expect(record.time_spent(start_at, finish_at)).to eq(1.5)
    expect {
      record.list_job(1, 2, start_at, finish_at, 3, 4)
    }.to change(described_class, :count).by(1)
  end

  it "sums job durations for an enrollment and garden" do
    garden = create(:garden)
    gardener = create(:user)
    farmer = garden.user
    enrollment = create(:enrollment, user: gardener, garden: garden)
    start_at = Time.zone.parse("2019-09-07 08:00:00")
    finish_at = Time.zone.parse("2019-09-07 10:15:00")
    create(:job, garden_id: garden.id, user: gardener, gardener: gardener, farmer: farmer, start_time: start_at, finish_time: finish_at)

    expect(described_class.time_sum(enrollment, garden.id)).to eq(2.25)
  end
end
