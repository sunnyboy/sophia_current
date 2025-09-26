# encoding: utf-8
class HideColumnConfiguration < ActiveRecord::Base
  belongs_to :column_configurable, polymorphic: true
  belongs_to :library

  FIELDS = [
    :hide_sender,
    :hide_recipient,
    :hide_public_name,
    :hide_document_date,
    :hide_project,
    :hide_category,
    :hide_imported_at,
    # <new>
    :hide_reference,
    :hide_size,
    :hide_total_amount_brutto,
    :hide_total_amount_netto,
    :hide_total_payment_date_amount,
    # </new>
    :hide_secret_access_code,                # no filters for this
    :hide_uploader,                          # no filters for this
    :hide_filled,
    :hide_paid,
    :hide_bookable,
    :hide_booked,
    :hide_tag,                               # no filters for this
    :hide_explicit_deletion_request_present, # no filters for this
    :hide_move_deletion_request_present      # no filters for this
  ]

  HIDDEN_BY_DEFAULT = {
    hide_secret_access_code:                true,
    hide_uploader:                          true,
    hide_filled:                            true,
    hide_booked:                            true,
    hide_paid:                              true,
    hide_explicit_deletion_request_present: true,
    hide_move_deletion_request_present:     true
  }

  FIELDS_WITHOUT_HIDDEN_BY_DEFAULT = FIELDS - HIDDEN_BY_DEFAULT.keys

  def set(params)
    params.each do |k, v|
      if FIELDS.index(k.intern)
        send "#{k}=", v != '1'
      end
    end
  end

  def equals_to_defaults?
    FIELDS_WITHOUT_HIDDEN_BY_DEFAULT.map { |f| self.send(f) }.all?(&:blank?) &&
      HIDDEN_BY_DEFAULT.keys.map { |f| self.send(f) }.all? { |r| r }
  end

  def set!(params)
    self.set params
    if equals_to_defaults?
      destroy
    else
      save
    end
  end

  def belongs_to_user?(user)
    (self.column_configurable_type == 'User' && self.column_configurable == user) ||
      (self.column_configurable_type == 'SavedQueryShare' && self.column_configurable.user == user) ||
      (self.column_configurable_type == 'SavedQuery' && self.column_configurable.owned_by?(user))
  end

  def equal_settings_to?(another)
    FIELDS.each do |k|
      return unless self.send(k) == another.send(k)
    end

    true
  end
end

# == Schema Information
#
# Table name: hide_column_configurations
#
#  id                                     :integer          not null, primary key
#  column_configurable_type               :string(255)
#  column_configurable_id                 :integer
#  library_id                             :integer
#  hide_sender                            :boolean
#  hide_recipient                         :boolean
#  hide_public_name                       :boolean
#  hide_document_date                     :boolean
#  hide_project                           :boolean
#  hide_category                          :boolean
#  hide_imported_at                       :boolean
#  hide_secret_access_code                :boolean
#  hide_uploader                          :boolean
#  hide_filled                            :boolean
#  hide_paid                              :boolean
#  hide_booked                            :boolean
#  hide_tag                               :boolean
#  hide_reference                         :boolean
#  hide_size                              :boolean
#  hide_total_amount_brutto               :boolean
#  hide_total_amount_netto                :boolean
#  hide_total_payment_date_amount         :boolean
#  hide_bookable                          :boolean
#  hide_explicit_deletion_request_present :boolean
#  hide_move_deletion_request_present     :boolean
#
