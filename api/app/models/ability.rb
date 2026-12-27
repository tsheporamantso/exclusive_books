# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    if user&.admin?
      can :manage, :all
    elsif user&.general_user?
      can :read, Book
      can :read, Author
    else
      can :read, Book
      can :read, Author
    end
  end
end
