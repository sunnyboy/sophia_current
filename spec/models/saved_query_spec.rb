require 'spec_helper'


describe SavedQuery do

  it { should have_and_belong_to_many(:projects)}
  it { should have_and_belong_to_many(:categories)}

  it { should have_and_belong_to_many(:to_contacts)}
  it { should have_and_belong_to_many(:from_contacts)}

  it { should have_and_belong_to_many(:tags)}

  it { should belong_to(:library)}
  it { should have_many(:saved_query_shares)}
  it { should have_many(:document_exceptions)}

  it { should have_and_belong_to_many(:documents)}


  let!(:hp){
    FactoryGirl.create(:library_hp)
  }

  let!(:contact1){ FactoryGirl.create(:contact1).tap{|c| c.library = hp; c.save} }
  let!(:contact2){ FactoryGirl.create(:contact2).tap{|c| c.library = hp; c.save} }
  let!(:contact3){ FactoryGirl.create(:contact3).tap{|c| c.library = hp; c.save} }
  let!(:contact4){ FactoryGirl.create(:contact4).tap{|c| c.library = hp; c.save} }
  let!(:contact5){ FactoryGirl.create(:contact5).tap{|c| c.library = hp; c.save} }
  let!(:contact6){ FactoryGirl.create(:contact6).tap{|c| c.library = hp; c.save} }


  let!(:yuricson){
    FactoryGirl.create(:yuricson).tap do |yu|
      yu.assign_to_library(hp).should be_true
    end
  }


  let!(:user_not_belonging_to_hp){
    FactoryGirl.create(:user)
  }


  let!(:project_a){
    FactoryGirl.create(:project_a).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:project_b){
    FactoryGirl.create(:project_b).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:project_c){
    FactoryGirl.create(:project_c)
  }

  let!(:category_a){
    FactoryGirl.create(:category_a).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:category_b){
    FactoryGirl.create(:category_b).tap{|pr| pr.library = hp; pr.save}
  }

  let!(:category_c){
    FactoryGirl.create(:category_c)
  }

  let(:query_params){
    {
      "senders_documents.name"=>"[[null,\"peter\"],[null,\"john\"],[#{contact1.id},\"#{contact1.name}\"],[#{contact2.id},\"#{contact2.name}\"]]",
      "contacts.name"=>"[[null,\"apple\"],[#{contact3.id},\"#{contact3.id}\"],[null,\"plums\"],[#{contact4.id},\"#{contact4.id}\"],[#{contact5.id},\"#{contact5.id}\"]]",
      "public_name"=>"doc name",
      "reference"=>"ref",
      "total_amount_brutto"=>{
        "fr"=>"1",
        "to"=>"100"
      },
      "total_amount_netto"=>{
        "fr"=>"2",
        "to"=>"200"
      },
      "total_payment_date_amount"=>{
        "fr"=>"3",
        "to"=>"300"
      },
      "size"=>{
        "fr"=>"4",
        "to"=>"400"
      },
      "document_date"=>{
        "fr"=>"2013-04-01",
        "to"=>"2013-04-30"
      },
      "imported_at"=>{
        "fr"=>"2013-04-02",
        "to"=>"2013-04-29"
      },
      "projects.code"   =>  "[[null,\"qw\"],[null,\"baz\"],[#{project_a.id},\"#{project_a.code}\"],[#{project_b.id},\"#{project_b.code}\"]]",
      "categories.code" =>  "[[null,\"cv\"],[#{category_a.id},\"#{category_a.code}\"],[null,\"foo\"],[#{category_b.id},\"#{category_b.code}\"]]",
      "filled" =>  "[[0,\"Filled\"],[1,\"Partially filled\"]]",
      "bookable" =>  [ 't' ],
      "booked" =>  [ 'f' ],
      "paid"   =>  "[[0,\"No amount\"],[4,\"Partially paid\"]]",
      'tags.name' => "[[null,\"y\"]]"
    }
  }

  let!(:sq){
    SavedQuery.build 'sq name', query_params, hp, yuricson
  }

  let!(:query_params_with_null_projects_and_documents){
    {
      "senders_documents.name"=>"[[null,\"peter\"],[null,\"john\"],[#{contact1.id},\"#{contact1.name}\"],[#{contact2.id},\"#{contact1.name}\"],[-1,\"NONE\"]]",
      "contacts.name"=>"[[null,\"apple\"],[#{contact3.id},\"#{contact3.id}\"],[-1,\"NONE\"],[null,\"plums\"],[#{contact4.id},\"#{contact4.id}\"],[#{contact5.id},\"#{contact5.id}\"]]",
      "public_name"=>"doc name",
      "reference"=>"ref",
      "document_date"=>{
        "fr"=>"2013-04-01",
        "to"=>"2013-04-30"
      },
      "total_amount_brutto"=>{
        "fr"=>"1",
        "to"=>"100"
      },
      "total_amount_netto"=>{
        "fr"=>"2",
        "to"=>"200"
      },
      "total_payment_date_amount"=>{
        "fr"=>"2",
        "to"=>"300"
      },
      "imported_at"=>{
        "fr"=>"2013-04-02",
        "to"=>"2013-04-29"
      },
      "projects.code"   =>    "[[-1,\"NONE\"]]",
      "categories.code" =>  "[[-1,\"NONE\"]]",
      "filled"          =>  "[]",
      "bookable"        =>  "",
      "booked"          =>  "",
      "paid"            =>  "[]",
      'tags.name'       => "[[null,\"y\"],[-1,\"NONE\"]]"
    }
  }

  let!(:sq_with_null_conditions){
    SavedQuery.build 'sq name 2', query_params_with_null_projects_and_documents, hp, yuricson
  }

  let!(:query_params_with_null_projects_and_documents_with_null_and_id){
    {
      "senders_documents.name"=>"[[null,\"peter\"],[null,\"john\"],[#{contact1.id},\"#{contact1.name}\"],[#{contact2.id},\"#{contact1.name}\"],[-1,\"NONE\"]]",
      "contacts.name"=>"[[null,\"apple\"],[#{contact3.id},\"#{contact3.id}\"],[-1,\"NONE\"],[null,\"plums\"],[#{contact4.id},\"#{contact4.id}\"],[#{contact5.id},\"#{contact5.id}\"]]",
      "public_name"=>"doc name",
      "reference"=>"ref",
      "document_date"=>{
        "fr"=>"2013-04-01",
        "to"=>"2013-04-30"
      },
      "imported_at"=>{
        "fr"=>"2013-04-02",
        "to"=>"2013-04-29"
      },
      "total_amount_brutto"=>{
        "fr"=>"1",
        "to"=>"100"
      },
      "total_amount_netto"=>{
        "fr"=>"2",
        "to"=>"200"
      },
      "total_payment_date_amount"=>{
        "fr"=>"2",
        "to"=>"300"
      },
      "projects.code" =>    "[[-1,\"NONE\"],[null,\"qw\"],[null,\"baz\"],[#{project_a.id},\"#{project_a.code}\"],[#{project_b.id},\"#{project_a.code}\"]]",
      "categories.code" =>  "[[-1,\"NONE\"],[null,\"cv\"],[#{category_a.id},\"#{category_a.code}\"],[null,\"foo\"],[#{category_b.id},\"#{category_b.code}\"]]"

    }
  }

  let!(:sq_with_null_projects_and_documents_with_null_and_id){
    SavedQuery.build 'sq name 3', query_params_with_null_projects_and_documents_with_null_and_id, hp, yuricson
  }

  let!(:active_relation_to_search_for_docs2){sq_with_null_projects_and_documents_with_null_and_id.active_relation_to_search_for_docs}

  let!(:sql2){active_relation_to_search_for_docs2.to_sql}


  context 'prerequisites' do

    it 'projects belong to the right library' do
      project_a.library.should == hp
      project_b.library.should == hp
      project_c.library.should_not == hp
    end


    it 'categories belong to the right library' do
      category_a.library.should == hp
      category_b.library.should == hp
      category_c.library.should_not == hp
    end


    it 'users belongs to the right library' do
      yuricson.is_reader_for?(hp).should be_true
      user_not_belonging_to_hp.is_employed_at?(hp).should be_false
    end
  end

  it 'fails when the user does not  belong to the library for which sq is created' do
    lambda {
      SavedQuery.build 'sq 2 name', {}, hp, user_not_belonging_to_hp
    }.should raise_error(ArgumentError)
  end



  context 'query without null conditions' do

    it 'the name is correct' do
      sq.name.should == 'sq name'
    end

    it 'belongs to the correct library' do
      sq.library.should == hp
    end


    it 'has correct FROM search terms' do
      sq.from.should == ['peter', 'john']
    end

    it 'has correct links to FROM contacts' do
      sq.from_contacts.count.should == 2
      sq.from_contacts.should include(contact1)
      sq.from_contacts.should include(contact2)
    end


    it 'the NONE flag for FROM is true' do
      sq.or_no_from.should be_false
    end


    it 'has correct TO search term' do
      sq.to.should == ["apple", "plums"]
    end

    it 'has correct "filled"' do
      sq.filled.should == [0, 1]
    end

    it 'has correct "bookable"' do
      sq.bookable.should be_true
    end


    it 'has correct "booked"' do
      sq.booked.should be_false
    end

    it 'has correct "paid"' do
      sq.paid.should == [0, 4]
    end


    it 'has correct links to TO contacts' do
      sq.to_contacts.count.should == 3
      sq.to_contacts.should include(contact3)
      sq.to_contacts.should include(contact4)
      sq.to_contacts.should include(contact5)
    end

    it 'the NONE flag for TO is false' do
      sq.or_no_to.should be_false
    end

    it 'has correct links to projects' do

      sq.projects.size.should == 2

      sq.projects.to_a.should include(project_a)
      sq.projects.to_a.should include(project_b)

      sq.projects.to_a.should_not include(project_c)
    end

    it 'has correct category search term' do
      sq.project.should == ["qw", "baz"]
    end


    it 'the NONE flag for projects is false' do
      sq.or_no_project.should be_blank
    end

    it 'has correct links to categories' do
      sq.categories.size.should == 2

      sq.categories.to_a.should include(category_a)
      sq.categories.to_a.should include(category_b)
      sq.categories.to_a.should_not include(category_c)
    end

    it 'has correct category search term' do
      sq.category.should == ["cv", "foo"]
    end

    it 'the NONE flag for categories is false' do
      sq.or_no_category.should be_blank
    end

    it 'has correct public name search term' do
      sq.public_name.should == 'doc name'
    end

    it 'has correct reference search term' do
      sq.reference.should == 'ref'
    end


    it 'has correct date_from search term' do
      sq.date_from.should == Date.new(2013, 4, 1)
    end

    it 'has correct date_to search term' do
      sq.date_to.should == Date.new(2013, 4, 30)
    end

    # start
    it 'has correct total_amount_brutto search term' do
      sq.total_amount_brutto_from.to_f.should == 1.0
    end

    it 'has correct total_amount_brutto search term' do
      sq.total_amount_brutto_to.to_f.should ==  100.0
    end


    it 'has correct total_amount_netto search term' do
      sq.total_amount_netto_from.to_f.should == 2.0
    end

    it 'has correct total_amount_netto search term' do
      sq.total_amount_netto_to.to_f.should ==  200.0
    end

    it 'has correct total_payment_date_amount search term' do
      sq.total_payment_date_amount_from.to_f.should == 3.0
    end

    it 'has correct total_payment_date_amount search term' do
      sq.total_payment_date_amount_to.to_f.should ==  300.0
    end

    it 'has correct size_from search term' do
      sq.size_from.to_f.should == 4.0
    end

    it 'has correct size_to search term' do
      sq.size_to.to_f.should ==  400.0
    end

    # end

    it 'has correct imported_at_from search term' do
      sq.imported_at_from.should == Date.new(2013, 4, 2)
    end

    it 'has correct imported_at_to search term' do
      sq.imported_at_to.should == Date.new(2013, 4, 29)
    end


    it 'has correct links to tags' do
      sq.tags.should == []
    end


    it 'has correct tag search term' do
      sq.tag.should == ["y"]
    end

    it 'the NONE flag for TAG is false' do
      sq.or_no_tag.should be_false
    end


  end



  context 'query with null conditions' do

    it 'saved queries are saved' do
      sq_with_null_conditions.new_record?.should be_false
      sq_with_null_projects_and_documents_with_null_and_id.new_record?.should be_false
    end

    it 'saved queries are of version 1' do
      sq_with_null_conditions.version.should == 1
      sq_with_null_projects_and_documents_with_null_and_id.version.should == 1
    end

    it 'has correct FROM search terms' do
      sq_with_null_conditions.from.should == ['peter', 'john']
    end

    it 'has correct links to FROM contacts' do
      sq_with_null_conditions.from_contacts.count.should == 2
      sq_with_null_conditions.from_contacts.should include(contact1)
      sq_with_null_conditions.from_contacts.should include(contact2)
    end


    it 'the NONE flag for FROM is true' do
      sq_with_null_conditions.or_no_from.should be_true
    end


    it 'has correct "filled"' do
      sq_with_null_conditions.filled.should == []
    end

    it 'has correct "bookable"' do
      sq_with_null_conditions.bookable.should be_nil
    end


    it 'has correct "booked"' do
      sq_with_null_conditions.booked.should be_nil
    end

    it 'has correct "paid"' do
      sq_with_null_conditions.paid.should == []
    end

    it 'has correct TO search term' do
      sq_with_null_conditions.to.should == ["apple", "plums"]
    end

    it 'has correct links to TO contacts' do
      sq_with_null_conditions.to_contacts.count.should == 3
      sq_with_null_conditions.to_contacts.should include(contact3)
      sq_with_null_conditions.to_contacts.should include(contact4)
      sq_with_null_conditions.to_contacts.should include(contact5)
    end

    it 'the NONE flag for TO is true' do
      sq_with_null_conditions.or_no_to.should be_true
    end


    it 'has correct links to projects' do

      sq_with_null_conditions.projects.size.should == 0

    end

    it 'has correct category search term' do
      sq_with_null_conditions.project.should == []
    end


    it 'the NONE flag for projects is true' do
      sq_with_null_conditions.or_no_project.should be_true
    end

    it 'has correct links to categories' do
      sq_with_null_conditions.categories.size.should == 0

    end

    it 'has correct category search term' do
      sq_with_null_conditions.category.should == []
    end

    it 'the NONE flag for categories is true' do
      sq_with_null_conditions.or_no_category.should be_true
    end

    it 'has correct links to tags' do
      sq_with_null_conditions.tags.should == []
    end


    it 'has correct tag search term' do
      sq_with_null_conditions.tag.should == ["y"]
    end

    it 'the NONE flag for TAG is true' do
      sq_with_null_conditions.or_no_tag.should be_true
    end

    it 'has correct public name search term' do
      sq_with_null_conditions.public_name.should == 'doc name'
    end

    it 'has correct reference search term' do
      sq_with_null_conditions.reference.should == 'ref'
    end

    # start
    it 'has correct total_amount_brutto search term' do
      sq.total_amount_brutto_from.to_f.should == 1.0
    end

    it 'has correct total_amount_brutto search term' do
      sq.total_amount_brutto_to.to_f.should ==  100.0
    end


    it 'has correct total_amount_netto search term' do
      sq.total_amount_netto_from.to_f.should == 2.0
    end

    it 'has correct total_amount_netto search term' do
      sq.total_amount_netto_to.to_f.should ==  200.0
    end

    it 'has correct total_payment_date_amount search term' do
      sq.total_payment_date_amount_from.to_f.should == 3.0
    end

    it 'has correct total_payment_date_amount search term' do
      sq.total_payment_date_amount_to.to_f.should ==  300.0
    end

    it 'has correct size_from search term' do
      sq.size_from.to_f.should == 4.0
    end

    it 'has correct size_to search term' do
      sq.size_to.to_f.should ==  400.0
    end

    # end

  end



  describe '#to_params' do

    #{:docs=>
    #   {
    #     :f=>{
    #       "senders_documents.name"=>"[[null,\"peter\"],[null,\"john\"],[224,\"DHL\"],[223,\"Macedonian Alexandre, Sir\"]]",
    #       "contacts.name"=>"[[null,\"apple\"],[null,\"plums\"],[233,\"Jansens Dirk, Sir (DP3)\"],[232,\"Jansens Maxim, Mr\"],[231,\"Shmatja Katja, Madam (MS)\"]]",
    #       "public_name"=>"doc name",
    #       "projects.code"=>[61, 62],
    #       "categories.code"=>[61, 62],
    #       "document_date"=>{
    #         "fr"=>Mon, 01 Apr 2013,
    #         "to"=>Tue, 30 Apr 2013
    #     }
    #   }
    # }

    let!(:params){sq.to_params}

    it 'has the correct version' do
      params[:v].should == 1
    end


    it 'has a correct value for FROM' do
      params[:docs][:f]['senders_documents.name'].should == "[[null,\"peter\"],[null,\"john\"],[#{contact2.id},\"#{contact2.name}\"],[#{contact1.id},\"#{contact1.name}\"]]"
    end

    it 'has a correct value for TO' do
      params[:docs][:f]['contacts.name'].should == "[[null,\"apple\"],[null,\"plums\"],[#{contact5.id},\"#{contact5.name}\"],[#{contact4.id},\"#{contact4.name}\"],[#{contact3.id},\"#{contact3.name}\"]]"
    end

    it 'has a correct value for projects' do
      params[:docs][:f]['projects.code'].should == "[[null,\"qw\"],[null,\"baz\"],[#{project_a.id},\"#{project_a.code}\"],[#{project_b.id},\"#{project_b.code}\"]]"
    end


    it 'has a correct value for categories' do
      params[:docs][:f]['categories.code'].should == "[[null,\"cv\"],[null,\"foo\"],[#{category_b.id},\"#{category_b.code}\"],[#{category_a.id},\"#{category_a.code}\"]]"
    end


    it 'has a correct value for NAME' do
      params[:docs][:f]['public_name'].should == 'doc name'
    end

    it 'has a correct value for REFERENCE' do
      params[:docs][:f]['reference'].should == 'ref'
    end

    it 'has a correct value for FILLED' do
      params[:docs][:f]['filled'].should == "[[0,\"Not filled\"],[1,\"Partially filled\"]]"
    end

    it 'has a correct value for BOOKABLE' do
      params[:docs][:f]['bookable'].should == ['t']
    end

    it 'has a correct value for BOOKED' do
      params[:docs][:f]['booked'].should == ['f']
    end

    it 'has a correct value for PAID' do
      params[:docs][:f]['paid'].should == "[[0,\"No amount\"],[4,\"Partially paid\"]]"
    end

    it 'has a correct value for DOCUMENT DATE FROM' do
      params[:docs][:f]['document_date'][:fr].should == Date.new(2013, 4, 1)
    end

    it 'has a correct value for DOCUMENT DATE TO' do
      params[:docs][:f]['document_date'][:to].should == Date.new(2013, 4, 30)
    end

    # start

    it 'has a correct value for TOTAL_AMOUNT_BRUTTO FROM' do
      params[:docs][:f]['total_amount_brutto'][:fr].should == 1
    end

    it 'has a correct value for TOTAL_AMOUNT_BRUTTO TO' do
      params[:docs][:f]['total_amount_brutto'][:to].should == 100
    end

    it 'has a correct value for TOTAL_AMOUNT_NETTO FROM' do
      params[:docs][:f]['total_amount_netto'][:fr].should == 2
    end

    it 'has a correct value for TOTAL_AMOUNT_NETTO TO' do
      params[:docs][:f]['total_amount_netto'][:to].should == 200
    end

    it 'has a correct value for TOTAL_PAYMENT_DATE_AMOUNT FROM' do
      params[:docs][:f]['total_payment_date_amount'][:fr].should == 3
    end

    it 'has a correct value for TOTAL_PAYMENT_DATE_AMOUNT TO' do
      params[:docs][:f]['total_payment_date_amount'][:to].should == 300
    end

    it 'has a correct value for SIZE FROM' do
      params[:docs][:f]['size'][:fr].should == 4
    end

    it 'has a correct value for SIZE TO' do
      params[:docs][:f]['size'][:to].should == 400
    end
    # end

    it 'has a correct value for DOCUMENT IMPORTED AT FROM' do
      params[:docs][:f]['imported_at'][:fr].should == Date.new(2013, 4, 2)
    end

    it 'has a correct value for DOCUMENT IMPORTED AT TO' do
      params[:docs][:f]['imported_at'][:to].should == Date.new(2013, 4, 29)
    end


    it 'has a correct value for TAG' do
      params[:docs][:f]['tags.name'].should == "[[null,\"y\"]]"
    end


    context 'with NULL conditions' do
      let!(:params_with_null_conditions){sq_with_null_conditions.to_params}
      let!(:params_with_null_conditions2){sq_with_null_projects_and_documents_with_null_and_id.to_params}

      it 'has a correct value for FROM' do
        params_with_null_conditions[:docs][:f]['senders_documents.name'].should == "[[-1,\"NONE\"],[null,\"peter\"],[null,\"john\"],[#{contact2.id},\"#{contact2.name}\"],[#{contact1.id},\"#{contact1.name}\"]]"
      end

      it 'has a correct value for TO' do
        params_with_null_conditions[:docs][:f]['contacts.name'].should == "[[-1,\"NONE\"],[null,\"apple\"],[null,\"plums\"],[#{contact5.id},\"#{contact5.name}\"],[#{contact4.id},\"#{contact4.name}\"],[#{contact3.id},\"#{contact3.name}\"]]"
      end

      it 'has a correct value for FILLED' do
        params_with_null_conditions[:docs][:f]['filled'].should == "[]"
      end

      it 'has a correct value for BOOKED' do
        params_with_null_conditions[:docs][:f]['booked'].should be_nil
      end

      it 'has a correct value for PAID' do
        params_with_null_conditions[:docs][:f]['paid'].should == "[]"
      end

      it 'has a correct value for TAG' do
        params_with_null_conditions[:docs][:f]['tags.name'].should == "[[-1,\"NONE\"],[null,\"y\"]]"
      end

    end

  end



  describe 'NULL conditions' do


    it 'has correct project search terms' do
      sq_with_null_conditions.projects.size.should == 0

    end

    it 'has correct document type search terms' do
      sq_with_null_conditions.categories.size.should == 0
    end

    it 'or_no_project is falsy' do
      sq_with_null_conditions.or_no_project.should be_true
    end

    it 'or_no_category is falsy' do
      sq_with_null_conditions.or_no_category.should be_true
    end


    describe '#active_relation_to_search_for_docs' do

      let!(:active_relation_to_search_for_docs){sq_with_null_conditions.active_relation_to_search_for_docs}

      let!(:sql){active_relation_to_search_for_docs.to_sql}

      let!(:active_relation_to_search_for_docs){sq_with_null_conditions.active_relation_to_search_for_docs}

      let!(:sql){active_relation_to_search_for_docs.to_sql}


      describe 'sql' do

        it 'contains a condition for projects' do

          sql.should_not include("projects.code like '%qw%'")
          sql.should_not include("projects.code like '%baz%'")
          sql.should_not include("projects.id = #{project_a.id}")
          sql.should_not include("projects.id = #{project_b.id}")
          sql.should include("projects.id IS NULL")

        end

        it 'contains a condition for categories' do

          sql.should_not include("categories.code like '%cv%'")
          sql.should_not include("categories.code like '%foo%'")
          sql.should_not include("categories.id = #{category_a.id}")
          sql.should_not include("categories.id = #{category_b.id}")
          sql.should include("categories.id IS NULL")
        end

      end
    end

    describe '#active_relation_to_search_for_docs null projects and documents with null and id' do

      describe 'sql' do


        it 'contains a condition for projects' do

          sql2.should include("projects.code like '%qw%'")
          sql2.should include("projects.code like '%baz%'")
          sql2.should include("projects.id = #{project_a.id}")
          sql2.should include("projects.id = #{project_b.id}")
          sql2.should include("projects.id IS NULL")
        end

        it 'contains a condition for categories' do

          sql2.should include("categories.code like '%cv%'")
          sql2.should include("categories.code like '%foo%'")
          sql2.should include("categories.id = #{category_a.id}")
          sql2.should include("categories.id = #{category_b.id}")
          sql2.should include("categories.id IS NULL")
        end

        it 'contains a condition for sender name' do
          sql2.should include("senders_documents.name like '%peter%'")
          sql2.should include("senders_documents.name like '%john%'")

          sql2.should include("senders_documents.id = #{contact1.id}")
          sql2.should include("senders_documents.id = #{contact2.id}")
          sql2.should include("senders_documents.id IS NULL")
        end

        it 'contains conditions for recipient name' do
          sql2.should include("recipients_documents.name like '%apple%'")
          sql2.should include("recipients_documents.name like '%plums%'")

          sql2.should include("recipients_documents.id = #{contact3.id}")
          sql2.should include("recipients_documents.id = #{contact4.id}")
          sql2.should include("recipients_documents.id = #{contact5.id}")
          sql2.should include("recipients_documents.id IS NULL")
        end

      end

    end
  end


  describe '#active_relation_to_search_for_docs' do

    let!(:active_relation_to_search_for_docs){
      sq.active_relation_to_search_for_docs
    }

    let!(:sql){active_relation_to_search_for_docs.to_sql}

    it 'builds an active relation' do
      active_relation_to_search_for_docs.should be_an_instance_of(ActiveRecord::Relation)
    end

    describe 'sql' do

      it 'contains conditions for reference' do
        sql.should include("reference like '%ref%'")
      end


      it 'contains conditions for filled' do
        sql.should include("(documents.filled = 0 or documents.filled = 1)")
      end

      it 'contains conditions for bookable' do
        sql.should include("bookable is true")
      end

      it 'contains conditions for booked' do
        sql.should include("booked is false or booked is null")
      end

      it 'contains conditions for paid' do
        sql.should include("(documents.paid = 0 or documents.paid = 4)")
      end


      it 'contains a condition for document name' do
        sql.should include("public_name like '%doc name%'")
      end

      it 'contains a condition for sender name' do
        sql.should include("senders_documents.name like '%peter%'")
        sql.should include("senders_documents.name like '%john%'")

        sql.should include("senders_documents.id = #{contact1.id}")
        sql.should include("senders_documents.id = #{contact2.id}")
      end

      it 'contains conditions for recipient name' do
        sql.should include("recipients_documents.name like '%apple%'")
        sql.should include("recipients_documents.name like '%plums%'")

        sql.should include("recipients_documents.id = #{contact3.id}")
        sql.should include("recipients_documents.id = #{contact4.id}")
        sql.should include("recipients_documents.id = #{contact5.id}")
      end

      it 'contains a condition for document date upper bound' do
        sql.should include("document_date <= '2013-04-30'")
      end


      it 'contains a condition for document date lower bound' do
        sql.should include("document_date >= '2013-04-01'")
      end


      it 'contains a condition for document imported_at upper bound' do
        sql.should include("(cast(imported_at as date) <= '2013-04-29'")
      end

      it 'contains a condition for document imported_at lower bound' do
        sql.should include("(cast(imported_at as date) >= '2013-04-02'")
      end

      # start

      it 'contains a condition for total_amount_brutto lower bound' do
        sql.should include("total_amount_brutto >= 1.0")
      end

      it 'contains a condition for total_amount_brutto upper bound' do
        sql.should include("total_amount_brutto <= 100.0")
      end


      it 'contains a condition for total_amount_netto lower bound' do
        sql.should include("total_amount_netto >= 2.0")
      end

      it 'contains a condition for total_amount_netto upper bound' do
        sql.should include("total_amount_netto <= 200.0")
      end


      it 'contains a condition for total_payment_date_amount lower bound' do
        sql.should include("total_payment_date_amount >= 3.0")
      end

      it 'contains a condition for total_payment_date_amount upper bound' do
        sql.should include("total_payment_date_amount <= 300.0")
      end

      it 'contains a condition for size lower bound' do
        sql.should include("size >= 4096.0")
      end

      it 'contains a condition for size upper bound' do
        sql.should include("size <= 409600.0")
      end

      it 'contains a condition for projects' do

        sql.should include("projects.code like '%qw%'")
        sql.should include("projects.code like '%baz%'")
        sql.should include("projects.id = #{project_a.id}")
        sql.should include("projects.id = #{project_b.id}")

      end

      it 'contains a condition for categories' do

        sql.should include("categories.code like '%cv%'")
        sql.should include("categories.code like '%foo%'")
        sql.should include("categories.id = #{category_a.id}")
        sql.should include("categories.id = #{category_b.id}")
      end

      it 'contains a condition for tags' do
        sql.should include("(tags.name like '%y%')")
      end

    end

  end



  describe '#bind!' do


    it 'finds all docs' do
      sq.bind!.should be_true

      sq.documents.size.should == 0
    end
  end



