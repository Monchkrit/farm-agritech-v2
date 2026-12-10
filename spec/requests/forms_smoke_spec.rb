require 'rails_helper'

RSpec.describe "Forms smoke tests", type: :request do
  describe "listing city search form" do
    it "filters listings by city" do
      create(:listing, name: "Greenfield Kale", city: "Greenfield")
      create(:listing, name: "Salinas Lettuce", city: "Salinas")

      get listings_path, params: { search: "Greenfield" }
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Greenfield Kale")
      expect(response.body).not_to include("Salinas Lettuce")
    end
  end

  describe "garden creation form" do
    let(:user) { create(:user) }

    before { sign_in user }

    it "renders the new garden form" do
      get new_garden_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Add a New Garden")
    end

    it "creates a garden with valid params and redirects" do
      expect {
        post gardens_path, params: {
          garden: {
            title: "Community Plot",
            gardtype: "Community",
            description: "Field",
            street: "123 Farm Rd",
            city: "Greenfield",
            state: "CA",
            zipcode: "93927",
            length: 2,
            width: 2
          }
        }
      }.to change(Garden, :count).by(1)

      garden = Garden.last
      expect(garden.rows.count).to eq(2)
      expect(garden.prisms.count).to eq(4)
      expect(garden.soilcubes.count).to eq(16)
      expect(response).to redirect_to(garden_path(garden))
    end

    it "returns 422 unprocessable entity for invalid params" do
      expect {
        post gardens_path, params: {
          garden: {
            title: "Too Big",
            street: "123 Farm Rd",
            city: "Greenfield",
            state: "CA",
            zipcode: "93927",
            length: 99,
            width: 2
          }
        }
      }.not_to change(Garden, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "listing creation form" do
    let(:user) { create(:user) }
    let!(:garden) { create(:garden, user: user) }

    before { sign_in user }

    it "renders new listing form and creates a listing with image upload" do
      get new_listing_path
      expect(response).to have_http_status(:ok)

      image = Rack::Test::UploadedFile.new(
        Rails.root.join("app/assets/images/PlantFormFlav.jpg"),
        "image/jpeg"
      )

      expect {
        post listings_path, params: {
          listing: {
            name: "Organic Carrots",
            description: "Sweet crunchy carrots",
            product_type: "Vegetable",
            weight: 3,
            market_date: 2.days.from_now,
            price: 10.00,
            maxorder: 4,
            street: "123 Farm Rd",
            city: "Greenfield",
            state: "CA",
            zipcode: "93927",
            telephone: "831-555-0199",
            picture: image
          }
        }
      }.to change(Listing, :count).by(1)

      listing = Listing.last
      expect(listing.user_id).to eq(user.id)
      expect(listing.price.to_f).to be_within(0.001).of(10.00)
      expect(response).to redirect_to(listing_path(listing))
    end

    it "renders agritech listing form and FAT PC show page for admin" do
      admin = create(:user, :admin)
      sign_in admin

      get new_listing_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("FATSupport Cost 1 Year")

      pc = create(
        :listing,
        user_id: admin.id,
        product_type: "FAT PC",
        unitid: "FAT-001",
        warranty_length: 3,
        fatsupportcost1yr: 600,
        cpu: "Ryzen 7",
        core_count: 8,
        ram: 32,
        memory_type: "DDR5",
        hdgigs: 1000,
        hdtype: "NVMe",
        opticaldrive: "None",
        video: "Integrated",
        videoint: "HDMI"
      )
      get listing_path(pc)
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Unit ID: FAT-001")
      expect(response.body).to include("Ryzen 7")
    end
  end

  describe "order submission form" do
    let(:farmer) { create(:user) }
    let(:buyer) { create(:user) }
    let!(:listing) { create(:listing, user_id: farmer.id, maxorder: 5) }

    before { sign_in buyer }

    it "renders order form, creates order with county, sends mail, and shows reserve page" do
      get new_listing_order_path(listing)
      expect(response).to have_http_status(:ok)

      expect {
        post listing_orders_path(listing), params: {
          order: {
            street: "456 Buyer Ln",
            city: "Charlotte",
            state: "NC",
            zipcode: "28277",
            county: "Mecklenburg"
          }
        }
      }.to change(Order, :count).by(1)

      order = Order.last
      expect(order.buyer_id).to eq(buyer.id)
      expect(order.farmer_id).to eq(farmer.id)
      expect(order.county).to eq("Mecklenburg")
      expect(listing.reload.maxorder).to eq(4)
      expect(response).to redirect_to(listing_order_path(listing, order))

      follow_redirect!
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Reserve Here")
    end
  end

  describe "enrollment submission" do
    let(:gardener) { create(:user, first_name: "Alice", last_name: "Grower") }
    let(:garden) { create(:garden) }

    before { sign_in gardener }

    it "enrolls the user in the garden and copies user names" do
      expect {
        post garden_enrollments_path(garden)
      }.to change(Enrollment, :count).by(1)

      enrollment = Enrollment.last
      expect(enrollment.first_name).to eq("Alice")
      expect(enrollment.last_name).to eq("Grower")
      expect(response).to redirect_to(gardener_garden_path(garden))
    end
  end
end
