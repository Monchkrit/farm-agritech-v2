# This file should contain all the record creation needed to seed the database with its default values.
# The data can then be loaded with the rails db:seed command (or created alongside the database with db:setup).
#
# Examples:
#
#   movies = Movie.create([{ name: 'Star Wars' }, { name: 'Lord of the Rings' }])
#   Character.create(name: 'Luke', movie: movies.first)

if Rails.env.development?
  admin_email = ENV.fetch("DEV_ADMIN_EMAIL", "admin@plantform.local")
  admin_password = ENV.fetch("DEV_ADMIN_PASSWORD", "password123")

  User.find_or_create_by!(email: admin_email) do |user|
    user.first_name = "Admin"
    user.last_name = "User"
    user.password = admin_password
    user.password_confirmation = admin_password
    user.admin = true
  end.update!(admin: true)
end
