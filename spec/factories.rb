FactoryBot.define do
  factory :user do
    sequence :email do |n|
      "person#{n}@example.com"
    end
    first_name { "John" }
    last_name { "Doe" }
    password { "secretPassword" }
    password_confirmation { "secretPassword" }

    trait :admin do
      admin { true }
    end
  end

  factory :garden do
    title { "Test Garden" }
    gardtype { "Community" }
    description { "Field" }
    street { "123 Farm Rd" }
    city { "Greenfield" }
    state { "CA" }
    zipcode { "93927" }
    length { 2 }
    width { 2 }
    association :user
  end

  factory :listing do
    name { "Heirloom Tomatoes" }
    description { "Fresh organic tomatoes" }
    product_type { "Vegetable" }
    weight { 2 }
    market_date { 1.day.from_now }
    price { 10.00 }
    picture { Rack::Test::UploadedFile.new(Rails.root.join("app/assets/images/PlantFormFlav.jpg"), "image/jpeg") }
    street { "123 Farm Rd" }
    city { "Greenfield" }
    state { "CA" }
    zipcode { "93927" }
    telephone { "831-555-0100" }
    maxorder { 5 }
    user_id { create(:user).id }
  end

  factory :order do
    street { "456 Buyer Ln" }
    city { "Greenfield" }
    zipcode { "93927" }
    state { "CA" }
    association :buyer, factory: :user
    association :farmer, factory: :user
    association :listing
  end

  factory :enrollment do
    association :user
    association :garden
  end

  factory :job do
    name { "Water" }
    association :user
    association :gardener, factory: :user
    association :farmer, factory: :user
    garden_id { create(:garden).id }
    start_time { "2019-09-07 08:13:30" }
    finish_time { "2019-09-07 09:13:30" }
    status { false }
  end

  factory :accounting do
    garden { 1 }
    job { "Water" }
    start_time { "2019-09-07 08:13:30" }
    finish_time { "2019-09-07 09:13:30" }
    farmer_id { 1 }
    gardener_id { 1 }
  end

  factory :planttype do
    botname { "Solanum lycopersicum" }
    comname { "Tomato" }
    variety { "Roma" }
    growtype { "Annual" }
    add_attribute(:method) { "Direct Seed" }
    wks_blf { "4" }
    sowdepth { "0.25" }
    space { "18" }
    life { "Annual" }
    light { "Full Sun" }
    comt1 { "Warm season" }
    comt2 { "Stake plants" }
  end

  factory :soil do
    musym { "AaA" }
    muname { "Salinas clay loam" }
    nirrcapcl { 1 }
    irrcapcl { 1 }
  end

  factory :phmuszipcode do
    zipcode { "93927" }
    zone { "9a" }
    trange { "20 to 25" }
    zonetitle { "9a: 20 to 25 F" }
  end
end
