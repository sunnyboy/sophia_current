require 'spec_helper'

describe TagListUtils do


  let(:json_tag_list){"[[null,\"sd\"],[17209,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"}

  let(:invalid_json_tag_list1){"[[null,\"sd\"],[17209,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]"}
  let(:invalid_json_tag_list2){"[[\"sd\"],[17209,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]"}
  let(:invalid_json_tag_list3){"[[null,\"sd\"],17209,[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"}


  let(:tag_list){[[nil, "sd"], [17209, "Gyurian Alexander"], [-1, "NONE"], [nil, "apple"], [16037, "Kaiser Spezialhaus fuer Herrenkleidung GmbH"]]}
  let(:tag_list_without_nil_requirement){[[nil, "sd"], [17209, "Gyurian Alexander"], [1, "something"], [nil, "apple"], [16037, "Kaiser Spezialhaus fuer Herrenkleidung GmbH"]]}

  SomeObject = Struct.new(:id, :name)

  let(:objects){
    [[12, "name 12"], [22, "name 22"], [100, "name 100"]].map { |id, name| SomeObject.new(id, name)}
  }

  describe 'equality' do
    it 'equals to itself' do
      TagListUtils.equal?(json_tag_list, json_tag_list.clone).should be_true

    end



    it 'invalid whatever equals to invalid whatever' do
      TagListUtils.equal?(nil, nil).should be_true
      TagListUtils.equal?(nil, '').should be_true
      TagListUtils.equal?(invalid_json_tag_list1, invalid_json_tag_list3).should be_true
    end

    it 'invalid is not equal to a valid struct' do
      TagListUtils.equal?(nil, json_tag_list).should be_false
    end


    it 'equals to itself with a different order' do
      TagListUtils.equal?(
        "[[17209,\"Gyurian Alexander\"],[null,\"sd\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]",
        "[[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"],[null,\"sd\"],[17209,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"]]"
      ).should be_true
    end


    it 'tag having an ID does not matter' do
      TagListUtils.equal?(
        "[[17209,\"Gyurian Alexander\"],[null,\"sd\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]",
        "[[17209,\"  XYZ   Alexander\"],[null,\"sd\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"
      ).should be_true
    end

    it 'IDs do make a difference' do
      TagListUtils.equal?(
        "[[null,\"sd\"],[17209,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]",
        "[[null,\"sd\"],[9,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"
      ).should be_false
    end

    it 'NULL does make a difference' do
      TagListUtils.equal?(
        "[[null,\"sd\"],[9,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]",
                       "[9,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"
      ).should be_false
    end

    it 'OO wrapper works' do
      TagListUtils::TagList.new(json_tag_list).should == TagListUtils::TagList.new(json_tag_list.clone)

      TagListUtils::TagList.new(
        "[[null,\"sd\"],[9,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"
      ).should_not == TagListUtils::TagList.new(
        "[9,\"Gyurian Alexander\"],[-1,\"NONE\"],[null,\"apple\"],[16037,\"Kaiser Spezialhaus fuer Herrenkleidung GmbH\"]]"
      )
    end

  end

  describe 'parse_filter_tag_list' do

    it 'parses valid tag list json' do
      TagListUtils.parse_filter_tag_list(json_tag_list).should == tag_list
    end

    it 'does not parse invalid json' do
      TagListUtils.parse_filter_tag_list(invalid_json_tag_list1).should be_nil
    end

    it 'does not parse invalid tag structs' do
      TagListUtils.parse_filter_tag_list(invalid_json_tag_list2).should be_nil
      TagListUtils.parse_filter_tag_list(invalid_json_tag_list3).should be_nil
    end
  end


  describe 'take_simple_terms_from_tag_list' do

    it 'extracts terms from the tag list' do
      TagListUtils.take_simple_terms_from_tag_list(tag_list).should == ["sd", "apple"]
    end

  end


  describe 'take_ids_from_tag_list' do

    it 'extracts ids from the tag list' do
      TagListUtils.take_ids_from_tag_list(tag_list).should == [17209, 16037]
    end

  end


  describe 'null_condition_present_in_tag_list?' do

    it 'finds nil if present' do
      TagListUtils.null_condition_present_in_tag_list?(tag_list).should be_true
    end

    it 'does not find nil if present' do
      TagListUtils.null_condition_present_in_tag_list?(tag_list_without_nil_requirement).should be_false
    end
  end

  describe 'extract_all' do

    it 'extracts all' do

      terms, ids, none_present = TagListUtils.extract_all(tag_list)

      terms.should == ["sd", "apple"]
      ids.should == [17209, 16037]
      none_present.should be_true
    end

    it 'extracts all without the none flag' do

      terms, ids, none_present = TagListUtils.extract_all(tag_list_without_nil_requirement)

      terms.should == ["sd", "apple"]
      ids.should == [17209, 1, 16037]
      none_present.should be_false
    end
  end



  describe 'simple_terms_to_json_tag_list?' do
    it 'converts search terms to the tag list json structure' do
      TagListUtils.simple_terms_to_json_tag_list(["sd", "apple"]).should == "[[null,\"sd\"],[null,\"apple\"]]"
    end
  end

  describe 'ids_to_json_tag_list' do
    it 'converts object ids to the tag list json structure' do
      TagListUtils.ids_to_json_tag_list(objects, :name).should == "[[12,\"name 12\"],[22,\"name 22\"],[100,\"name 100\"]]"
    end
  end


  describe 'all_to_json_tag_list' do
    it 'converts search terms and object ids to the tag list json structure' do
      TagListUtils.all_to_json_tag_list(["sd", "apple"], objects, :name, false).should == "[[null,\"sd\"],[null,\"apple\"],[12,\"name 12\"],[22,\"name 22\"],[100,\"name 100\"]]"
    end

    it 'converts search terms and object ids together with the NONE flag to the tag list json structure' do
      TagListUtils.all_to_json_tag_list(["sd", "apple"], objects, :name, true).should == "[[-1,\"NONE\"],[null,\"sd\"],[null,\"apple\"],[12,\"name 12\"],[22,\"name 22\"],[100,\"name 100\"]]"
    end

  end


end

