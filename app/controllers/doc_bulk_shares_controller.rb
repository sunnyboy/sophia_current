# encoding: utf-8
class DocBulkSharesController < ApplicationController
  before_filter :authenticate_user_or_ad_hoc!

  include Doc::CommonShareRoutines
  include DocBulkActionsMixin

  def update
    authorize! :batch_share_docs, DocumentBase

    counters = {
      cannot_share_adhoc:       0,
      cannot_share:             0,
      adhoc_shared:             0,
      already_ad_hoc_shared:    0,
      shared:                   0,
      already_shared:           0,
      cannot_share_private_doc: 0
    }

    bulk_action do |docs|
      message, user, other_library = find_target_user_or_share_ad_hoc do |target_email, message|
        docs.each do |doc|
          case share = share_ad_hoc(@current_user, doc, target_email, message)
          when :already_adhoc_shared
            counters[:already_ad_hoc_shared] += 1
          when :cannot_share_private_doc
            counters[:cannot_share_private_doc] += 1
          when :cannot_share_adhoc
            counters[:cannot_share_adhoc] += 1
          else
            counters[:adhoc_shared] += 1
          end
        end

        if counters[:adhoc_shared] > 0
          flash[:notice] = 'shares.multiple.adhoc_shared'._(count: counters[:adhoc_shared], email: target_email)
        end

        form_error_messages [:already_ad_hoc_shared, :cannot_share_adhoc, :cannot_share_private_doc], counters
      end

      if user
        docs.each do |doc|
          case share = share_to_normal_user(@current_user, @current_library, doc, user, other_library, message)
          when :cannot_share_private_doc
            counters[:cannot_share_private_doc] += 1
          when :cannot_share
            counters[:cannot_share] += 1
          when :already_shared
            counters[:already_shared] += 1
          else
            counters[:shared] += 1
          end
        end

        if counters[:shared] > 0
          flash[:notice] = 'shares.multiple.shared'._(count: counters[:shared], user: user.name)
        end

        form_error_messages [:cannot_share_private_doc, :cannot_share, :already_shared], counters

      end
    end

    render json: { reload: true }
  end

  protected

  def form_error_messages(error_keys, counters)
    if error_keys.map { |k| counters[k] }.sum > 0

      flash[:alert] = error_keys.map do |k|
        if counters[k] > 0
          "shares.multiple.#{k}"._(count: counters[k])
        end
      end.compact.join(' ')

    end
  end
end
