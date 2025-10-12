class UsersController < ApplicationController
  # 🔐 Nur eingeloggte Nutzer dürfen hier rein
  before_action :authenticate_user!
  before_action :require_admin!
  before_action :set_user, only: [:show, :edit, :update, :destroy]

  # GET /users
  def index
    @users = User.all
  end

  # GET /users/1
  def show
  end

  # GET /users/new
  def new
    @user = User.new
  end

  # GET /users/1/edit
  def edit
  end

  # POST /users
  def create
    Rails.logger.info "=== CREATE ACTION CALLED ==="
    Rails.logger.info "Request method: #{request.method}"
    Rails.logger.info "Request path: #{request.path}"
    Rails.logger.info "Content type: #{request.content_type}"
    Rails.logger.info "PARAMS: #{params.inspect}"
    
    @user = User.new(user_params)
    
    if @user.save
      Rails.logger.info "User saved successfully: #{@user.id}"
      redirect_to users_path, notice: 'Benutzer erfolgreich erstellt.'
    else
      Rails.logger.error "User save failed: #{@user.errors.full_messages}"
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /users/1
  def update
    if @user.update(user_params)
      redirect_to @user, notice: "User wurde erfolgreich aktualisiert."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /users/1
  def destroy
    @user.destroy!
    redirect_to users_path, status: :see_other, notice: "Benutzer wurde erfolgreich gelöscht."
  end

  private

  # Nur Admins dürfen auf diese Seite
  def require_admin!
    unless current_user&.is_admin?
      Rails.logger.warn "Nicht-Admin-Zugriff verhindert: #{current_user&.email || 'Gast'}"
      redirect_to root_path, alert: "Du hast keine Berechtigung, diese Seite zu sehen."
    end
  end

  # Holt Benutzer anhand der ID
  def set_user
    @user = User.find(params[:id])
  end

  # Erlaubte Felder aus dem Formular
  def user_params
    params.require(:user).permit(:family_name, :given_name, :email, :address, :blocked, :admin, :remarks, :password, :password_confirmation)
  end
end
