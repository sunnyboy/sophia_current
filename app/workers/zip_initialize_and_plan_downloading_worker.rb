# encoding: utf-8
class ZipInitializeAndPlanDownloadingWorker
  include Sidekiq::Worker

  sidekiq_options retry: 1, queue: :sophia_default

  def perform(zip_request_id)
    ZipRequest.initialize_and_plan_downloading zip_request_id
  end
end
