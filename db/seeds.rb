# Seed data is managed by User#seed_default_categories! called on first OAuth login.
# This seed file is for development convenience only.

if Rails.env.development?
  user = User.find_or_create_by!(provider: "google_oauth2", uid: "dev_user_001") do |u|
    u.name = "Dr. Murilo (Dev)"
    u.email = "dev@plantaomed.local"
    u.notify_self = true
    u.notify_push = false
    u.notify_email = false
  end

  user.seed_default_categories!

  # Sample workplaces
  %w[Grajaú Sorocabana Lefort Brigadeiro Bela\ Vista].each do |name|
    user.workplaces.find_or_create_by!(name: name) do |w|
      w.color = %w[#3B82F6 #10B981 #F59E0B #EF4444 #8B5CF6].sample
    end
  end

  puts "Dev seed complete: user=#{user.email}, #{user.workplaces.count} workplaces, #{user.categories.count} categories"
end
