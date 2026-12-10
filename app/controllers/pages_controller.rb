class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:about, :contact, :terms, :privacy, :fatlsp, :btcpay]
  def about
  end

  def contact
  end

  def terms
  end

  def privacy
  end

  def fatlsp
  end

  def btcpay
  end
end
