require 'spec_helper'

describe SavedQueryDecorator do

  class DummySource
  end


  class MyViewContext < Struct.new(:params)
    def render_date(date)
      return date if date.blank?
      format = date.is_a?(ActiveSupport::TimeWithZone) ? '%d-%m-%Y %H:%M' : '%d-%m-%Y'
      date.strftime(format)
      # l(date, :format => :long)
    end
  end


  class ::SavedQueryDecorator  < Draper::Decorator
    public :param_path_for, :extract_param, :calculate_filter_modified, :description_of_one_field

    attr_writer :my_view_context, :src

    def h
      @my_view_context
    end

    def source
      @src
    end

  end

  let!(:params){
    {
      "v"=>"1",
      "docs"=> {
        "f"=> {
          "senders_documents.name"        =>  "[[null,\"qaz\"],[-1,\"NONE\"],[null,\"Leikind Yury\"]]",
          "contacts.name"                 =>  "[[null,\"Andrea (Fabianová)\"],[-1,\"NONE\"],[null,\"foo\"]]",
          "public_name"                   =>  "name",
          "reference"                     =>  "ref",
          "document_date"                 =>  {"fr"=>"2014-02-05", "to"=>"2014-02-12"},
          "total_amount_brutto"           =>  {"fr"=>"1", "to"=>"100"},
          "total_amount_netto"            =>  {"fr"=>"2", "to"=>"200"},
          "total_payment_date_amount"     =>  {"fr"=>"3", "to"=>"300"},
          "size"                          =>  {"fr"=>"4", "to"=>"400"},
          "projects.code"                 =>  "[[null,\"project1\"],[null,\"project2\"],[null,\"FAIR\"]]",
          "categories.code"               =>  "[[null,\"cat1\"],[null,\"FODO\"],[-1,\"NONE\"]]",
          "imported_at"                   =>  {"fr"=>"2014-02-19", "to"=>"2014-02-28"},
          "filled"                        =>  "[[0,\"Filled\"],[1,\"Partially filled\"]]",
          "bookable"                      =>  ['t'],
          "booked"                        =>  ['f'],
          "paid"                          =>  "[[0,\"No amount\"],[4,\"Partially paid\"]]",
          'tags.name'                     =>  "[[null,\"y\"],[-1,\"NONE\"]]"
        },
        "foc"                             =>  "docs_f_public_name"
      },
      "action"          => "index",
      "controller"      => "docs",
      "strict_query_id" => "2"
    }.with_indifferent_access
  }


  let!(:modified_params){
    {
      "v"=>"1",
      "docs"=> {
        "f"=> {
          "senders_documents.name"        => "[[null,\"qaz\"],[-1,\"NONE\"],[null,\"Someone else\"]]",
          "contacts.name"                 => "[[null,\"Andrea (Fabianová)\"],[null,\"foo\"]]",
          "reference"                     =>  "ref2",
          "document_date"                 => {"fr"=>"2014-03-05", "to"=>"2014-01-12"},
          "total_amount_brutto"           =>  {"fr"=>"10", "to"=>"101"},
          "total_amount_netto"            =>  {"fr"=>"20", "to"=>"201"},
          "total_payment_date_amount"     =>  {"fr"=>"30", "to"=>"301"},
          "size"                          =>  {"fr"=>"40", "to"=>"401"},
          "projects.code"                 => "[[null,\"project11234\"],[null,\"project122\"],[null,\"FwwwAIR\"]]",
          "categories.code"               => "[[null,\"FODO\"],[-1,\"NONE\"]]",
          "imported_at"                   => {"fr"=>"2015-02-19", "to"=>"2015-02-28"},
          "filled"                        =>  "[[1,\"Partially filled\"]]",
          "booked"                        =>  "[]",
          "paid"                          =>  "[[4,\"Partially paid\"]]",
          'tags.name'                     =>  "[[null,\"qay\"],[-1,\"NONE\"]]"

        },
        "foc"                           => "docs_f_public_name"
      },
      "action"          => "index",
      "controller"      => "docs",
      "strict_query_id" => "2"
    }.with_indifferent_access
  }

  let!(:empty_params){
    {
      "v"=>"1",
      "docs"=> {
        "foc"                           => "docs_f_public_name"
      },
      "action"          => "index",
      "controller"      => "docs",
      "strict_query_id" => "2"
    }.with_indifferent_access
  }

  let(:library_omnicorp){
    FactoryGirl.create(:library_omnicorp)
  }

  let!(:shmuricson){
    FactoryGirl.create(:shmuricson).tap do |yu|
      yu.assign_to_library(library_omnicorp).should be_true
    end
  }

  let!(:sq){
    SavedQuery.build('sq name', params[:docs][:f], library_omnicorp, shmuricson)
  }


  let!(:sq_with_empty_params){
    SavedQuery.build('empty sq', {}, library_omnicorp, shmuricson)
  }


  let!(:decorator){
    SavedQueryDecorator.new(DummySource.new).tap{|d|
      d.my_view_context = MyViewContext.new(params)
      d.src = sq
    }
  }

  let!(:decorator_for_complete_sq_and_modified_params){
    SavedQueryDecorator.new(DummySource.new).tap{|d|
      d.my_view_context = MyViewContext.new(modified_params)
      d.src = sq
    }
  }


  let!(:decorator_with_empty_specs){
    SavedQueryDecorator.new(DummySource.new).tap{|d|
      d.my_view_context = MyViewContext.new(empty_params)
      d.src = sq_with_empty_params
    }
  }

  let!(:decorator_for_complete_sq_but_empty_params){
    SavedQueryDecorator.new(DummySource.new).tap{|d|
      d.my_view_context = MyViewContext.new(empty_params)
      d.src = sq
    }
  }


  let!(:decorator_for_empty_sq_but_complete_params){
    SavedQueryDecorator.new(DummySource.new).tap{|d|
      d.my_view_context = MyViewContext.new(params)
      d.src = sq_with_empty_params
    }
  }

  describe '#reset_params_for' do
    it 'resets specific params fields back to the SQ value' do

      field_params_table =  {
        :from                                 => 'senders_documents.name',
        :to                                   => 'contacts.name',
        :public_name                          => 'public_name',
        :reference                            => 'reference',
        [:date_from, :date_to]                => 'document_date',
        [:size_from, :size_to]                => 'size',
        [:total_amount_brutto_from, :total_amount_brutto_to]              => 'total_amount_brutto',
        [:total_amount_netto_from, :total_amount_netto_to]                => 'total_amount_netto',
        [:total_payment_date_amount_from, :total_payment_date_amount_to]  => 'total_payment_date_amount',
        # :projects                             => 'documents_projects.project_id',
        # :categories                           => category_id,
        [:imported_at_from, :imported_at_to]  => 'imported_at',
        :filled                               => 'filled',
        :bookable                             => 'bookable',
        :booked                               => 'booked',
        :paid                                 => 'paid',
        :tag                                  => 'tags.name'
      }

      field_params_table.each do |field, param_name|
        reset_params = decorator_for_complete_sq_and_modified_params.reset_params_for(field, modified_params)
        field_params_table.keys.reject{|k| k == field}.each do |other_field|
          param_which_stays_the_same = field_params_table[other_field]

          reset_params[:docs][:f][param_which_stays_the_same].should == modified_params[:docs][:f][param_which_stays_the_same]
        end

        reset_params[:docs][:f][param_name].should_not == modified_params[:docs][:f][param_name]
      end

    end
  end

  describe '#description_of_one_field' do
    it 'returns human-readable descriptions of fields' do
      {
        from:             "<span class=\"field-title\">From:</span> <span class=\"tag-none\">NONE</span>, <span class=\"tag-free\">qaz</span>, or <span class=\"tag-free\">Leikind Yury</span>",
        to:               "<span class=\"field-title\">To:</span> <span class=\"tag-none\">NONE</span>, <span class=\"tag-free\">Andrea (Fabianová)</span>, or <span class=\"tag-free\">foo</span>",
        public_name:      "<span class=\"field-title\">Name:</span> name",
        reference:        "<span class=\"field-title\">Reference:</span> ref",
        date_from:        "<span class=\"field-title\">From date:</span> 05-02-2014",
        date_to:          "<span class=\"field-title\">Up to date:</span> 12-02-2014",

        size_from:        "<span class=\"field-title\">File bigger than:</span> 4.0 KB",
        size_to:          "<span class=\"field-title\">File smaller than:</span> 400.0 KB",

        total_amount_brutto_from:        "<span class=\"field-title\">Brutto more than:</span> 1.0",
        total_amount_brutto_to:          "<span class=\"field-title\">Brutto less than:</span> 100.0",

        total_amount_netto_from:        "<span class=\"field-title\">Netto more than:</span> 2.0",
        total_amount_netto_to:          "<span class=\"field-title\">Netto less than:</span> 200.0",

        total_payment_date_amount_from:  "<span class=\"field-title\">Total of payments more than:</span> 3.0",
        total_payment_date_amount_to:    "<span class=\"field-title\">Total of payments less than:</span> 300.0",

        project:          "<span class=\"field-title\">Projects:</span> <span class=\"tag-free\">project1</span>, <span class=\"tag-free\">project2</span>, or <span class=\"tag-free\">FAIR</span>",
        category:         "<span class=\"field-title\">Categories:</span> <span class=\"tag-none\">NONE</span>, <span class=\"tag-free\">cat1</span>, or <span class=\"tag-free\">FODO</span>",
        imported_at_from: "<span class=\"field-title\">Imported: from date:</span> 19-02-2014",
        imported_at_to:   "<span class=\"field-title\">Imported: up to date:</span> 28-02-2014",
        bookable:         "<span class=\"field-title\">Bookable:</span> Yes",
        booked:           "<span class=\"field-title\">Booked:</span> No",
        paid:             "<span class=\"field-title\">Paid:</span> <span class=\"tag-with-id\">No amount</span> or <span class=\"tag-with-id\">Partially paid</span>",
        filled:           "<span class=\"field-title\">Filled:</span> <span class=\"tag-with-id\">Not filled</span> or <span class=\"tag-with-id\">Partially filled</span>",
        tag:              "<span class=\"field-title\">Tag:</span> <span class=\"tag-none\">NONE</span> or <span class=\"tag-free\">y</span>"
      }.each do |field, desc|
        decorator.description_of_one_field(field).should == desc
      end
    end
  end


  describe '#calculate_filter_modified' do
    it 'returns false for unchanged filters with an SQ full of conditions' do
      [
        :from            ,
        :to              ,
        :public_name     ,
        :reference       ,
        :date_from       ,
        :date_to         ,
        :size_from,
        :size_to,
        :total_amount_brutto_from,
        :total_amount_brutto_to,
        :total_amount_netto_from,
        :total_amount_netto_to,
        :total_payment_date_amount_from,
        :total_payment_date_amount_to,
        :project         ,
        :category        ,
        :imported_at_from,
        :imported_at_to  ,
        :filled          ,
        :bookable        ,
        :booked          ,
        :paid            ,
        :tag
      ].each do |field|
        decorator.calculate_filter_modified(field).should be_false
      end
    end

    it 'returns false for unchanged filters with an empty SQ' do
      [
        :from            ,
        :to              ,
        :public_name     ,
        :reference       ,
        :date_from       ,
        :date_to         ,
        :imported_at_from,
        :imported_at_to  ,
        :size_from,
        :size_to,
        :total_amount_brutto_from,
        :total_amount_brutto_to,
        :total_amount_netto_from,
        :total_amount_netto_to,
        :total_payment_date_amount_from,
        :total_payment_date_amount_to,
        :filled          ,
        :bookable        ,
        :booked          ,
        :paid            ,
        :tag

      ].each do |field|
        decorator_with_empty_specs.calculate_filter_modified(field).should be_false
      end
    end

    it 'returns true for decorator for a complete sq but empty params' do
      [
        :from            ,
        :to              ,
        :public_name     ,
        :reference       ,
        :date_from       ,
        :date_to         ,
        :size_from,
        :size_to,
        :total_amount_brutto_from,
        :total_amount_brutto_to,
        :total_amount_netto_from,
        :total_amount_netto_to,
        :total_payment_date_amount_from,
        :total_payment_date_amount_to,
        :imported_at_from,
        :imported_at_to  ,
        :filled          ,
        :bookable        ,
        :booked          ,
        :paid            ,
        :tag
      ].each do |field|
        decorator_for_complete_sq_but_empty_params.calculate_filter_modified(field).should be_true
      end
    end

    it 'returns true for decorator for an empty sq but complete params' do
      [
        :from            ,
        :to              ,
        :public_name     ,
        :reference       ,
        :date_from       ,
        :date_to         ,
        :size_from,
        :size_to,
        :total_amount_brutto_from,
        :total_amount_brutto_to,
        :total_amount_netto_from,
        :total_amount_netto_to,
        :total_payment_date_amount_from,
        :total_payment_date_amount_to,
        :imported_at_from,
        :imported_at_to  ,
        :filled          ,
        :bookable        ,
        :booked          ,
        :paid            ,
        :tag

      ].each do |field|
        decorator_for_empty_sq_but_complete_params.calculate_filter_modified(field).should be_true
      end
    end


    it 'returns true for decorator for a completer sq and  modified params' do
      [
        :from            ,
        :to              ,
        :public_name     ,
        :reference       ,
        :date_from       ,
        :date_to         ,
        :size_from,
        :size_to,
        :total_amount_brutto_from,
        :total_amount_brutto_to,
        :total_amount_netto_from,
        :total_amount_netto_to,
        :total_payment_date_amount_from,
        :total_payment_date_amount_to,
        :imported_at_from,
        :imported_at_to  ,
        :filled          ,
        :bookable        ,
        :booked          ,
        :paid            ,
        :tag

      ].each do |field|
        decorator_for_complete_sq_and_modified_params.calculate_filter_modified(field).should be_true
      end
    end


  end



  describe '#extract_param' do
    it 'extracts params correctly' do
      {
        from:             "[[null,\"qaz\"],[-1,\"NONE\"],[null,\"Leikind Yury\"]]",
        to:               "[[null,\"Andrea (Fabianová)\"],[-1,\"NONE\"],[null,\"foo\"]]",
        public_name:      'name',
        reference:        'ref',
        date_from:        '2014-02-05',
        date_to:          '2014-02-12',

        size_from:        '4',
        size_to:          '400',
        total_amount_brutto_from:    '1',
        total_amount_brutto_to:      '100',
        total_amount_netto_from:     '2',
        total_amount_netto_to:       '200',
        total_payment_date_amount_from:   '3'  ,
        total_payment_date_amount_to:      '300',

        project:          "[[null,\"project1\"],[null,\"project2\"],[null,\"FAIR\"]]",
        category:         "[[null,\"cat1\"],[null,\"FODO\"],[-1,\"NONE\"]]",
        imported_at_from: "2014-02-19",
        imported_at_to:   "2014-02-28",
        filled:           "[[0,\"Filled\"],[1,\"Partially filled\"]]",
        bookable:         ['t'],
        booked:           ['f'],
        paid:             "[[0,\"No amount\"],[4,\"Partially paid\"]]",
        tag:              "[[null,\"y\"],[-1,\"NONE\"]]"
      }.each do |field, val|
        decorator.extract_param(field).should == val
      end

    end

    it 'extracts params from empty params correctly' do
      {
        from:             "[[null,\"qaz\"],[-1,\"NONE\"],[null,\"Leikind Yury\"]]",
        to:               "[[null,\"Andrea (Fabianová)\"],[-1,\"NONE\"],[null,\"foo\"]]",
        public_name:      'name',
        reference:        'ref',
        date_from:        '2014-02-05',
        date_to:          '2014-02-12',
        size_from:        '4',
        size_to:          '400',
        total_amount_brutto_from:    '1',
        total_amount_brutto_to:      '100',
        total_amount_netto_from:     '2',
        total_amount_netto_to:       '200',
        total_payment_date_amount_from:   '3'  ,
        total_payment_date_amount_to:      '300',
        project:          "[[null,\"project1\"],[null,\"project2\"],[null,\"FAIR\"]]",
        category:         "[[null,\"cat1\"],[null,\"FODO\"],[-1,\"NONE\"]]",
        imported_at_from: "2014-02-19",
        imported_at_to:   "2014-02-28",
        filled:           "[[0,\"Filled\"],[1,\"Partially filled\"]]",
        bookable:         ['t'],
        booked:           ['f'],
        paid:             "[[0,\"No amount\"],[4,\"Partially paid\"]]",
        tag:              "[[null,\"y\"],[-1,\"NONE\"]]"
      }.each do |field, val|
        decorator_with_empty_specs.extract_param(field).should be_nil
      end
    end
  end


  describe '#param_path_for' do

    it 'returns corrects paths' do

      {
        from:             [:docs, :f, "senders_documents.name"],
        to:               [:docs, :f, "contacts.name"],
        public_name:      [:docs, :f, "public_name"],
        reference:        [:docs, :f, "reference"],
        date_from:        [:docs, :f, "document_date", "fr"],
        date_to:          [:docs, :f, "document_date", "to"],
        size_from:        [:docs, :f, "size", "fr"],
        size_to:          [:docs, :f, "size", "to"],
        total_amount_brutto_from:       [:docs, :f, "total_amount_brutto", "fr"],
        total_amount_brutto_to:         [:docs, :f, "total_amount_brutto", "to"],
        total_amount_netto_from:        [:docs, :f, "total_amount_netto", "fr"],
        total_amount_netto_to:          [:docs, :f, "total_amount_netto", "to"],
        total_payment_date_amount_from:        [:docs, :f, "total_payment_date_amount", "fr"],
        total_payment_date_amount_to:          [:docs, :f, "total_payment_date_amount", "to"],
        # Before tags
        # projects:         [:docs, :f, "documents_projects.project_id"],
        project:          [:docs, :f, "projects.code"],
        # Before tags
        # categories:       [:docs, :f, "category_id"],
        category:         [:docs, :f, "categories.code"],
        imported_at_from: [:docs, :f, "imported_at", "fr"],
        imported_at_to:   [:docs, :f, "imported_at", "to"],
        # badges
        filled:           [:docs, :f, "filled"],
        paid:             [:docs, :f, "paid"],
        bookable:         [:docs, :f, "bookable"],
        booked:           [:docs, :f, "booked"],
        tag:              [:docs, :f, "tags.name"]
      }.each do |field, path|
        decorator.param_path_for(field).should == path
      end
    end
  end


end