# frozen_string_literal: true

require "rails_helper"

RSpec.describe MessageMailer, type: :mailer do
  it "#deliver_later" do
    Sidekiq::Testing.fake!

    expect {
      MessageMailer.new_message(users(:admin), messages(:conversation_reply)).deliver_later
    }.to change { Sidekiq::Worker.jobs.size }.by(1)
  end
end
