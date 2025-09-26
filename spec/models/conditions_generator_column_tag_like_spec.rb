require 'spec_helper'

class ColumnWrapperStub
  def alias_or_table_name table_alias
    table_alias
  end
  def name
    'name'
  end
  def model
    Contact
  end

end


describe ConditionsGeneratorColumnTagLike do

  let!(:without_null) {
    "[[null,\"peter\"],[null,\"john\"],[21,\"DHL s.r.o\"],[4233,\"Jannsens\"]]"
  }
  let!(:with_null) {
    "[[-1,\"NONE\"],[null,\"peter\"],[null,\"john\"],[21,\"DHL s.r.o\"],[4233,\"Jannsens\"]]"
  }

  let!(:empty) {
    "[]"
  }

  let!(:conditions_generator){ConditionsGeneratorColumnTagLike.new(ColumnWrapperStub.new)}

  it 'conditions are generated correcly when there is no NONE flag' do
    conditions_generator.generate_conditions('contacts', without_null).should == ["contacts.name LIKE ? or contacts.name LIKE ? or contacts.id = ? or contacts.id = ?", "%peter%", "%john%", 21, 4233]
  end

  it 'conditions are generated correcly with the NONE flag' do
    conditions_generator.generate_conditions('contacts', with_null).should == ["contacts.id IS NULL or contacts.name LIKE ? or contacts.name LIKE ? or contacts.id = ? or contacts.id = ?", "%peter%", "%john%", 21, 4233]
  end

  it 'conditions are generated correcly from the empty struct' do
    conditions_generator.generate_conditions('contacts', empty).should be_false
  end


end