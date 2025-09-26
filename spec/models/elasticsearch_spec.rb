require 'spec_helper'

describe Elastic::Elasticsearch do

  let!(:client){ Elastic::Elasticsearch.new false}
  let!(:number_of_indexes){ client.list_of_indices.size }
  let!(:index_name){ 'foobaz' }

  it 'is initialized' do
    Elastic::Elasticsearch.new.should be_true
  end


  describe 'indexes' do

    it 'returns a list of indexes' do
      client.list_of_indices.should be_a(Array)
    end

    it 'returns mapping types by indexes' do
      indices = client.types_by_indices
      indices.should be_a(Hash)
      indices.size.should == number_of_indexes
    end

    it 'returns mappings' do
      mappings = client.mappings
      mappings.should be_a(Hash)
      mappings.size.should == number_of_indexes
    end

    it 'returns numbers of documents in indexes' do
      index_count = client.document_counts_by_indices
      index_count.should be_a(Hash)
      index_count.size.should == number_of_indexes
      index_count.values.each{|val| val.should be_a(Fixnum) }
    end

    it 'adds and deletes a new index' do

      indexes_before = client.list_of_indices.size

      client.index_document 120, index_name, {firstname: 'Vladimir', lastname: 'Khuilo'}

      client.list_of_indices.size.should == indexes_before + 1

      client
        .attachment_initialized_for_index_and_type?(index_name, :sophia_document)
        .should be_false

      client.init_attachment_for_index! index_name

      client
        .attachment_initialized_for_index_and_type?(index_name, :sophia_document)
        .should be_true

      client.delete_index! index_name

      client.list_of_indices.size.should == indexes_before
    end

  end


  it 'adds and deletes a document' do

    client.index_document 120, index_name, {firstname: 'Vladimir', lastname: 'Khuilo'}

    doc = client.get_document 120, index_name

    doc.should be_a(Hash)

    doc['_type'].should == 'sophia_document'
    doc['_id'].should   == '120'
    doc['_source'].should be_a(Hash)
    doc['_source']['lastname'].should == 'Khuilo'

    client.delete_document 120, index_name

    ->{
      client.get_document 120, index_name
    }.should raise_error(Elasticsearch::Transport::Transport::Errors::NotFound)

    client.delete_index! index_name
  end

  it 'id can be a string' do
    client.index_document '120-340', index_name, {firstname: 'Vladimir', lastname: 'Khuilo'}

    doc = client.get_document '120-340', index_name

    doc['_id'].should   == '120-340'

    client.delete_index! index_name
  end


  it 'can return all ids in the index' do

    client.index_document '120-340', index_name, {firstname: 'Vladimir', lastname: 'Khuilo'}
    client.index_document '123', index_name, {
      firstname: 'Peter',
      lastname: 'Pan',
      comments: 'hello wonderful world'
    }

    client.index_document '12312', index_name, {
      firstname: 'Peter',
      lastname: 'Pan',
      comments: 'foo bar baz'
    }

    sleep 2

    client.get_all_ids(index_name).sort.should == ["120-340", "123", "12312"]

    client.delete_index! index_name
  end



  describe 'searching' do

    before(:all) do
      @client = Elastic::Elasticsearch.new
      @index_name = 'myindex'

      @client.index_document '120-340', @index_name, {firstname: 'Vladimir diamond', lastname: 'Khuilo'}
      @client.index_document '123', @index_name, {
        firstname: 'Peter',
        lastname: 'Pan diamond',
        comments: 'hello wonderful world'
      }

      @client.index_document '12312', @index_name, {
        firstname: 'Peter',
        lastname: 'Pan',
        comments: 'foo bar baz diamond'
      }
      # unfortunately I have to wait for Elasticsearch
      sleep 2
    end

    after(:all){@client.delete_index! @index_name}

    it 'search for "foo"' do

      results_count, results = @client.search(
        @index_name,
        [:comments, :firstname, :lastname],
        [ :version, :public_name ],
        'foo'
      )

      results_count.should == 1
      results[0].id.should == '12312'
    end

    it 'search for "foo peter"' do

      results_count, results = @client.search(
        @index_name,
        [:comments, :firstname, :lastname],
        [ :version, :public_name ],
        'foo peter'
      )

      results_count.should == 2
      results.map(&:id).sort.should == ["123", "12312"]
    end

    it 'search for "diamond apples"' do

      results_count, results = @client.search(
        @index_name,
        [:comments, :firstname, :lastname],
        [ :version, :public_name ],
        'diamond apples'
      )

      results_count.should == 3
      results.map(&:id).sort.should == ["120-340", "123", "12312"]

    end
  end


  describe 'searching in files' do

    before(:all) do
      @client = Elastic::Elasticsearch.new
      @index_name = 'myindex'

      cache_root ='spec/files/elasticsearch'
      cache_root_absolute = File.join(Rails.root, cache_root)

      @client.init_attachment_for_index! @index_name

      @client.index_document(
        '1',
        @index_name,
        {name: 'Getting good with git'},
        File.join(cache_root_absolute, 'getting-good-with-git.pdf')
      )

      @client.index_document(
        '2',
        @index_name,
        {name: 'Sublime'},
        File.join(cache_root_absolute, 'sublime-editor-cheatsheet-ruby-on-rails.pdf')
      )

      @client.index_document(
        '3',
        @index_name,
        {name: 'boardingpass'},
        File.join(cache_root_absolute, 'boardingpass.pdf')
      )

      # unfortunately I have to wait for Elasticsearch
      sleep 2
    end

    after(:all){@client.delete_index! @index_name}

    it 'search for "Advanced"' do
      results_count, results = @client.search(
        @index_name,
        [:name, :sophia_attachment],
        [ :version, :public_name ],
        'Advanced'
      )

      results.map(&:id).sort.should == ['1']
    end

    it 'search for "RSpec"' do
      results_count, results = @client.search(
        @index_name,
        [:name, :sophia_attachment],
        [ :version, :public_name ],
        'RSpec'
      )

      results.map(&:id).sort.should == ['2']
    end

    it 'search for "Etat"' do
      results_count, results = @client.search(
        @index_name,
        [:name, :sophia_attachment],
        [ :version, :public_name ],
        'peuvent'
      )

      results.map(&:id).sort.should == ['3']
    end

  end



end
