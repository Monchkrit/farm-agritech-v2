CarrierWave.configure do |config|
  if Rails.env.test?
    config.storage = :file
    config.enable_processing = false
    config.root = Rails.root.join("tmp/uploads")
  elsif ENV["AWS_ACCESS_KEY"].present?
    config.fog_provider = "fog/aws"
    config.fog_credentials = {
      provider:               'AWS',
      aws_access_key_id:      ENV["AWS_ACCESS_KEY"],
      aws_secret_access_key:   ENV["AWS_SECRET_KEY"],
    }
    config.fog_directory =    ENV["AWS_BUCKET"]
  else
    config.storage = :file
  end
end