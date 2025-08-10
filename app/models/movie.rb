class Movie < ActiveRecord::Base
  TMDB_API_KEY = '45ca9e8fa2e69469ed04ad8e759df521'

  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.find_in_tmdb(search_terms, api_key = TMDB_API_KEY, options = {})
    return nil if search_terms.blank?

    url = "https://api.themoviedb.org/3/search/movie"
    params = { api_key: api_key, query: search_terms }
    params[:year] = options[:release_year] if options[:release_year].present?
    params[:language] = options[:language] if options[:language].present?

    response = Faraday.get(url, params)
    json = JSON.parse(response.body)
    results = json['results'] || []

    results.map do |movie_data|
      Movie.new(
        title: movie_data['title'],
        release_date: movie_data['release_date'].present? ? Date.parse(movie_data['release_date']) : nil,
        rating: 'R',  
        description: movie_data['overview']
      )
    end
  rescue StandardError => e
    Rails.logger.error "TMDb API调用失败: #{e.message}"
    []
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil? || ratings.empty?
      all.order(sort_by)
    else
      where(rating: ratings.map(&:upcase)).order(sort_by)
    end
  end
end
