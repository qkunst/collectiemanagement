# frozen_string_literal: true

class RinseAndCleanWorker
  include Sidekiq::Worker

  sidekiq_options retry: true, backtrace: true, queue: :qkunst_background

  def perform
    Cluster.remove_all_without_works
    Artist.destroy_all_empty_artists!
    Work.update_artist_name_rendered!
    Artist.destroy_all_artists_with_no_name_that_have_works_that_already_belong_to_artists_with_a_name!
    Artist.collapse_by_name!({only_when_created_at_date_is_equal: true})
    # TODO test: Artist.collapse_by_rkd_artist!
    CachedApi.purge
  end
end
