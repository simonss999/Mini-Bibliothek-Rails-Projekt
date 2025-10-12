class BookInstancesController < ApplicationController
  before_action :set_book_instance, only: %i[show edit update destroy borrow do_borrow return]
  before_action :authenticate_user!, only: %i[borrow do_borrow return new create edit update destroy]

  def index
    @book_instances = BookInstance.includes(:book, :lended_by, :reserved_by, :user).all
    @books = Book.all
    @authors = Author.all
    @users = User.all
    
    # Filter anwenden
    apply_filters
    
    # Für die Seitenleiste - Zählungen berechnen
    @filter_counts = calculate_filter_counts
  end

  def show; end

  def new
    @book_instance = BookInstance.new
  end

  def edit; end

  def create
    @book_instance = BookInstance.new(book_instance_params)

    if @book_instance.save
      redirect_to @book_instance, notice: "Book instance was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @book_instance.update(book_instance_params)
      redirect_to @book_instance, notice: "Book instance was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @book_instance.destroy
    redirect_to book_instances_path, status: :see_other, notice: "Book instance was successfully destroyed."
  end

  # GET /book_instances/:id/borrow
  def borrow
    unless @book_instance.available?
      redirect_to book_instances_path, alert: "Dieses Buch ist nicht verfügbar."
    end
  end

  # PATCH /book_instances/:id/do_borrow
  def do_borrow
    unless @book_instance.available?
      redirect_to book_instances_path, alert: "Dieses Buch ist nicht mehr verfügbar."
      return
    end

    if @book_instance.update(
      borrow_params.merge(
        status: 'borrowed',
        checkout_at: Time.current,
        user: current_user
      )
    )
      redirect_to book_instances_path, notice: 'Buch wurde erfolgreich ausgeliehen.'
    else
      flash[:alert] = 'Ausleihe fehlgeschlagen.'
      render :borrow
    end
  end

  # PATCH /book_instances/:id/return
  def return
    if @book_instance.borrowed?
      @book_instance.update(status: 'available', returned_at: Time.current)
      flash[:notice] = 'Buch wurde zurückgegeben.'
    else
      flash[:alert] = 'Buch ist nicht ausgeliehen.'
    end
    redirect_to book_instances_path
  end

  private

  def set_book_instance
    @book_instance = BookInstance.find(params[:id])
  end

  def book_instance_params
    params.require(:book_instance).permit(
      :book_id, :shelfmark, :purchased_at, :lended_by_id, :reserved_by_id,
      :checkout_at, :due_at, :returned_at, :user_id, :status
    )
  end

  def borrow_params
    params.require(:book_instance).permit(:lended_by_id, :reserved_by_id, :due_at, :returned_at, :user_id)
  end

  # Neue Filter-Methoden
  def apply_filters
    # Nach Buch filtern
    if params[:book_id].present?
      @book_instances = @book_instances.where(book_id: params[:book_id])
    end
    
    # Nach Autor filtern (über Buch-Beziehung)
    if params[:author_id].present?
      @book_instances = @book_instances.joins(book: :authors).where(authors: { id: params[:author_id] })
    end
    
    # Nach Status filtern
    case params[:status]
    when 'available'
      @book_instances = @book_instances.where(status: 'available')
    when 'borrowed'
      @book_instances = @book_instances.where(status: 'borrowed')
    when 'overdue'
      @book_instances = @book_instances.where('due_at < ? AND status = ?', Date.current, 'borrowed')
    when 'reserved'
      @book_instances = @book_instances.where.not(reserved_by_id: nil)
    end
    
    # Nach Benutzer filtern (ausgeliehen von)
    if params[:user_id].present?
      @book_instances = @book_instances.where(user_id: params[:user_id])
    end
    
    # Nach Kaufdatum filtern
    if params[:purchased_year].present?
      @book_instances = @book_instances.where(
        purchased_at: Date.new(params[:purchased_year].to_i).beginning_of_year..Date.new(params[:purchased_year].to_i).end_of_year
      )
    end
    
    # Textsuche (Titel, Shelfmark)
    if params[:search].present?
      @book_instances = @book_instances.joins(:book).where(
        "books.title ILIKE ? OR book_instances.shelfmark ILIKE ?", 
        "%#{params[:search]}%", "%#{params[:search]}%"
      )
    end
  end

  def calculate_filter_counts
    base_query = BookInstance.includes(:book, :user)
    
    {
      total_instances: base_query.count,
      available: base_query.where(status: 'available').count,
      borrowed: base_query.where(status: 'borrowed').count,
      overdue: base_query.where('due_at < ? AND status = ?', Date.current, 'borrowed').count,
      reserved: base_query.where.not(reserved_by_id: nil).count,
      total_books: Book.count,
      total_authors: Author.count,
      total_users: User.count,
      active_borrowers: base_query.where(status: 'borrowed').distinct.count(:user_id),
      purchased_this_year: base_query.where(purchased_at: Date.current.beginning_of_year..Date.current.end_of_year).count
    }
  end
