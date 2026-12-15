# frozen_string_literal: true

require "rails_helper"

RSpec.describe Works::PdfResponse, type: :request do
  let(:user) { users(:admin) }

  describe "GET /collections/:id/works.pdf" do
    let(:as) { nil }
    let(:get_index) do
      sign_in user if user
      get collection_works_path(collections(:collection1), as: as, format: :pdf)
    end

    it "replies with a PDF will be created message" do
      get_index

      follow_redirect!
      expect(response).to have_http_status(200)
      expect(response.body).to match "De PDF wordt voorbereid"
    end

    it "schedules" do
      expect { get_index }.to change { Sidekiq::Worker.jobs.size }.by(1)
    end

    context "as=title_labels" do
      let(:as) { "title_labels" }

      it "generates directly when as_labels" do
        get_index

        expect(response).to have_http_status(200)
        expect(response.content_type).to eq "application/pdf"
        expect(response.headers["Content-Disposition"]).to match(/filename="titels Collection 1.pdf"/)
      end
    end
  end
end
