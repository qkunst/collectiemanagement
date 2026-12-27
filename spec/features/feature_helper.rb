# frozen_string_literal: true

require "rails_helper"

module FeatureHelper
  def login user_or_email_address, password = "password"
    user = user_or_email_address.is_a?(User) ? user_or_email_address : User.find_by_email(user_or_email_address)

    if user.oauth_provider
      oauth_login(user_or_email_address)
    else
      password_login(user_or_email_address, password)
    end
  end

  def password_login user_or_email_address, password = "password"
    email_address = user_or_email_address.is_a?(User) ? user_or_email_address.email : user_or_email_address

    visit root_path
    first(".large-12.columns .button").click
    fill_in("E-mailadres", with: email_address)
    fill_in("Wachtwoord", with: password)
    first("#new_user input[type=submit]").click
  end

  def oauth_login user_or_email_address
    user = user_or_email_address.is_a?(User) ? user_or_email_address : User.find_by_email(user_or_email_address)

    oauth_provider = user.oauth_provider&.to_sym || :google_oauth2
    oauth_subject = user.oauth_subject || (rand * 100000).to_i

    # email_address = user_or_email_address.is_a?(User) ? user_or_email_address.email : user_or_email_address
    OmniAuth.config.mock_auth[oauth_provider] = OmniAuth::AuthHash.new({
      provider: oauth_provider,
      uid: oauth_subject,
      sub: oauth_subject,
      iss: "https://accounts.google.com",
      info: {
        email: user.email,
        email_verified: true,
        name: user.name,
        hd: "qkunst.nl"
      },
      extra: {
        id_info: {
          hd: "qkunst.nl"
        }
      }
    })

    visit users_oauth_url
    click_on("Ga verder met uw Google account")
  end

  def signout
    click_on "Uitloggen"
  end

  def email_to_role email
    name = email.gsub("@murb.nl", "").gsub("test", "").gsub(/[-_]/, " ").gsub("@internet.nl", "").gsub("qkunst", "QKunst").gsub("admin user", "administrator")
    "as #{name}"
  end
end
