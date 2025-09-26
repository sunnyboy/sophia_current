require 'spec_helper'

describe GridState do
  it { should belong_to(:employment)}


  let(:wice_grid_params){
    {
      :conditions => "(documents.library_id = 184 and documents.id in (651,652,653,660,662,663,670,674,681,683,684,693,696,699,700,701,702,703,704,706,708,714,716,720,724,725,726,727,728,730,733,735,737,738,741,753,754,1067)) AND ( documents_projects.project_id is NULL)",
      :order      => "`documents`.`name` asc",
      :joins      => nil,
      :include    => [:author, :recipients, :senders, :projects],
      :group      => nil,
      :per_page   => 40,
      :page       => 1
    }
  }

  let(:wice_grid_sql_call_parameters){
    GridState::WiceGridSqlCallParameters.new(wice_grid_params)
  }


  let(:wice_grid_sql_call_parameters_modified){
    GridState::WiceGridSqlCallParameters.new(wice_grid_params.merge(order: "`documents`.`name` desc"))
  }


  let(:empty_state){ GridState.new.tap{|gs| gs.save} }

  let(:non_empty_state){ GridState.new(sql: wice_grid_sql_call_parameters, ids: [600,500,400, 1, 2, 3], fullpath: '789').tap{|gs| gs.save} }

  let!(:doc600){
    double.tap do |st|
      st.stub(:id){600}
    end
  }

  let!(:doc3){
    double.tap do |st|
      st.stub(:id){3}
    end
  }

  let!(:doc400){
    double.tap do |st|
      st.stub(:id){400}
    end
  }

  let!(:doc_unknown){
    double.tap do |st|
      st.stub(:id){1000}
    end
  }



  it 'does not update hashes if blank' do
    empty_state.fullpath_hash.should == ''
    empty_state.ids_hash.should      == ''
    empty_state.sql_hash.should      == ''
  end


  it 'updates hashes if not blank' do
    non_empty_state.fullpath_hash.should_not == ''
    non_empty_state.ids_hash.should_not      == ''
    non_empty_state.sql_hash.should_not      == ''
  end


  it 'sql_hash is updated when changed' do
    expect{non_empty_state.sql = wice_grid_sql_call_parameters_modified; non_empty_state.save}.to change{non_empty_state.sql_hash}.from(Digest::MD5.hexdigest(wice_grid_sql_call_parameters.to_s)).to(Digest::MD5.hexdigest(wice_grid_sql_call_parameters_modified.to_s))
  end


  it 'ids_hash is updated when changed' do
    expect{non_empty_state.ids = [2,3,4]; non_empty_state.save}.to change{non_empty_state.ids_hash}.from(Digest::MD5.hexdigest([600,500,400, 1, 2, 3].to_s)).to(Digest::MD5.hexdigest([2,3,4].to_s))
  end


  it 'fullpath_hash is updated when changed' do
    expect{non_empty_state.fullpath = 'hij'; non_empty_state.save}.to change{non_empty_state.fullpath_hash}.from(Digest::MD5.hexdigest('789')).to(Digest::MD5.hexdigest('hij'))
  end


  it 'sql_hash is not updated when not really changed' do
    expect{non_empty_state.sql = wice_grid_sql_call_parameters; non_empty_state.save}.to_not change{non_empty_state.sql_hash}
  end


  it 'ids_hash is not updated when not really changed' do
    expect{non_empty_state.ids = [600,500,400, 1, 2, 3]; non_empty_state.save}.to_not change{non_empty_state.ids_hash}
  end


  it 'fullpath_hash is not updated when not really changed' do
    expect{non_empty_state.fullpath = '789'; non_empty_state.save}.to_not change{non_empty_state.fullpath_hash}
  end

  it 'knows its size' do
    non_empty_state.count.should == 6
  end


  # [600,500,400, 1, 2, 3]
  it 'finds position' do
    non_empty_state.position_of(doc600).should == 0
    non_empty_state.position_of(doc3).should   == 5
    non_empty_state.position_of(doc400).should == 2
    non_empty_state.position_of(doc_unknown).should be_nil
  end

  it 'finds previous docs' do
    non_empty_state.previous_id(doc600).should be_nil
    non_empty_state.previous_id(doc400).should == 500
  end

  it 'finds next docs' do
    non_empty_state.next_id(doc600).should == 500
    non_empty_state.next_id(doc3).should be_nil
  end


  # [600,500,400, 1, 2, 3]
  it 'page_of_position' do
    non_empty_state.page_of_doc(doc600, 3).should == 1
    non_empty_state.page_of_doc_id(500, 3).should == 1
    non_empty_state.page_of_doc_id(400, 3).should == 1
    non_empty_state.page_of_doc(doc400, 3).should == 1
    non_empty_state.page_of_doc_id(1,   3).should == 2
    non_empty_state.page_of_doc_id(2,   3).should == 2
    non_empty_state.page_of_doc(doc3,   3).should == 2
  end

  it 'strip_fullpath_of_page_parameter' do

    GridState.strip_fullpath_of_page_parameter(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=2"
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07"

    GridState.strip_fullpath_of_page_parameter(
      "http://localhost:3000/docs?docs%5Bpage%5D=2"
    ).should == "http://localhost:3000/docs"

    GridState.strip_fullpath_of_page_parameter(
      "http://localhost:3000/docs?docs%5Bpage%5D=2&docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07"
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07"

    GridState.strip_fullpath_of_page_parameter(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bpage%5D=2&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07"
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07"

  end

  it 'add_page_parameter_to_fullpath' do

    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=2",
      12
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=12"

    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07",
      12
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=12"


    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bpage%5D=2", 14
    ).should == "http://localhost:3000/docs?docs%5Bpage%5D=14"


    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs", 14
    ).should == "http://localhost:3000/docs?docs%5Bpage%5D=14"


    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bpage%5D=2&docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07",
      15
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=15"

    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07",
      15
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=15"


    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bpage%5D=2&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07",
      16
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=16"

    GridState.add_page_parameter_to_fullpath(
      "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07",
      16
    ).should == "http://localhost:3000/docs?docs%5Bf%5D%5Bdocument_date%5D%5Bfr%5D=2010-03-12&docs%5Bf%5D%5Bdocument_date%5D%5Bto%5D=2019-02-07&docs%5Bpage%5D=16"



  end


end

# == Schema Information
#
# Table name: grid_states
#
#  id                      :integer          not null, primary key
#  employment_id           :integer
#  fullpath                :text
#  fullpath_hash           :string(255)
#  sql                     :text(2147483647)
#  sql_hash                :string(255)
#  ids                     :text(2147483647)
#  ids_hash                :string(255)
#  last_accessed_at        :datetime
#  created_at              :datetime         not null
#  updated_at              :datetime         not null
#  last_viewed_document_id :integer
#
