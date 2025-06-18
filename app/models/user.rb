class User < ActiveRecord::Base
  self.table_name = 'users' # Optional: Explicitly set the table name if needed

  has_secure_password

  has_one :profile, dependent: :destroy
  has_many :tasks, dependent: :destroy
  accepts_nested_attributes_for :profile

  validates :email, presence: true, uniqueness: true

  def admin?
    self.admin
  end
end
