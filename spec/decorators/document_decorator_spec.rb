require 'spec_helper'

describe DocumentDecorator do

  it 'filled_custom_filter' do
    DocumentDecorator.filled_custom_filter.should ==
      [["documents.badges.filled.not_filled", 0],
       ["documents.badges.filled.partially_filled", 1],
       ["documents.badges.filled.filled", 2]]
  end

  it 'paid_custom_filter' do
    DocumentDecorator.paid_custom_filter.should ==
      [["documents.badges.paid.no_amounts", 0],
       ["documents.badges.paid.overpaid", 1],
       ["documents.badges.paid.paid", 2],
       ["documents.badges.paid.not_paid", 3],
       ["documents.badges.paid.partially_paid", 4]]
  end

  it 'booked_custom_filter' do
    DocumentDecorator.booked_custom_filter.should ==
      [["documents.badges.booked.not_booked", 0], ["documents.badges.booked.booked", 1]]
  end

  it 'localized_filled_custom_autocompletion' do
    DocumentDecorator.localized_filled_custom_autocompletion.should ==
      [{:id=>0, :name=>"Not filled", :value=>"Not filled"},
       {:id=>1, :name=>"Partially filled", :value=>"Partially filled"},
       {:id=>2, :name=>"Filled", :value=>"Filled"}]
  end

  it 'localized_booked_custom_autocompletion' do
    DocumentDecorator.localized_booked_custom_autocompletion.should ==
      [{:id=>0, :name=>"Not booked", :value=>"Not booked"},
        {:id=>1, :name=>"Booked", :value=>"Booked"}]
  end

  it 'localized_paid_custom_autocompletion' do
    DocumentDecorator.localized_paid_custom_autocompletion.should ==
      [{:id=>0, :name=>"No amount", :value=>"No amount"},
        {:id=>1, :name=>"Overpaid", :value=>"Overpaid"},
        {:id=>2, :name=>"Paid", :value=>"Paid"},
        {:id=>3, :name=>"Not paid", :value=>"Not paid"},
        {:id=>4, :name=>"Partially paid", :value=>"Partially paid"}]
  end

  it 'filled_code_to_label' do
    DocumentDecorator.filled_code_to_label(0).should   == 'documents.badges.filled.not_filled'
    DocumentDecorator.filled_code_to_label('0').should == 'documents.badges.filled.not_filled'
    DocumentDecorator.filled_code_to_label(1).should   == 'documents.badges.filled.partially_filled'
    DocumentDecorator.filled_code_to_label('1').should == 'documents.badges.filled.partially_filled'
    DocumentDecorator.filled_code_to_label(2).should   == 'documents.badges.filled.filled'
    DocumentDecorator.filled_code_to_label('2').should == 'documents.badges.filled.filled'
  end

  it 'booked_code_to_label' do
    DocumentDecorator.booked_code_to_label(0).should     == 'documents.badges.booked.not_booked'
    DocumentDecorator.booked_code_to_label('0').should   == 'documents.badges.booked.not_booked'
    DocumentDecorator.booked_code_to_label(false).should == 'documents.badges.booked.not_booked'
    DocumentDecorator.booked_code_to_label(nil).should   == 'documents.badges.booked.not_booked'
    DocumentDecorator.booked_code_to_label(1).should     == 'documents.badges.booked.booked'
    DocumentDecorator.booked_code_to_label('1').should   == 'documents.badges.booked.booked'
    DocumentDecorator.booked_code_to_label(true).should  == 'documents.badges.booked.booked'
  end

  it 'paid_code_to_label' do
    DocumentDecorator.paid_code_to_label(0).should   == 'documents.badges.paid.no_amounts'
    DocumentDecorator.paid_code_to_label('0').should == 'documents.badges.paid.no_amounts'
    DocumentDecorator.paid_code_to_label(1).should   == 'documents.badges.paid.overpaid'
    DocumentDecorator.paid_code_to_label('1').should == 'documents.badges.paid.overpaid'
    DocumentDecorator.paid_code_to_label(2).should   == 'documents.badges.paid.paid'
    DocumentDecorator.paid_code_to_label('2').should == 'documents.badges.paid.paid'
    DocumentDecorator.paid_code_to_label(3).should   == 'documents.badges.paid.not_paid'
    DocumentDecorator.paid_code_to_label('3').should == 'documents.badges.paid.not_paid'
    DocumentDecorator.paid_code_to_label(4).should   == 'documents.badges.paid.partially_paid'
    DocumentDecorator.paid_code_to_label('4').should == 'documents.badges.paid.partially_paid'
  end

  it '*_as_json_tag_list' do
    DocumentDecorator.decorate(DocumentFile.new).document_projects_as_json_tag_list.should == '[]'
    DocumentDecorator.decorate(DocumentFile.new).document_senders_as_json_tag_list.should == '[]'
    DocumentDecorator.decorate(DocumentFile.new).document_recipients_as_json_tag_list.should == '[]'
    DocumentDecorator.decorate(DocumentFile.new).document_category_as_json_tag_list.should == '[]'
  end



end