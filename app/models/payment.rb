# encoding: utf-8
class Payment < ActiveRecord::Base
  belongs_to :document, class_name: 'DocumentBase', foreign_key: 'document_id', inverse_of: :payments

  belongs_to :payment_type, inverse_of: :payments
  belongs_to :contact

  attr_accessible :document, :payment_type

  def self.remove_empty_for(document)
    sql = %!
      delete from payments
      where
      document_id = #{document.id}
      and `payment_type_id` is null
      and `contact_id` is null
      and `paid_on` is null
      and (`amount` is null or amount = 0)
      and trim(ifnull(`note`, '')) = '' ; !

    connection.execute sql
  end
end

# == Schema Information
#
# Table name: payments
#
#  id              :integer          not null, primary key
#  payment_type_id :integer
#  paid_on         :date
#  amount          :decimal(8, 2)
#  note            :string(255)
#  document_id     :integer
#  created_at      :datetime         not null
#  updated_at      :datetime         not null
#  contact_id      :integer
#
