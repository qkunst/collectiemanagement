# frozen_string_literal: true

require "rails_helper"

RSpec.describe Works::XlsxResponse, type: :request do
  let(:user) { users(:admin) }

  describe "GET /collections/:id/works.xlsx" do
    it "should not be able to get the file when not signed in" do
      collection = collections(:collection1)
      get collection_works_path(collection, format: :xlsx)
      expect(response).to have_http_status(401)
    end

    it "should be able to get the file when signed in" do
      collection = collections(:collection1)
      sign_in user
      get collection_works_path(collection, format: :xlsx)
      expect(response).to have_http_status(200)
      expect(response.media_type).to eq("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet")
    end

    context(:facility_manager) do
      it "should not be able to get the file" do
        collection = collections(:collection1)
        sign_in users(:facility_manager)
        get collection_works_path(collection, format: :xlsx)
        expect(response).not_to have_http_status(200)
      end
    end
  end
end