end

# == Schema Information
#
# Table name: saved_queries
#
#  id                                :integer          not null, primary key
#  name                              :string(255)
#  from                              :string(255)
#  to                                :string(255)
#  public_name                       :string(255)
#  date_from                         :date
#  date_to                           :date
#  owner                             :string(255)
#  library_id                        :integer
#  created_at                        :datetime         not null
#  updated_at                        :datetime         not null
#  or_no_project                     :boolean
#  or_no_category                    :boolean
#  version                           :integer
#  imported_at_from                  :date
#  imported_at_to                    :date
#  or_no_from                        :boolean
#  or_no_to                          :boolean
#  project                           :string(255)
#  category                          :string(255)
#  filled                            :string(255)
#  booked                            :boolean
#  paid                              :string(255)
#  count                             :integer
#  or_no_tag                         :boolean
#  tag                               :string(255)
#  reference                         :string(255)
#  size_from                         :decimal(10, 2)
#  size_to                           :decimal(10, 2)
#  total_amount_brutto_from          :decimal(10, 2)
#  total_amount_brutto_to            :decimal(10, 2)
#  total_amount_netto_from           :decimal(10, 2)
#  total_amount_netto_to             :decimal(10, 2)
#  total_payment_date_amount_from    :decimal(10, 2)
#  total_payment_date_amount_to      :decimal(10, 2)
#  bookable                          :boolean
#  explicit_deletion_request_present :boolean
#  move_deletion_request_present     :boolean
#
