# frozen_string_literal: true

class UsersController < ApplicationController
  before_action :set_user, only: [:show, :edit, :update, :destroy]
  skip_before_action :authenticate_activated_user!, only: [:oauth]
  authorize_resource except: [:oauth]

  def index
    authorize! :update, @user
    @advisors = current_user.accessible_users.advisor.order(:email).all
    @admin_users = current_user.accessible_users.admin.order(:email).all
    @appraisal_users = current_user.accessible_users.appraiser.order(:email).all
    @registrator_users = current_user.accessible_users.registrator.order(:email).all
    @app_users = current_user.accessible_users.apps.order(:email).all
    other_users = current_user.accessible_users.other.confirmed.order(:email)
    @external_users = other_users.has_collections.to_a
    @unregistered_users = other_users.recently_updated.all - @external_users
  end

  def show
    redirect_to root_path if @user.nil?
    authorize! :show, @user
  end

  def edit
    authorize! :update, @user
  end

  def oauth
    @methods = if methods.include?("google") || methods.include?("google_oauth2")
      [:google_oauth2]
    elsif methods.include?("microsoft") || methods.include?("azureactivedirectory")
      [:azureactivedirectory]
    elsif methods.include? "central_login"
      [:central_login]
    else
      [:google_oauth2, :azureactivedirectory]
    end

    unvalidated_provider_uuid = params[:auth_provider_uuid] || params[:provider_uuid]
    @auth_provider_uuid = unvalidated_provider_uuid if unvalidated_provider_uuid.to_s.match?(/[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}/)
  end

  def update
    authorize! :update, @user

    if @user.update(user_params)
      redirect_to users_path, notice: "De gebruiker is bijgewerkt."
    else
      render :edit
    end
  end

  def destroy
    authorize! :destroy, @user

    @user.destroy
    redirect_to users_path, notice: "De gebruiker is verwijderd."
  end

  private

  def user_params
    authorize! :manage, @user
    parameters = params.require(:user).permit(:role, :role_manager, :receive_mails, :name, collection_ids: [])
    current_untouchable_collections = @user.collections.map(&:id) - current_user.accessible_collections.map(&:id)
    parameters["collection_ids"] = (parameters["collection_ids"].map(&:to_i) & current_user.accessible_collections.map(&:id)) + current_untouchable_collections
    parameters
  end

  def methods
    rv = params[:methods]

    if rv.is_a?(String)
      rv.split(",")
    elsif rv.is_a?(Array)
      rv
    else
      []
    end
  end

  def set_user
    authorize! :read, User

    @user = current_user.accessible_users.find_by_id(params[:id])
    authorize! :read, @user
  end
end
