# frozen_string_literal: true

require_relative "feature_helper"

RSpec.feature "Signin in and out (QSECIMP0011)" do
  let(:user) { users(:qkunst) }
  include FeatureHelper

  let(:google_button_text) { "Ga verder met uw Google account" }
  let(:microsoft_button_text) { "Ga verder met uw Microsoft account" }

  it "should sign in a regular user using password login" do
    password_login(user)
    expect(page.body).to match("Succesvol ingelogd")
  end

  it "should not throw an error when the user does not exist at all" do
    visit root_path
    first(".large-12.columns .button").click
    fill_in("E-mailadres", with: "email_address")
    fill_in("Wachtwoord", with: "password")
    first("#new_user input[type=submit]").click
    expect(page.find(".callout.alert").text).to match("Ongeldig e-mailadres of wachtwoord.")
  end

  it "shouldn't reveal existence of an account [QSECIMP0074]" do
    password_login(user, "WrongPassword")
    expect(page.body).not_to match("Succesvol ingelogd")
    existing_user_response = page.find(".callout.alert").text
    expect(existing_user_response).to match("Ongeldig e-mailadres of wachtwoord.")

    password_login("nonexisting@example.com", "WrongPassword")
    expect(page.find(".callout.alert").text).to eq(existing_user_response)
  end

  it "tracks last sign in in user object [QSECIMP0016]" do
    original_current_sign_in_at = user.current_sign_in_at
    password_login(user)
    new_current_sign_in_at = User.find(user.id).current_sign_in_at
    expect(new_current_sign_in_at.to_i).to be > original_current_sign_in_at.to_i
  end

  it "tracks last sign in in user object [QSECIMP0016]" do
    expect {
      password_login(user)
    }.to change(user.versions, :count).from(0).to(1)
  end

  it "should not expose the user's existence [QSECIMP0074]" do
    password_login(user, "WrongPassword")
    expect(page.body).not_to match("Succesvol ingelogd")
    existing_user_response = page.find(".callout.alert").text
    expect(existing_user_response).to match("Ongeldig e-mailadres of wachtwoord.")

    password_login(users(:admin))
    expect(page.text).to match("Indien u bent geautoriseerd kunt u inloggen met Google om toegang te krijgen tot de collectie van uw organisatie.")
  end

  context "admin" do
    let(:user) { users(:admin) }
    it "should allow oauth login as admin user" do
      oauth_login(user)
      expect(page.body).to match("Succesvol geautoriseerd met een Google account")
      expect(page.body).not_to match("Ongeldig e-mailadres of wachtwoord")
    end

    it "should not allow password login as admin user" do
      password_login(user)
      expect(page.body).not_to match("Succesvol ingelogd")
      expect(page.text).to match("Indien u bent geautoriseerd kunt u inloggen met Google om toegang te krijgen tot de collectie van uw organisatie.")
    end

    it "should not allow password login as admin user" do
      password_login(user)
      expect(page.text).to match(google_button_text)
      expect(page.text).not_to match(microsoft_button_text)
    end
  end

  it "/users/oauth should allow for logging in with both Google and Microsoft" do
    visit "/users/oauth"
    expect(page.text).to match(google_button_text)
    expect(page.text).to match(microsoft_button_text)
  end

  it "should allow oauth login as never oauthed admin user" do
    user = users(:supposed_admin_without_oauth)
    expect(user.oauth_provider).to eq(nil)
    expect(user.oauth_subject).to eq(nil)

    oauth_login(user)
    expect(page.body).to match("Succesvol geautoriseerd met een Google account")
    expect(page.body).not_to match("U dient in te loggen met de inlogmethode van uw organisatie")
    user.reload
    expect(user.oauth_provider).to eq("google_oauth2")
    expect(user.domain).to eq("qkunst.nl")
    expect(user.oauth_subject).not_to eq(nil)
  end
end
