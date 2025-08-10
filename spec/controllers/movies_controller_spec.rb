require 'rails_helper'

if RUBY_VERSION >= '2.6.0'
  if Rails.version < '5'
    class ActionController::TestResponse < ActionDispatch::TestResponse
      def recycle!
        @mon_mutex_owner_object_id = nil
        @mon_mutex = nil
        initialize
      end
    end
  else
    puts "Monkeypatch for ActionController::TestResponse no longer needed"
  end
end

describe MoviesController do
  describe 'searching TMDb' do
    before :each do
      @fake_results = [
        Movie.new(title: "Sydney 2000 Olympics Opening Ceremony", rating: "R", description: "Coverage...", release_date: Date.parse("2000-09-15")),
        Movie.new(title: "Sydney 2000 Olympics Closing Ceremony", rating: "R", description: "The 2000 Summer Olympics Closing Ceremony...", release_date: Date.parse("2000-10-01"))
      ]
    end

    it 'calls the model method that performs TMDb search' do
      expect(Movie).to receive(:find_in_tmdb).with(
        'Inception', 
        anything, 
        hash_including(:language, :release_year)
      ).and_return(@fake_results)
      get :search_tmdb, { search_terms: 'Inception' }
    end
    

    it 'selects the Search Results template for rendering' do
      allow(Movie).to receive(:find_in_tmdb).and_return(@fake_results)
      get :search_tmdb, { search_terms: 'hardware' }
      expect(response).to render_template('search_tmdb')
    end

    it 'makes the TMDb search results available to that template' do
      allow(Movie).to receive(:find_in_tmdb).and_return(@fake_results)
      get :search_tmdb, { search_terms: 'Inception' }
      expect(assigns(:movies).map(&:title)).to eq(@fake_results.map(&:title))
    end

    it 'calls the TMDb API and returns movies' do
      movies = Movie.find_in_tmdb("Olympics", "fake_api_key")
      expect(movies.length).to eq(2)
      expect(movies.first.title).to eq("Sydney 2000 Olympics Opening Ceremony")
    end

    it 'returns nil or empty array if search term is blank' do
      result = Movie.find_in_tmdb("")
      expect(result).to be_nil
    end
    
  end
end
