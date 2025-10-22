class User < ApplicationRecord
  devise :database_authenticatable, 
         :registerable,        
         :jwt_authenticatable,  
         jwt_revocation_strategy: JwtDenylist

  include Devise::JWT::RevocationStrategies::Denylist

  has_many :materials, dependent: :restrict_with_error

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 6 }
end