end

# Zusätzliche Controller für andere Bereiche
class BooksController < ApplicationController
  def index
    @books = Book.includes(:authors, :book_instances).all
    @authors = Author.all
    
    apply_book_filters
    @filter_counts = calculate_book_filter_counts
  end

  private

  def apply_book_filters
    # Nach Autor filtern
    if params[:author_id].present?
      @books = @books.joins(:authors).where(authors: { id: params[:author_id] })
    end
    
    # Nach Verfügbarkeit filtern
    case params[:availability]
    when 'available'
      @books = @books.joins(:book_instances).where(book_instances: { status: 'available' })
    when 'all_borrowed'
      @books = @books.joins(:book_instances).where.not(book_instances: { status: 'available' }).distinct
    when 'without_instances'
      @books = @books.left_joins(:book_instances).where(book_instances: { id: nil })
    end
    
    # Nach Erscheinungsjahr filtern
    if params[:publication_year].present?
      @books = @books.where(publication_year: params[:publication_year])
    end
    
    # Textsuche
    if params[:search].present?
      @books = @books.where("title ILIKE ? OR isbn ILIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end
  end

  def calculate_book_filter_counts
    {
      total_books: Book.count,
      with_instances: Book.joins(:book_instances).distinct.count,
      without_instances: Book.left_joins(:book_instances).where(book_instances: { id: nil }).count,
      available_books: Book.joins(:book_instances).where(book_instances: { status: 'available' }).distinct.count,
      total_authors: Author.count
    }
  end
end

class AuthorsController < ApplicationController
  def index
    @authors = Author.includes(:books).all
    
    apply_author_filters
    @filter_counts = calculate_author_filter_counts
  end

  private

  def apply_author_filters
    # Nach Büchern filtern
    case params[:books_filter]
    when 'with_books'
      @authors = @authors.joins(:books).distinct
    when 'without_books'
      @authors = @authors.left_joins(:books).where(books: { id: nil })
    end
    
    # Textsuche
    if params[:search].present?
      @authors = @authors.where("name ILIKE ?", "%#{params[:search]}%")
    end
  end

  def calculate_author_filter_counts
    {
      total_authors: Author.count,
      with_books: Author.joins(:books).distinct.count,
      without_books: Author.left_joins(:books).where(books: { id: nil }).count
    }
  end
end

class UsersController < ApplicationController
  def index
    @users = User.includes(:book_instances).all
    
    apply_user_filters
    @filter_counts = calculate_user_filter_counts
  end

  private

  def apply_user_filters
    # Nach Ausleihen filtern
    case params[:loans_filter]
    when 'with_loans'
      @users = @users.joins(:book_instances).where(book_instances: { status: 'borrowed' }).distinct
    when 'with_overdue'
      @users = @users.joins(:book_instances).where('book_instances.due_at < ? AND book_instances.status = ?', Date.current, 'borrowed').distinct
    when 'with_reservations'
      @users = @users.joins('LEFT JOIN book_instances ON users.id = book_instances.reserved_by_id').where.not(book_instances: { reserved_by_id: nil }).distinct
    end
    
    # Textsuche
    if params[:search].present?
      @users = @users.where("name ILIKE ? OR email ILIKE ?", "%#{params[:search]}%", "%#{params[:search]}%")
    end
  end

  def calculate_user_filter_counts
    {
      total_users: User.count,
      with_active_loans: User.joins(:book_instances).where(book_instances: { status: 'borrowed' }).distinct.count,
      with_overdue: User.joins(:book_instances).where('book_instances.due_at < ? AND book_instances.status = ?', Date.current, 'borrowed').distinct.count,
      with_reservations: User.joins('LEFT JOIN book_instances ON users.id = book_instances.reserved_by_id').where.not(book_instances: { reserved_by_id: nil }).distinct.count
    }
  end
end