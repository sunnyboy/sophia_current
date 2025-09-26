# encoding: utf-8
class SendZipLinkMailWorker
  include Sidekiq::Worker

  sidekiq_options retry: 3, queue: :emailing

  def perform(zip_request_id, recipient_id)
    zip_request = ZipRequest.find(zip_request_id)
    recipient = User.find(recipient_id)

    ZipRequest.send_link_of_zip_to_user(zip_request, recipient)
  end
end
