require 'spec_helper'

describe Payment do
    it { should belong_to(:payment_type)}
    it { should belong_to(:document)}
    it { should belong_to(:contact)}


    describe '#remove_empty_for' do

      let!(:document){FactoryGirl.create(:document)}

      before  do
        document.payments.create
        payment =  document.payments.build
        payment.note = 'a note'
        payment.save
      end

      it 'document has payments' do
        document.payments.count.should == 2
      end

      it 'removes empty payments' do
        Payment.remove_empty_for document
        document.payments.count.should == 1
      end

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

