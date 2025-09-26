require 'spec_helper'

describe DocumentAmount do

  it { should belong_to(:document)}
  it { should belong_to(:project)}


  describe '#remove_empty_for' do

    let!(:document){FactoryGirl.create(:document)}

    before  do
      document.document_amounts.create
      document.document_amounts.create(note: 'a note')
    end


    it 'document has document_amounts' do
      document.document_amounts.count.should == 2
    end

    it 'removes empty document_amounts' do
      DocumentAmount.remove_empty_for document
      document.document_amounts.count.should == 1
    end

  end


  describe 'a blank VAT when netto or amunt is specified' do

    let!(:document){FactoryGirl.create(:document)}

    before  do
      document.document_amounts.create(netto: 1)
      document.document_amounts.create(netto: 1, note: 'a note')
    end


    it 'vat should be 0 if not specified' do
      document.document_amounts[0].vat.should == 0
    end


  end


end

# == Schema Information
#
# Table name: document_amounts
#
#  id          :integer          not null, primary key
#  amount      :decimal(10, 2)
#  vat         :integer
#  netto       :decimal(10, 2)
#  project_id  :integer
#  description :string(255)
#  note        :string(255)
#  document_id :integer
#  created_at  :datetime         not null
#  updated_at  :datetime         not null
#

