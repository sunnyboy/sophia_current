require 'spec_helper'

describe ColumnVisibilityConfigurationDecorator do

  let(:filter_columns){[
    :hide_sender,
    :hide_recipient,
    :hide_public_name,
    :hide_document_date,
    :hide_project,
    :hide_category,
    :hide_imported_at
  ]}

  let(:columns_without_filters){[
    :hide_secret_access_code,
    :hide_uploader
  ]}


  context 'ColumnVisibilityConfigurationDecorator' do

    context 'no filters set' do

      let(:params_no_filters){
        {
          "docs"=>
            {
              "order"=>"public_name",
              "order_direction"=>"asc"
            }, "action"=>"index",
          "controller"=>"docs"
        }.with_indifferent_access
      }

      let!(:analyzer_no_filters){
        ColumnVisibilityConfigurationDecorator.new(params_no_filters, nil)
      }

      it 'analyzes params of columns with filters correctly' do
        filter_columns.reject{|f| f == :hide_public_name}.each do |f|
          analyzer_no_filters.column_used?(f).should be_false
        end
      end


      it 'takes ordering into account' do
        analyzer_no_filters.column_used?(:hide_public_name).should be_true
      end


      it 'analyzes params of columns without filters correctly' do
        columns_without_filters.each do |f|
          analyzer_no_filters.column_used?(f).should be_false
        end
      end
    end

    context 'filters for all fields' do

      let(:params_all_fields){
        {
          "docs"=>
            {
              "order"=>"users.name",
              "order_direction"=>"asc",
              "f"=>
                {
                  "senders_documents.name"=>"[[30123,\"Andrea (Fabianová)\"]]",
                  "contacts.name"=>"[[30769,\"101 DROGERIE\"]]",
                  "public_name"=>"e",
                  "document_date"=>{"fr"=>"04-03-2014", "to"=>"19-03-2014"},
                  "projects.code"=>"[[593,\"ADAMIK\"]]", "categories.code"=>"[[939,\"FILI\"]]",
                  "imported_at"=>{"fr"=>"01-03-2014", "to"=>"01-03-2014"}},
                  "foc"=>"docs_f_imported_at_to"
                },
              "action"=>"index",
              "controller"=>"docs"
            }.with_indifferent_access
          }

      let!(:analyzer_all_fields){
        ColumnVisibilityConfigurationDecorator.new(params_all_fields, nil)
      }

      it 'analyzes params of columns with filters correctly' do
        filter_columns.each do |f|
          analyzer_all_fields.column_used?(f).should be_true
        end
      end

      it 'analyzes params of columns without filters and ordering correctly' do
        analyzer_all_fields.column_used?(:hide_secret_access_code).should be_false
        analyzer_all_fields.column_used?(:hide_uploader).should be_true
      end
    end


    context 'filters for some fields' do

      let(:params_some_fields){
        {"docs"=>{"order"=>"imported_at", "order_direction"=>"asc",
          "f"=>{"senders_documents.name"=>"[[null,\"s\"]]",
            "document_date"=>{"fr"=>"19-03-2014"}}, "foc"=>"docs_f_document_date_fr"},
            "action"=>"index", "controller"=>"docs"}.with_indifferent_access
      }

      let!(:analyzer_some_fields){
        ColumnVisibilityConfigurationDecorator.new(params_some_fields, nil)
      }

      it 'analyzes params of columns with filters correctly' do

        analyzer_some_fields.column_used?(:hide_recipient).should    be_false
        analyzer_some_fields.column_used?(:hide_public_name).should  be_false
        analyzer_some_fields.column_used?(:hide_category).should     be_false
        analyzer_some_fields.column_used?(:hide_project).should      be_false

        analyzer_some_fields.column_used?(:hide_imported_at).should  be_true

        analyzer_some_fields.column_used?(:hide_sender).should        be_true
        analyzer_some_fields.column_used?(:hide_document_date).should be_true
      end

      it 'analyzes params of columns without filters correctly' do
        columns_without_filters.each do |f|
          analyzer_some_fields.column_used?(f).should be_false
        end
      end
    end


  end

end
