require 'rails_helper'

RSpec.describe "Public pages", type: :request do
  describe "GET /" do
    it "renders the Farm AgriTech home page" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Farm AgriTech Computers and Farm IT Services")
      expect(response.body).to include("What is FAT IT?")
      expect(response.body).to include("Market Listings")
      expect(response.body).to include("PlantForm Introduction")
    end
  end

  describe "marketing and legal pages" do
    it "renders /pages/about" do
      get pages_about_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Farm Computing Service and Support")
      expect(response.body).to include("Leaders in Regenerative Farming")
    end

    it "renders /pages/contact" do
      get pages_contact_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("All Inqueries to D.R.B. Enterprises or Farm AgriTech")
      expect(response.body).to include("dbuckman@farm-agritech.com")
    end

    it "renders /pages/terms" do
      get pages_terms_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Welcome to Farm-Agritech.com")
      expect(response.body).to include("PRIVACY")
    end

    it "renders /pages/privacy" do
      get pages_privacy_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("What Personal Information About Customers Does Farm-AgriTech.com Gather?")
    end

    it "renders /pages/fatlsp and /pages/btcpay" do
      get pages_fatlsp_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Farm AgriTech Bitcoin Lightning services provider")

      get pages_btcpay_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Help Fund Farm AgriTech Startup")
    end
  end

  describe "public marketplace and garden catalog" do
    it "renders /listings and all category pages" do
      get listings_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("AgriTech and Market Garden Products")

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
