class Movie < ApplicationRecord
  def self.all_ratings
    %w[G PG PG-13 R]
  end

  def self.with_ratings(ratings, sort_by)
    if ratings.nil?
      all.order sort_by
    else
      where(rating: ratings.map(&:upcase)).order sort_by
    end
  end


  def self.find_in_tmdb(title_or_hash, release_date = nil, language = 'all', api_key = "bdf01872f16c916b9e4fb4d09f281616")
  require 'faraday'
  require 'json'

  if title_or_hash.is_a?(Hash)
    title = title_or_hash[:title]
    langauge = title_or_hash[:language] || language
    release_date = title_or_hash[:release_date] || release_date
  else
    title = title_or_hash
  end

  if title.start_with?('http')
    full_url = title
  else
    base_url = "https://api.themoviedb.org/3/search/movie"
    params = {
      api_key: api_key,
      query: title
    }
    params[:year] = release_date unless release_date.blank?
    params[:language] = 'en-US' if language == 'en'

    query_string = params.map { |k, v| "#{k}=#{CGI.escape(v.to_s)}" }.join('&')
    full_url = "#{base_url}?#{query_string}"
  end
  
  begin
    response = Faraday.get(full_url)
    
    if response.status == 200
      data = JSON.parse(response.body)
      movies = data['results'] || []

      movies.map do |movie_data|
        {
          title: movie_data['title'],
          release_date: movie_data['release_date'],
          description: movie_data['overview'],
          rating: 'R', # As mentioned in requirements, set all to 'R'
          tmdb_id: movie_data['id']
        }
      end
    else
      []
    end
  rescue => e
    Rails.logger.error "TMDb API error: #{e.message}"
    []
  end
end
end
