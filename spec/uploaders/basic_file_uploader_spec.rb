# frozen_string_literal: true

require "rails_helper"

RSpec.describe BasicFileUploader, type: :model do
  describe "callbacks" do
  end

  describe "instance methods" do
    subject { messages(:old_message_with_attachment).attachment }

    it "has a url" do
      expect(subject.url).to eq("/uploads/message/attachment/#{subject.model.id}/test.pdf")
    end
  end

  describe "class methods" do
  end
end
