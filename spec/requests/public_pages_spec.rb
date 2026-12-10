require 'rails_helper'

RSpec.describe "Public pages", type: :request do
  describe "GET /" do
    it "renders the Farm AgriTech home page without marketing or contact sections" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Market Listings")
      expect(response.body).to include("PlantForm Introduction")
      expect(response.body).to include("FAT-Logo-Web")
      expect(response.body).to include("ManInField")
      expect(response.body).not_to include("Farm AgriTech Computers and Farm IT Services")
      expect(response.body).not_to include("What is FAT IT?")
      expect(response.body).not_to include("Farm AgriTech Bitcoin Services")
      expect(response.body).not_to include("FAT Funding")
      expect(response.body).not_to include("googletagmanager")
      expect(response.body).not_to include("gtag")
      expect(response.body).not_to include("pages/contact")
      expect(response.body).not_to include("pages/about")
      expect(response.body).not_to include("pages/fatlsp")
    end

    it "renders the signed-in header without About Us or Contact Us links" do
      user = create(:user)
      sign_in user
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Terms and Conditions")
      expect(response.body).to include("Privacy Notice")
      expect(response.body).not_to include("About Us")
      expect(response.body).not_to include("Contact Us")
    end
  end

  describe "removed marketing/contact routes and legal pages" do
    it "does not route removed marketing and contact pages" do
      ["/pages/about", "/pages/contact", "/pages/fatlsp", "/pages/btcpay"].each do |path|
        expect { get path }.to raise_error(ActionController::RoutingError)
      end
    end

    it "renders /pages/terms without contact or entity info" do
      get pages_terms_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("PRIVACY")
      expect(response.body).not_to include("D.R.B. Enterprises")
      expect(response.body).not_to include("P.O. Box")
      expect(response.body).not_to include("97332")
      expect(response.body).not_to include("Charlotte")
      expect(response.body).not_to include("farm-agritech.com.net")
    end

    it "renders /pages/privacy without third-party advertising or 800 number text" do
      get pages_privacy_path
      expect(response).to have_http_status(:ok)
      expect(response.body).not_to include("third-party advertising")
      expect(response.body).not_to include("800 number")
    end
  end

  describe "public marketplace and garden catalog" do
    it "renders /listings and all category pages" do
      get listings_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("AgriTech and Market Garden Products")
      expect(response.body).not_to include("gtag")

      [
        agritechs_path,
        vegetables_path,
        fruits_path,
        herbs_path,
        flowers_path,
        indoor_plants_path,
        outdoor_plants_path,
        trees_path
      ].each do |path|
        get path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include("Sort:")
      end
    end

    it "renders /gardener/gardens" do
      get gardener_gardens_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Gardens Online")
    end
  end
end
