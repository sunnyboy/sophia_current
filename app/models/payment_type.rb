# encoding: utf-8
class PaymentType < ActiveRecord::Base
  belongs_to :library, inverse_of: :payment_types

  has_many :payments, inverse_of: :payment_type

  PREDEFINED = ['cash', 'bank transfer', 'cleared', 'credit card', 'debit card', 'paypal']

  def self.for_library(library)
    all = library.payment_types

    names = all.map(&:name)

    all + PREDEFINED
      .reject { |predef_name| names.index predef_name }
      .map { |predef_name| library.payment_types.create(name: predef_name) }
  end
end

# == Schema Information
#
# Table name: payment_types
#
#  id         :integer          not null, primary key
#  name       :string(255)
#  library_id :integer
#  created_at :datetime         not null
#  updated_at :datetime         not null
#
