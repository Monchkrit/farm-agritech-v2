require 'rails_helper'

RSpec.describe "Authentication flows", type: :request do
  describe "sign up" do
    it "renders the sign up page" do
      get new_user_registration_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Sign up")
    end

    it "registers a user with permitted first_name and last_name" do
      expect {
        post user_registration_path, params: {
          user: {
            first_name: "Jane",
            last_name: "Farmer",
            email: "jane@example.com",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      }.to change(User, :count).by(1)

      user = User.find_by!(email: "jane@example.com")
      expect(user.first_name).to eq("Jane")
      expect(user.last_name).to eq("Farmer")
      expect(response).to redirect_to(root_path)
    end

    it "does not register a user when first_name is missing" do
      expect {
        post user_registration_path, params: {
          user: {
            first_name: "",
            last_name: "Farmer",
            email: "noname@example.com",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      }.not_to change(User, :count)
    end
  end

  describe "sign in and sign out" do
    let!(:user) { create(:user, email: "login@example.com", password: "secretPassword", password_confirmation: "secretPassword") }

    it "renders the log in page" do
      get new_user_session_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Log in")
    end

    it "signs in with valid credentials and signs out" do
      post user_session_path, params: {
        user: { email: user.email, password: "secretPassword" }
      }
      expect(response).to redirect_to(root_path)

      get new_garden_path
      expect(response).to have_http_status(:ok)

      delete destroy_user_session_path
      expect(response).to redirect_to(root_path)

      get new_garden_path
      expect(response).to redirect_to(new_user_session_path)
    end

    it "does not sign in with an invalid password" do
      post user_session_path, params: {
        user: { email: user.email, password: "wrongPassword" }
      }

      get new_garden_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "admin privileges" do
    it "allows an admin user to sign in and access another user's garden" do
      owner = create(:user)
      other_garden = create(:garden, user: owner)
      admin = create(:user, :admin)

      sign_in admin
      get garden_path(other_garden)
      expect(response).to have_http_status(:ok)
    end
  end

  describe "listing and order authorization" do
    let!(:owner) { create(:user) }
    let!(:other_user) { create(:user) }
    let!(:admin) { create(:user, :admin) }
    let!(:listing) { create(:listing, user_id: owner.id) }

    it "redirects unauthenticated DELETE /listings/:id to sign in" do
      delete listing_path(listing)
      expect(response).to redirect_to(new_user_session_path)
    end

    it "forbids a non-owner from editing, updating, or destroying another user's listing" do
      sign_in other_user

      get edit_listing_path(listing)
      expect(response).to have_http_status(:forbidden)

      patch listing_path(listing), params: { listing: { name: "Hacked" } }
      expect(response).to have_http_status(:forbidden)

      expect {
        delete listing_path(listing)
      }.not_to change(Listing, :count)
      expect(response).to have_http_status(:forbidden)
    end

    it "allows the listing owner and admins to edit and destroy listings" do
      sign_in owner
      get edit_listing_path(listing)
      expect(response).to have_http_status(:ok)
      sign_out owner

      sign_in admin
      get edit_listing_path(listing)
      expect(response).to have_http_status(:ok)

      expect {
        delete listing_path(listing)
      }.to change(Listing, :count).by(-1)
    end

    it "forbids a non-participant from updating an order" do
      buyer = create(:user)
      order = create(:order, buyer: buyer, farmer: owner, listing: listing)

      sign_in other_user
      patch listing_order_path(listing, order), params: { order: { verified: true } }
      expect(response).to have_http_status(:forbidden)
      expect(order.reload.verified).not_to eq(true)
    end
  end

  describe "protected routes" do
    it "redirects unauthenticated requests to sign in" do
      [new_garden_path, farmer_path, sales_path, purchases_path].each do |path|
        get path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end
end
