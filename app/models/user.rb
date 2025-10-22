class User < ApplicationRecord
  devise :database_authenticatable, 
         :registerable,        
         :jwt_authenticatable,  
         jwt_revocation_strategy: JwtDenylist

  include Devise::JWT::RevocationStrategies::Denylist

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP } [cite: 45]
  validates :password, presence: true, length: { minimum: 6 } [cite: 45]
end