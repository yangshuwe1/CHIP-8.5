class MoviesController < ApplicationController
  before_action :force_index_redirect, only: [:index]

  def show
    @movie = Movie.find(params[:id])
  end

  def index
    @all_ratings = Movie.all_ratings
    @movies = Movie.with_ratings(ratings_list, sort_by)
    @ratings_to_show_hash = ratings_hash
    @sort_by = sort_by
    session[:ratings] = ratings_list
    session[:sort_by] = @sort_by
  end

  def new
  end

  def create
    @movie = Movie.create!(movie_params)
    flash[:notice] = "#{@movie.title} was successfully created."
    redirect_to movies_path
  end

  def edit
    @movie = Movie.find(params[:id])
  end

  def update
    @movie = Movie.find(params[:id])
    @movie.update!(movie_params)
    flash[:notice] = "#{@movie.title} was successfully updated."
    redirect_to movie_path(@movie)
  end

  def destroy
    @movie = Movie.find(params[:id])
    @movie.destroy
    flash[:notice] = "Movie '#{@movie.title}' deleted."
    redirect_to movies_path
  end

  def add_movie
    @movie = Movie.new(movie_params)
    if @movie.save
      flash[:success] = "#{@movie.title} was successfully added to RottenPotatoes."
    else
      flash[:danger] = "Failed to add movie."
    end
    redirect_to search_tmdb_movies_path
  end

  def search_tmdb
    if params[:search_terms].blank?
      flash[:warning] = "Please fill in all required fields!"
      redirect_to movies_path and return
    end

    @movies = Movie.find_in_tmdb(params[:search_terms], Movie::TMDB_API_KEY,
                                release_year: params[:release_year],
                                language: params[:language]) || []

    if @movies.empty?
      flash[:warning] = "No movies found with given parameters!"
    end

    render 'search_tmdb'
  end

  private

  def force_index_redirect
    if !params.key?(:ratings) || !params.key?(:sort_by)
      flash.keep
      redirect_to movies_path(sort_by: sort_by, ratings: ratings_hash) and return
    end
  end

  def ratings_list
    params[:ratings]&.keys || session[:ratings] || Movie.all_ratings
  end

  def ratings_hash
    ratings_list.to_h { |rating| [rating, '1'] }
  end

  def sort_by
    params[:sort_by] || session[:sort_by] || 'id'
  end

  def movie_params
    params.require(:movie).permit(:title, :release_date, :rating, :description)
  end
end
